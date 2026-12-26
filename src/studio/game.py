"""A running game: the current state, and the ways it changes."""
import host

from . import config
from .model import Model
from .values import StudioError, flatten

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

    def __init__(self, spec, cfg=None, seed=None):
        if cfg and not host.exists(cfg):
            raise StudioError(f"no such file: {cfg}")
        self.model = Model(spec, config.read(cfg) if cfg else config.for_play(spec))
        if not self.model.defines("Draw"):
            raise StudioError(f"{spec} does not define Draw")
        self.dice = Dice(seed)
        self.step = None
        self.start()
        self.window = {"title": self.model.name, "width": 640, "height": 480, "fps": 60}
        if self.model.defines("Window"):
            self.window.update(self.model.eval(self.step, "Window"))
        self.window.setdefault("tps", self.window["fps"])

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
        self.jump(self.dice.choice(steps)["state"])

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
        return flatten(self.model.eval(self.step, "Draw"))

    def sound(self):
        """The sounds of the step just taken."""
        return flatten(self.step["studio"])

    def reload(self, state):
        """Pick up an edited spec, keeping the values of the variables it still has."""
        self.start()
        self.jump({k: state.get(k, v) for k, v in self.state.items()})

    def frames(self, states, chunk=200):
        """What Draw says of each state of a trace."""
        for i in range(0, len(states), chunk):
            for step in self.model.load(states[i:i + chunk]):
                yield flatten(self.model.eval(step, "Draw"))
