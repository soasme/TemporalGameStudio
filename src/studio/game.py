"""A running game: the current state, and the ways it changes."""
import host

from . import config
from .model import Model, record
from .errors import explain
from .files import keys_in, sources
from .values import StudioError, flatten, fmt, items, same

#: every key a game can ask for
KEYS = [*"abcdefghijklmnopqrstuvwxyz0123456789", "left", "right", "up", "down", "space", "enter", "tab",
        "backspace", "shift", "ctrl", "alt", "mouse_left", "mouse_right", "mouse_middle"]


class Dice:
    """Random numbers (xorshift64*), which a seed repeats."""

    def __init__(self, seed=None):
        if seed is None:
            seed = int(host.clock() * 1e9)
        self.s = (seed * 0x9E3779B97F4A7C15 + 0x2545F4914F6CDD1D) % 2 ** 64 or 1

    def below(self, n):
        s = self.s
        s ^= s >> 12
        s ^= s << 25 & 0xFFFFFFFFFFFFFFFF
        s ^= s >> 27
        self.s = s
        return ((s * 0x2545F4914F6CDD1D & 0xFFFFFFFFFFFFFFFF) >> 32) * n >> 32

    def choice(self, xs):
        return xs[self.below(len(xs))]


class RandomPlayer:
    """A toddler: leans on random keys, changing its mind now and then."""

    def __init__(self, seed=None):
        self.dice = Dice(seed)
        self.down = {k: False for k in KEYS}

    def __call__(self):
        chance = self.dice.below
        for k in KEYS:
            if chance(10) == 0:
                self.down[k] = chance(10) < 3
        return {"held": [k for k in KEYS if self.down[k]], "tapped": [k for k in KEYS if chance(10) == 0],
                "mouse": (chance(4000), chance(4000))}


class Game:
    # manyan keeps every state it has found. Every FORGET ticks we reload the model from
    # the current state, which takes a few milliseconds, so that it can free the rest.
    # It also keeps some sets as formulas over earlier states, and evaluating those can
    # get slower with every step; reloading replaces them with plain sets. So a SLOW
    # tick brings the reload forward, though never more often than every SOONEST.
    FORGET, SLOW, SOONEST = 600, 0.004, 8

    def __init__(self, spec, cfg=None, seed=None, kept=None):
        if cfg and not host.exists(cfg):
            raise StudioError(f"no such file: {cfg}")
        self.tps = None   # instead of what Window says
        self.cfg = cfg   # None: the one for playing, if there is one
        self.model = Model(spec, self.config(spec))
        if not self.model.defines("Draw"):
            raise StudioError(f"{spec} does not define Draw")
        self.dice = Dice(seed)
        self.kept = kept or {}   # the values, from last time, of the variables that Kept names
        self.keys = keys_in(sources(self.model.spec).values(), KEYS)   # that the spec names
        self.step = None
        self.start()
        self.look()

    def config(self, spec):
        return config.read(self.cfg) if self.cfg else config.for_play(spec)

    def look(self):
        """What Window says."""
        self.window = {"title": self.model.name, "width": 640, "height": 480, "fps": 60}
        if self.model.defines("Window"):
            self.window.update(self.model.eval(self.step, "Window"))
        for k in ("width", "height", "fps", "tps"):
            if k in self.window and not (type(self.window[k]) is int and self.window[k] > 0):
                raise StudioError(f"Window: {k} is to be a number from 1, not {fmt(self.window[k])}")
        self.window["tps"] = self.tps or self.window.get("tps", self.window["fps"])

    @property
    def state(self):
        return self.step["state"]

    @property
    def violated(self):
        """The invariants that are false now."""
        return self.step.get("violated", [])

    def start(self):
        """Begin again, in one of the initial states."""
        steps = self.model.load()
        if not steps:
            raise StudioError("Init has no solution")
        state = self.dice.choice(steps)["state"]
        self.jump(state)
        if self.kept:
            try:   # what an older version of the game kept may not fit any more
                self.jump({k: self.kept.get(k, v) for k, v in state.items()})
                self.draw()
            except StudioError:
                self.kept = {}
            if not self.kept or self.violated:
                self.jump(state)

    def keeping(self):
        """What Kept says to keep until next time: {variable: value}."""
        if not self.model.defines("Kept"):
            return {}
        names = self.model.eval(self.step, "Kept")
        names = names["#set"] if type(names) is dict and "#set" in names else items(names)
        for n in names or [None]:
            if n not in self.state:
                raise StudioError(f"Kept is to be a set of the names of variables, such as {{{fmt(list(self.state)[0])}}}")
        return {n: self.state[n] for n in names}

    def jump(self, state):
        """Carry on from any state."""
        self.step, self.age = self.model.load([state])[0], 0

    def tick(self, held=(), tapped=(), mouse=(0, 0)):
        """One step of Next. If there is none the game stutters, and this returns False."""
        if self.age >= self.FORGET:
            self.jump(self.state)
        self.age += 1
        clock = host.clock()
        steps = self.model.next(self.step, KEYS, held, tapped, mouse)
        if host.clock() - clock > self.SLOW and self.age >= self.SOONEST:
            self.age = self.FORGET
        if not steps:
            return False
        self.step = self.dice.choice(steps)
        return True

    def draw(self):
        return self.commands(self.model.eval(self.step, "Draw"))

    def commands(self, frame):
        try:
            return flatten(frame)
        except StudioError as err:
            raise StudioError(*explain(str(err), None, sources(self.model.spec))) from None

    def music(self):
        """What is to be heard while the game is in this state."""
        return self.commands(self.model.eval(self.step, "Music")) if self.model.defines("Music") else []

    def sound(self):
        """The sounds and effects of the step just taken."""
        said = self.step["studio"]
        return [] if type(said) is int else self.commands(said)   # a number: no step yet

    def reload(self, state):
        """Pick up an edited spec or .cfg, keeping the values of the variables it still has."""
        self.model.cfg = self.config(self.model.spec)
        self.start()
        self.jump({k: state.get(k, v) for k, v in self.state.items()})
        self.look()

    # --- winning
    def solve(self, seconds=0, workers=1, here=False, simple=False):
        """The states of a shortest play that makes Won true, from any start or from here. [] if there is none."""
        if not self.model.defines("Won"):
            raise StudioError(f"{self.model.name} does not say what winning is: define  Won == ...")
        states = self.model.search([self.state] if here else None, "Won", seconds, workers, simple)
        self.jump(self.state)
        if states is None:
            raise StudioError(f"no way to win was found in {seconds} seconds")
        return states

    def survey(self, goal, seconds=0, workers=1, here=False):
        """A Survey of every state, whose ways are states like any other."""
        found = self.model.survey([self.state] if here else None, goal, seconds, workers)
        self.jump(self.state)
        if found:
            found.trap, found.end = [way and [self.model.eval(self.step, record(s)) for s in way] for way in (found.trap, found.end)]
        return found

    def levels(self, goal, seconds=0, workers=1, seed=0):
        """(state, ticks to the soonest win or -1, how many states it leads to, how many of them are traps), for every start."""
        found = self.model.levels(goal, seconds, workers, seed)
        self.jump(self.state)
        return found and [(self.model.eval(self.step, record(s)), *more) for s, *more in found]

    def starts(self):
        """Every state that Init allows, in order."""
        states = [s["state"] for s in self.model.load()]
        self.jump(self.state)
        return sorted(states, key=lambda s: [(0, v, "") if type(v) is int else (1, 0, fmt(v)) for v in s.values()])

    def move(self, step, want):
        """The keys that take the game from a step to the state `want`, as text, with a ? if luck is needed too."""
        want, keys = same(want), [k for k in self.keys if not k.startswith("mouse")]
        pairs = [[a, b] for i, a in enumerate(keys) for b in keys[i + 1:]]
        for down in [[]] + [[k] for k in keys] + pairs:
            steps = self.model.next(step, KEYS, down, down)
            if any(same(s["state"]) == want for s in steps):
                return ("+".join(down) or "wait") + ("" if len(steps) == 1 else "?")
        return "?"

    def moves(self, states):
        """The keys of each step of a play."""
        steps = self.model.load(states)
        out = [self.move(a, b) for a, b in zip(steps, states[1:])]
        self.jump(self.state)
        return out

    def hint(self, seconds=5):
        """What to press now to win soonest, as text."""
        states = self.solve(seconds, here=True, simple=True) or self.solve(seconds, here=True)
        if not states:
            return "you cannot win from here"
        if len(states) == 1:
            return "you have won"
        move = self.move(self.step, states[1])
        n = len(states) - 1
        return f"{move}  ({n} {'step' if n == 1 else 'steps'} to win)"

    def frames(self, states, chunk=200):
        """What Draw says of each state of a trace."""
        for i in range(0, len(states), chunk):
            for step in self.model.load(states[i:i + chunk]):
                yield flatten(self.model.eval(step, "Draw"))
