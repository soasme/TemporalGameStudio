"""A game's spec, loaded into manyan and stepped one tick at a time.

Nothing here evaluates TLA+: manyan does, the same engine that checks the
game. What we add is a small root module, built in memory with manyan's IR,
that extends the game and closes it off from the outside world:

    ---- MODULE Play ----
    EXTENDS Pong, TLC
    VARIABLE studio                             \\* the last step's Sound and Effects
    PlayKeysDown(K)    == {K \\cap TLCGet(R).held}
    PlayKeysPressed(K) == {K \\cap TLCGet(R).tapped}
    PlayMousePosition(w, h) == {<<Clamp(TLCGet(R).x, 0, w-1), Clamp(TLCGet(R).y, 0, h-1)>>}
    PlayInit == Init /\\ studio = <<>>
    PlayNext == Next /\\ studio' = <<Sound, Effects>>
    ====
    CONSTANTS KeysDown <- PlayKeysDown  KeysPressed <- PlayKeysPressed
              MousePosition <- PlayMousePosition

Before each tick the real input goes into TLC's register R, so the sets that
the player's \\E ranges over are singletons. Whatever nondeterminism is left
belongs to the game, and `Game` rolls dice for it.

manyan remembers every state it has found. To let go of them, and to rewind,
reload or replay, we load the module again with other states as PlayInit.
"""
import engine as ir
import graph
import host
import library

from .config import ModelValue
from .errors import explain
from .files import absolute, base, defines, folder, sources, stem
from .values import StudioError, items, plain

REGISTER = 7777777

for file, source in library.MODULES.items():   # so that a spec anywhere can extend them
    ir.provide(stem(file), source)


def ask(f, *args):
    """f(*args), or what is wrong with the spec."""
    r = f(*args)
    if type(r) is dict and list(r) == ["error"]:
        raise StudioError(r["error"])
    return r


class Model:
    goals = 0
    loaded = None    # the one that the library holds, which holds one

    def __init__(self, spec, cfg):
        self.spec, self.cfg = absolute(spec), cfg
        if not host.exists(self.spec):
            raise StudioError(f"no such file: {spec}")
        self.name = base(stem(self.spec))
        self.leaving = None   # called with a way to evaluate in it, before the library lets go of it

    def defines(self, op):
        return defines(sources(self.spec).values(), op)

    # --- building the root module
    def build(self, starts, goal=None, simple=False, survey=False):
        """Build the root module. With a goal, a predicate, it is a model to search rather than to play: any
        player and any dice, and the claim that the goal is never reached, whose counterexample reaches it.
        A `simple` player presses one key at a time."""
        old, Model.loaded = Model.loaded, None
        if old and old.leaving:
            old.leaving(lambda expr: ask(ir.eval, old.first, expr))
        ir.new()
        name, op, call = ir.name, ir.op, ir.call

        def read(field):
            return ir.field(call("TLCGet", [ir.integer(REGISTER)]), field)

        def studio(value, primed=False):
            v = name("studio")
            return op(ir.EQ, [op(ir.PRIME, [v]) if primed else v, value])

        ir.module("Play")
        if goal and not goal.isalnum():   # an expression: give it a name, in a module between
            Model.goals += 1
            between = f"PlayGoal{Model.goals}"
            ir.provide(between, f"---- MODULE {between} ----\nEXTENDS {self.name}\nPlayWanted ==\n  {goal if chr(10) in goal else goal.strip()}\n====\n")
            ir.extends(between)
            goal = "PlayWanted"
        else:
            ir.extends(self.name)
        ir.extends("TLC")
        if goal:
            if simple:
                ir.replace("KeysDown", "OneAtATime")
                ir.replace("KeysPressed", "OneAtATime")
            return self.build_survey(starts, goal) if survey else self.build_search(starts, goal, simple)
        ir.variable("studio")
        for n, field in (("KeysDown", "held"), ("KeysPressed", "tapped")):
            known = op(ir.SUBSETEQ, [name("K"), read("keys")])
            check = call("Assert", [known, ir.string(f"{n} asks for a key that does not exist")])
            ir.define("Play" + n, ["K"], ir.if_(check, op(ir.SET_ENUM, [op(ir.CAP, [name("K"), read(field)])]),
                                                op(ir.SET_ENUM, [])))

        def within(field, size):
            return call("Clamp", [read(field), ir.integer(0), call("-", [name(size), ir.integer(1)])])
        ir.define("PlayMousePosition", ["w", "h"], op(ir.SET_ENUM, [op(ir.TUPLE, [within("x", "w"), within("y", "h")])]))

        if starts is None:
            init = op(ir.AND, [name(self.cfg["init"][0]), studio(op(ir.TUPLE, []))])
        else:
            init = op(ir.OR_LIST, [
                op(ir.AND_LIST, [studio(ir.integer(i))] + [op(ir.EQ, [name(k), self.node(v)]) for k, v in state.items()])
                for i, state in enumerate(starts)])
        ir.define("PlayInit", [], init)
        sound = op(ir.TUPLE, [name(n) for n in ("Sound", "Effects") if self.defines(n)])
        ir.define("PlayNext", [], op(ir.AND, [name(self.cfg["next"][0]), studio(sound, primed=True)]))

        self.configure("PlayNext", ("KeysDown", "KeysPressed", "MousePosition"))
        for inv in self.cfg["invariants"]:
            ir.model(ir.INVARIANT, inv)
        for k in ("KeysDown", "KeysPressed", "MousePosition"):
            ir.replace(k, "Play" + k)

    def explain(self, err, starts=None, operator=None):
        """A better error than err, which came of stepping from `starts` or of evaluating `operator` there.

        manyan says where an error is when it checks, not when it steps, so check that one state.
        """
        from .game import KEYS
        try:
            self.build(starts, operator or "TRUE")
            ir.search(folder(self.spec), 2, 1, "", 0)
            where = ir.where()
        except StudioError:
            where = None
        message, place = explain(str(err), where if where and where[0] != "Play" else None, sources(self.spec), KEYS)
        return StudioError(message, place)

    def build_search(self, starts, goal, simple=False):
        ir.define("PlayInit", [], ir.name(self.cfg["init"][0]) if starts is None else ir.op(ir.OR_LIST, [
            ir.op(ir.AND_LIST, [ir.op(ir.EQ, [ir.name(k), self.node(v)]) for k, v in state.items()]) for state in starts]))
        ir.define("PlayGoal", [], ir.op(ir.NOT, [ir.name(goal) if goal != "TRUE" else ir.boolean(False)]))
        self.configure(self.cfg["next"][0], ("KeysDown", "KeysPressed") if simple else ())
        ir.model(ir.INVARIANT, "PlayGoal")
        self.bound()

    def build_survey(self, starts, goal):
        """All plays, with a variable that says where the goal is reached."""
        ir.variable("studio")

        def mark(primed=False):
            v = ir.name("studio")
            value = ir.boolean(False) if goal == "FALSE" else ir.name(goal)
            return ir.op(ir.EQ, [ir.op(ir.PRIME, [v]) if primed else v, ir.op(ir.PRIME, [value]) if primed else value])
        init = ir.name(self.cfg["init"][0]) if starts is None else ir.op(ir.OR_LIST, [
            ir.op(ir.AND_LIST, [ir.op(ir.EQ, [ir.name(k), self.node(v)]) for k, v in state.items()]) for state in starts])
        ir.define("PlayInit", [], ir.op(ir.AND, [init, mark()]))
        ir.define("PlayNext", [], ir.op(ir.AND, [ir.name(self.cfg["next"][0]), mark(True)]))
        self.configure("PlayNext")
        self.bound()

    def bound(self):
        ir.model(ir.CHECK_DEADLOCK, "FALSE")
        if self.cfg["view"]:
            ir.model(ir.VIEW, self.cfg["view"][0])
        for c in self.cfg["constraints"]:
            ir.model(ir.CONSTRAINT, c)

    def configure(self, next_, taken=()):
        """`taken` are operators that we replace ourselves."""
        ir.model(ir.INIT, "PlayInit")
        ir.model(ir.NEXT, next_)
        for k, v in self.cfg["constants"].items():
            ir.assign(k, self.constant(v))
        for k, v in self.cfg["replace"].items():
            if k not in taken:
                ir.replace(k, v)

    def constant(self, v):
        if type(v) is frozenset:
            return ir.op(ir.SET_ENUM, [self.constant(x) for x in v])
        return ir.model_value(str(v)) if isinstance(v, ModelValue) else self.node(v)

    def node(self, v):
        """An IR expression for a value."""
        if type(v) is bool:
            return ir.boolean(v)
        if type(v) is int:
            return ir.integer(v)
        if type(v) is str:
            return ir.string(v)
        seq = items(v)
        if seq is not None:
            return ir.op(ir.TUPLE, [self.node(x) for x in seq])
        if "#set" in v:
            return ir.op(ir.SET_ENUM, [self.node(x) for x in v["#set"]])
        if "#map" in v:
            def join(ps):  # k1 :> v1 @@ k2 :> v2 @@ ..., as a balanced tree
                if len(ps) == 1:
                    return ir.call(":>", [self.node(ps[0][0]), self.node(ps[0][1])])
                return ir.call("@@", [join(ps[:len(ps) // 2]), join(ps[len(ps) // 2:])])
            return join(v["#map"])
        if "#tla" in v:  # a model value: the constant that was given it
            for k, c in self.cfg["constants"].items():
                if isinstance(c, ModelValue) and c == v["#tla"]:
                    return ir.name(k)
            raise StudioError(f"cannot write {v['#tla']} back into a spec")
        return ir.record(list(v), [self.node(x) for x in v.values()])

    # --- running it
    def load(self, starts=None):
        """Load the spec, to begin in any of `starts` (by default, in Init). Returns the steps."""
        self.build(starts)
        out = ir.explore(folder(self.spec))
        if out:
            unset = out.partition("The constant parameter ")[2].partition(" is not assigned")[0]
            if unset:
                raise StudioError(f"nothing says what the constant {unset} is. Write  CONSTANT {unset} = 1  in {base(stem(self.spec))}.cfg")
            message, place = explain(errors(out) or "manyan could not load the spec", None, sources(self.spec))
            raise StudioError(message, place)
        try:
            steps = [apart(s) for s in ask(ir.initial)]
        except StudioError as err:
            raise self.explain(err, starts) from None
        if steps:
            self.first, Model.loaded = steps[0]["id"], self
        if starts is not None:
            steps.sort(key=lambda s: s["studio"])
        return steps

    def search(self, starts, goal, seconds=0, workers=1, simple=False):
        """The states of a shortest play that reaches the goal; [] if there is none, None if time ran out.

        The library holds one model, so whoever was playing has to load theirs again.
        """
        self.build(starts, goal, simple)
        (status, states, _), out = ir.search(folder(self.spec), seconds, workers, "", 0)
        if status in (0, 12):
            return states
        if status in (124, 125):
            return None
        raise self.stopped(out, status)

    def stopped(self, out, status):
        """The error for a search that came to nothing. What is wrong in PlayGoal is wrong in the --goal."""
        said, where = errors(out), ir.where()
        if "Parse Error" in out and " in PlayGoal" in out:
            return StudioError("the goal is not an expression that can be read")
        for end in ("\nError: The error occurred when", "\nError: The behavior up to"):   # it broke on the way: only the message
            if end in out:
                said = out.partition("\nError: ")[2].partition(end)[0]
        if where and where[0].startswith("Play"):
            where = None
        return StudioError(explain(said, where, sources(self.spec))[0] or f"manyan stopped with exit status {status}")

    def survey(self, starts, goal, seconds=0, workers=1):
        """What the graph of every state says, as a Survey; None if time ran out."""
        return self.graph(starts, goal, seconds, workers, 0, lambda file: Survey(*graph.survey(file)))

    def levels(self, goal, seconds=0, workers=1, seed=0):
        """[(a start, as text, ticks to the soonest goal or -1, the states it leads to, the traps among them)]; None if time ran out."""
        return self.graph(None, goal, seconds, workers, seed, graph.levels)

    def graph(self, starts, goal, seconds, workers, seed, read):
        file = f"{host.tempdir()}/graph.dot"
        self.build(starts, goal, survey=True)
        try:
            (status, _, _), out = ir.search(folder(self.spec), seconds, workers, file, seed)
            if status in (124, 125):
                return None
            if status:
                raise self.stopped(out, status)
            return read(file)
        finally:
            if host.exists(file):
                host.remove(file)
            host.remove(folder(file))

    def next(self, step, keys, held=(), tapped=(), mouse=(0, 0)):
        """Every state the game can step to, given what the player is doing."""
        def names(ks):
            return "{" + ",".join([f'"{k}"' for k in sorted(ks)]) + "}"
        self.eval(step, f"TLCSet({REGISTER}, [keys |-> {names(keys)}, held |-> {names(held)}, "
                        f"tapped |-> {names(tapped)}, x |-> {int(mouse[0])}, y |-> {int(mouse[1])}])")
        try:
            return [apart(s) for s in ask(ir.next, step["id"])]
        except StudioError as err:
            raise self.explain(err, [step["state"]]) from None

    def eval(self, step, expr):
        try:
            # manyan 0.36.5 gives a function over a product, such as Cells of Grid, only once it is worked out.
            whole = expr if expr.startswith("TLCSet") else f"TLCEval(\n{expr})"
            return plain(ask(ir.eval, step["id"], whole))
        except StudioError as err:
            if not expr.isalnum():
                raise
            raise self.explain(err, [step["state"]], expr) from None


class Survey:
    """Every state there is, counted. A way is a list of states, as text; a trap a state from which there is no
    way to the goal, and an end one from which there is no way at all."""

    def __init__(self, states, starts, steps, deepest, goals, soonest, traps, trap, ends, end):
        self.states, self.starts, self.steps, self.deepest = states, starts, steps, deepest
        self.goals, self.soonest, self.traps, self.trap, self.ends, self.end = goals, soonest, traps, trap, ends, end


def record(label):
    """A state as manyan writes it, as an expression for a record."""
    parts = [p.removeprefix("/\\ ").partition(" = ") for p in label.split("\n/\\ ")]
    return "[" + ", ".join([f"{k} |-> {v}" for k, _, v in parts if k != "studio"]) + "]"


def apart(step):
    """Take our own variable out of a step's state."""
    step["studio"] = step["state"].pop("studio")
    return step


NOISE = ("manyan version", "Parsing file", "Semantic ", "Starting", "Finished", "Computing", "*** ",
         "Error: Parsing or semantic analysis failed")


def errors(out):
    """The useful part of a report on a model that does not load."""
    lines = {x: 0 for x in out.split("\n") if x.strip() and not x.startswith(NOISE)}
    return "\n".join(list(lines)[:12]).removeprefix("Error: ")
