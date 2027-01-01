"""Tests of a game: tgstudio test Snake.tla runs Snake.test, which looks like

    test eats and grows
        given food = <<3, 1>>
        hold right
        expect Len(snake) = 3
        expect plays PlayTone(660, 60)

A line is a step: a word, and what it is about, which may go on over lines that
are further in. What is expected is TLA+, evaluated where the game then is.
STEPS has the words.
"""
import engine
import host

from . import config
from .branches import Probes, clipped
from .files import folder, sources, stem, text
from .game import KEYS, Dice, Game, RandomPlayer
from .rules import EFFECTS, MUSIC, RULES, SOUNDS, Nothing, Screen
from .values import StudioError, flatten, fmt, show

LIMIT = 10000   # ticks that an `until` waits; it always plays one


class Failed(Exception):
    pass


class Test:
    def __init__(self, name, line):
        self.name, self.line, self.steps = name, line, []


def read(source, path):
    """The tests in a file. What stands before the first is done at the start of each."""
    tests, first, now = [], [], None
    deep = 0
    steps = first
    for n, line in enumerate(source.split("\n"), 1):
        line = line.split("\\*")[0].rstrip()
        words = line.strip()
        if not words:
            continue
        verb, _, rest = words.partition(" ")
        indent = len(line) - len(line.lstrip())
        if verb == "test" and indent == 0:
            now = Test(rest.strip(), n)
            if not now.name or any(t.name == now.name for t in tests):
                raise StudioError(f"{path}, line {n}: a test needs a name of its own")
            tests.append(now)
            steps = now.steps
            deep = None
        elif steps and deep is not None and indent > deep:
            steps[-1][2] += "\n" + line   # in its column, as the lists of TLA+ go by those
        elif verb in STEPS:
            # what it is about, in its column too
            at = line.index(verb) + len(verb)
            steps.append([n, verb, " " * at + line[at:] if rest.strip() else ""])
            deep = indent
        else:
            raise StudioError(f"{path}, line {n}: a step cannot begin with {verb!r}; the words are test, {', '.join(STEPS)}")
    for t in tests:
        t.steps = [[*s] for s in first] + t.steps
    return tests


def commands(frame):
    """Every command of a frame, with those inside Smooth and Animation."""
    out = []
    for cmd in frame:
        if cmd[0] == "Smooth":
            out += commands(cmd[3])
        elif cmd[0] == "Animation":
            for f in cmd[2]:
                out += commands(f)
        out.append(cmd)
    return out


class Bench:
    """Runs the tests of one file, sharing what is slow to make."""

    def __init__(self, spec, path, seconds=60, workers=1, update=False, coverage=False):
        self.screen = Screen(Nothing(), folder(spec))
        self.probes = None
        if coverage:
            self.probes = Probes(sources(spec), [stem(spec) + ".cfg", stem(spec) + ".play.cfg"])
            spec = self.probes.spec(spec)
        self.spec, self.path, self.seconds, self.workers, self.update = spec, path, seconds, workers, update
        self.games, self.cfg = {}, None
        self.updated = 0

    def run(self, test):
        """Run a test. What is wrong, and on which line, or None."""
        self.test, self.mouse, self.ticks, self.shots = test, (0, 0), 0, 0
        self.use(None)
        before = None
        for line, verb, rest in test.steps:
            try:
                if before == "given" != verb:   # once all are given, as each may need the others
                    self.watch()
                before = verb
                STEPS[verb](self, rest)
            except (Failed, StudioError) as err:
                return line, written(verb, rest), str(err)
        return None

    # --- beginning
    def use(self, cfg):
        """FILE.cfg: use these constants, from the beginning. Without it, the ones for playing"""
        cfg = cfg and cfg.strip()
        if cfg not in self.games:
            self.games[cfg] = Game(self.spec, cfg and f"{folder(self.path)}/{cfg}", 1)
        else:
            self.games[cfg].dice = Dice(1)
            self.games[cfg].start()
        self.cfg, self.game = cfg, self.games[cfg]
        if self.probes:
            self.game.model.leaving = self.probes.ask   # the model that knows is gone after

    def seed(self, n):
        """N: these dice, from the beginning. Without it, 1"""
        self.game.dice = Dice(self.count(n))
        self.game.start()

    def start(self, wanted):
        """EXPR: the initial state that is like this"""
        for state in self.game.starts():
            self.game.jump(state)
            if self.true(wanted):
                return
        raise Failed("no state of Init is like that")

    def given(self, rest):
        """VARIABLE = EXPR: change the state, as if the game had come to it"""
        name, eq, value = rest.partition("=")
        value, name = " " * (len(name) + 1) + value, name.strip()
        if not eq or name not in self.game.state:
            raise StudioError(f"write  given VARIABLE = VALUE, with one of {', '.join(self.game.state)}")
        self.game.jump({**self.game.state, name: self.value(value)})

    # --- playing
    def tick(self, held, tapped, where=None):
        if where:
            g = self.game
            steps = g.model.next(g.step, KEYS, held, tapped, self.mouse)
            good = [s for s in steps if g.model.eval(s, where) is True]
            if not good:
                raise Failed(f"of the {len(steps)} ways it can go, none is like that")
            g.step = good[0]
        else:
            self.game.tick(held, tapped, self.mouse)
        self.ticks += 1
        self.watch()

    def watch(self):
        if self.game.violated:
            raise Failed(f"the invariant {', '.join(self.game.violated)} does not hold any more")

    def keys(self, word):
        ks = [k for k in word.split("+") if k]
        for k in ks:
            if k not in KEYS:
                raise StudioError(f'there is no key called "{k}"')
        return ks

    def hold(self, rest, held=None):
        """KEYS [N], KEYS until EXPR: hold them, as in `right+space`, for N ticks, or until it is true. With `where EXPR` after it, the dice fall that way"""
        rest, _, where = f" {rest}".partition(" where ")
        rest, until, wanted = rest.partition("until ")
        words = rest.split()
        if held is None:
            if not words:
                raise StudioError("which keys?")
            held, words = self.keys(words[0]), words[1:]
        if until:
            for i in range(LIMIT):
                self.tick(held, held if i == 0 else [], where)
                if self.true(wanted):
                    return
            raise Failed(f"that did not happen in {LIMIT} ticks")
        for i in range(self.count(" ".join(words) or "1")):
            self.tick(held, held if i == 0 else [], where)

    def wait(self, rest):
        """[N], until EXPR: hold nothing"""
        self.hold(rest, [])

    def press(self, rest):
        """KEYS...: tap them, a tick for each; `up+space` is both at once. It can have `where EXPR` too"""
        rest, _, where = f" {rest}".partition(" where ")
        if not rest.split():
            raise StudioError("which keys?")
        for word in rest.split():
            ks = self.keys(word)
            self.tick(ks, ks, where)

    def point(self, rest):
        """X Y, or an expression for a position: put the mouse there"""
        words = rest.split()
        at = [int(w) for w in words] if len(words) == 2 and all(w.isdigit() for w in words) else self.value(rest)
        if type(at) is not list or len(at) != 2 or any(type(n) is not int for n in at):
            raise StudioError("give a position, as  40 30  or  <<x, y>>")
        self.mouse = tuple(at)

    def click(self, rest):
        """The same, and press the left button"""
        self.point(rest)
        self.tick(["mouse_left"], ["mouse_left"])

    def play(self, rest):
        """[N]: N ticks (1000) of a random player, who draws every frame, too"""
        player = RandomPlayer(self.game.dice.below(10 ** 6))
        for _ in range(self.count(rest or "1000")):
            p = player()
            self.game.tick(**p)
            self.ticks += 1
            self.watch()
            for cmd in commands(self.game.draw()):
                if cmd[0] not in ("Smooth", "Animation"):
                    self.screen.run(cmd)
            self.screen.music(self.game.music())

    # --- looking
    def value(self, expr):
        if not expr.strip():
            raise StudioError("an expression is missing")
        return self.game.model.eval(self.game.step, expr if "\n" in expr else expr.strip())

    def count(self, expr):
        n = int(expr) if expr.strip().isdigit() else self.value(expr)
        if type(n) is not int or n < 0:
            raise StudioError(f"{expr} is not a number of ticks")
        return n

    def true(self, expr):
        v = self.value(expr)
        if type(v) is not bool:
            raise StudioError(f"{expr.strip()} is {fmt(v)}, neither TRUE nor FALSE")
        return v

    def expect(self, rest):
        """EXPR: it is true now. `draws COMMAND`, `plays COMMAND`: it is in this frame, or in the sounds and effects of the last tick, or the music; the name of a command alone will do. `not draws`, `not plays`"""
        words = rest.split()
        whole, rest = rest, rest.strip()
        negative = words[:1] == ["not"] and words[1:2] in (["draws"], ["plays"])
        body = rest.partition(" ")[2].strip() if negative else rest
        verb, _, what = body.partition(" ")
        if verb in ("draws", "plays"):
            seen = commands(self.game.draw() if verb == "draws" else self.game.sound() + self.game.music())
            what = what.strip()
            if what in RULES or what in EFFECTS or what in SOUNDS or what in MUSIC or what in ("Smooth", "Animation"):
                found = any(c[0] == what for c in seen)
                near = [c for c in seen if c[0] == what]
            else:
                want = flatten(self.value(what))
                found = all(any(fmt(c) == fmt(w) for c in seen) for w in want)
                near = [c for c in seen if any(c[0] == w[0] for w in want)]
            if found == negative:
                raise Failed(f"it {verb}:\n" + "\n".join([fmt(c) for c in (near or seen)[:12]] or ["nothing"]))
            return
        if self.true(whole):
            return
        # Of a = b say what a is.
        left, eq, right = rest.partition(" = ")
        if eq and " = " not in right:
            try:
                a, b = fmt(self.value(left)), fmt(self.value(right))
            except StudioError:
                pass
            else:
                raise Failed(f"{left.strip()} is {a}, not {b}")
        raise Failed("it is FALSE")

    def snapshot(self, rest):
        """[NAME]: the frame is what it was when `tgstudio test --update` wrote it down"""
        self.shots += 1
        rest = rest.strip()
        name = "".join([c if c.isalnum() else "-" for c in self.test.name + (f" {rest}" if rest else f" {self.shots}")])
        path = f"{stem(self.path)}.snapshots/{name}.txt"
        # What is in a set may come in any order.
        now = "\n".join([fmt(c) for c in self.game.draw()]) + "\n"
        if self.update:
            if not host.exists(path) or text(path) != now:
                host.mkdir(folder(path))
                host.write(path, now)
                self.updated += 1
            return
        if not host.exists(path):
            raise Failed(f"there is no {path} yet; write it with  tgstudio test --update")
        was, is_ = text(path).strip("\n").split("\n"), now.strip("\n").split("\n")
        if was != is_:
            gone, came = [x for x in was if x not in is_], [x for x in is_ if x not in was]
            raise Failed("the picture has changed (if that is right, --update):\n"
                         + "\n".join([f"- {x}" for x in gone[:8]] + [f"+ {x}" for x in came[:8]] or ["the order"]))

    # --- asking the checker
    def search(self, goal, here=True):
        game = self.game
        state, step = game.state, game.step
        states = game.model.search([state] if here else None, goal, self.seconds, self.workers)
        game.jump(state)
        game.step["studio"] = step.get("studio", [])
        if states is None:
            raise Failed(f"the checker did not know after {self.seconds} seconds; try a smaller world, with  config FILE.cfg")
        return states

    def way(self, states):
        moves = self.game.moves(states)
        return " ".join(moves[:60]) + (" ..." if len(moves) > 60 else "")

    def can(self, rest):
        """EXPR [in N]: from here a player can, with luck, make it true; in N ticks, and in no fewer"""
        goal, exact, n = rest.rpartition(" in ")
        if not exact:
            goal = rest
        states = self.search(goal)
        if not states:
            raise Failed("no player can, whatever the dice")
        if exact and len(states) - 1 != self.count(n):
            raise Failed(f"the shortest way takes {len(states) - 1} ticks, not {self.count(n)}:\n{self.way(states)}")

    def never(self, rest):
        """EXPR: from here no player and no dice can make it true"""
        states = self.search(rest)
        if states:
            raise Failed(f"it takes {len(states) - 1} ticks:\n{self.way(states)}\nand then\n{show(states[-1])}")

    def always(self, rest):
        """can EXPR: wherever a player can get to from here, it can still be made true: there are no traps"""
        word, _, goal = rest.strip().partition(" ")
        if word != "can" or not goal.strip():
            raise StudioError("write  always can EXPR")
        found = self.game.survey(goal.strip(), self.seconds, self.workers, here=True)
        if found is None:
            raise Failed(f"the checker did not know after {self.seconds} seconds; try a smaller world, with  config FILE.cfg")
        if found.traps:
            raise Failed(f"there is no way on from {found.traps} of {found.states} states. The soonest is after {len(found.trap) - 1} ticks:\n"
                         f"{self.way(found.trap)}\nand then\n{show(found.trap[-1])}")

    def check(self, rest):
        """[INVARIANT...]: every play keeps the invariants, those of the .cfg if none are named"""
        invariants = rest.split() or self.game.model.cfg["invariants"]
        if not invariants:
            raise StudioError("which invariants? The .cfg has none")
        states = self.search("~(" + " /\\ ".join(invariants) + ")", here=False)
        if states:
            raise Failed(f"after {len(states) - 1} ticks one does not hold:\n{self.way(states)}\nand then\n{show(states[-1])}")

    def replay(self, rest):
        """FILE: what `tgstudio run --record` saved can still be played"""
        trace = engine.parse(text(f"{folder(self.path)}/{rest.strip()}"))
        if trace["cfg"]:
            self.use(trace["cfg"])
        states = trace["states"]
        steps = self.game.model.load(states)
        for i in range(len(states) - 1):
            if fmt(states[i]) != fmt(states[i + 1]) and self.game.move(steps[i], states[i + 1]) == "?":
                raise Failed(f"step {i + 1} cannot happen any more: from\n{show(states[i])}\nto\n{show(states[i + 1])}")
        self.ticks += len(states) - 1
        self.game.jump(states[-1])
        self.watch()


STEPS = {"config": Bench.use, "seed": Bench.seed, "start": Bench.start, "given": Bench.given,
         "hold": Bench.hold, "press": Bench.press, "wait": Bench.wait, "point": Bench.point, "click": Bench.click,
         "play": Bench.play, "replay": Bench.replay,
         "expect": Bench.expect, "snapshot": Bench.snapshot,
         "can": Bench.can, "never": Bench.never, "always": Bench.always, "check": Bench.check}


def files(path):
    """[(game, its tests)] for a game, a file of tests, or a folder of them."""
    if path.endswith((".tla", ".test")):
        pairs = [(stem(path) + ".tla", stem(path) + ".test")]
    else:
        if host.exists(path + ".tla"):
            return files(path + ".tla")
        try:
            names = sorted([f for f in host.listdir(path) if f.endswith(".test")])
        except OSError:
            raise StudioError(f"{path} is no game, and no folder of games") from None
        pairs = [(f"{path.rstrip('/')}/{stem(f)}.tla", f"{path.rstrip('/')}/{f}") for f in names]
        if not pairs:
            raise StudioError(f"there are no .test files in {path}")
    for spec, tests in pairs:
        if not host.exists(spec):
            raise StudioError(f"no such file: {spec}")
        if not host.exists(tests):
            raise StudioError(f"no such file: {tests}. A test of a game is written like this:\n\n"
                              "test moves right\n    hold right 10\n    expect x > 0")
    return pairs


def written(verb, rest):
    """A step as it was written, less what all its lines are in by."""
    lines = rest.split("\n")
    deep = min([len(x) - len(x.lstrip()) for x in lines[1:]] or [0])
    return "\n".join([f"{verb} {lines[0].strip()}".strip()] + ["    " + x[deep:] for x in lines[1:]])


def covered(probes, say):
    found, never = probes.one_way()
    ways = 2 * len(probes.found)
    say(f"  {len(probes.seen)} of the {ways} ways that the IFs of the spec can go ({100 * len(probes.seen) // max(ways, 1)}%)")
    for file, line, code, value in found:
        say(f"    {file}, line {line}: IF {clipped(code)}   was never {value}")
    if never:
        say(f"    and {never} more were never come to")


def indented(message):
    return "\n".join(["          " + line for line in message.split("\n")])


def run(path, wanted=None, seconds=60, workers=1, update=False, say=print, coverage=False):
    """Run them, and say how it went. The number that failed."""
    passed = failed = updated = 0
    for spec, tests in files(path):
        say(tests)
        bench = Bench(spec, tests, seconds, workers, update, coverage)
        for t in read(text(tests), tests):
            if wanted and wanted.lower() not in t.name.lower():
                continue
            clock = host.clock()
            wrong = bench.run(t)
            took = host.clock() - clock
            if wrong is None:
                passed += 1
                say(f"  ok    {t.name}" + (f"  ({took:.1f} s)" if took > 1 else ""))
            else:
                failed += 1
                line, step, why = wrong
                say(f"  FAIL  {t.name}\n        {tests}, line {line}, after {bench.ticks} tick{'' if bench.ticks == 1 else 's'}:\n"
                    f"{indented(step)}\n        {why.replace(chr(10), chr(10) + '        ')}")
                if step.split()[0] in ("expect", "hold", "press", "wait", "click", "play"):
                    say("        The state:\n" + indented("\n".join([clipped(x, 200) for x in show(bench.game.state).split("\n")])))
        updated += bench.updated
        if bench.probes:
            bench.game.start()   # leaves the last model
            for game in bench.games.values():
                game.model.leaving = None
            covered(bench.probes, say)
            bench.probes.close()
    say(f"{passed} passed, {failed} failed" + (f", {updated} snapshots written" if update else ""))
    if not passed + failed:
        raise StudioError("no test has a name like that")
    return failed
