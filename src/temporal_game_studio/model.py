"""A game's spec, loaded into manyan and stepped one tick at a time.

Nothing here evaluates TLA+: manyan does, the same engine that checks the
game. What we add is a small root module, built in memory with manyan's IR,
that extends the game and closes it off from the outside world:

    ---- MODULE Play ----
    EXTENDS Pong, TLC
    VARIABLE studio                             \\* the last step's Sound
    PlayHeld(K)    == {K \\cap TLCGet(R).held}
    PlayTapped(K)  == {K \\cap TLCGet(R).tapped}
    PlayMouse(w, h) == {<<Clamp(TLCGet(R).x, 0, w-1), Clamp(TLCGet(R).y, 0, h-1)>>}
    PlayInit == Init /\\ studio = <<>>
    PlayNext == Next /\\ studio' = Sound
    ====
    CONSTANTS Held <- PlayHeld  Tapped <- PlayTapped  Mouse <- PlayMouse

Before each tick the real input goes into TLC's register R, so the sets that
the player's \\E ranges over are singletons. Whatever nondeterminism is left
belongs to the game, and `Game` rolls dice for it.

manyan remembers every state it has found. To let go of them, and to rewind,
reload or replay, we load the module again with other states as PlayInit.
"""
import ctypes
import json
import os
import re

import manyan
from manyan import IR

from .config import ModelValue
from .values import StudioError, items

LIBRARY = os.path.join(os.path.dirname(os.path.abspath(__file__)), "tla")
REGISTER = 7777777
STANDARD = {"Naturals", "Integers", "Reals", "Sequences", "FiniteSets", "Bags", "TLC"}


def sources(spec):
    """The text of the spec and of every module beside it that it extends, by path."""
    out, todo = {}, [os.path.abspath(spec)]
    while todo:
        path = todo.pop()
        if path in out or not os.path.exists(path):
            continue
        with open(path, encoding="utf-8") as f:
            out[path] = f.read()
        m = re.search(r"^\s*EXTENDS\s+(\w+(?:\s*,\s*\w+)*)", out[path], re.M)
        for name in re.split(r"\s*,\s*", m[1]) if m else ():
            todo.append(os.path.join(os.path.dirname(path), name + ".tla"))
    return out


class Library:
    """The calls of manyan's C library that its Python package does not wrap yet."""

    def __init__(self):
        self.lib = manyan._load()
        self.lib.manyan_explore_ir.restype = ctypes.c_int
        self.lib.manyan_explore_ir.argtypes = [ctypes.c_void_p, ctypes.POINTER(manyan._Options)]

    def explore(self, ir, **options):
        """Load a model. Returns (exit status, what manyan printed)."""
        keep = []
        o = manyan._options("explore", "", options, keep)
        return manyan._held(lambda: self.lib.manyan_explore_ir(ir._ir, ctypes.byref(o)))

    def ask(self, name, *args):
        answer = getattr(self.lib, name)(*args)
        if answer is None:
            raise StudioError("manyan has no model loaded")
        r = json.loads(answer)
        if type(r) is dict and set(r) == {"error"}:
            raise StudioError(r["error"])
        return r


class Model:
    def __init__(self, spec, cfg):
        self.spec, self.cfg = os.path.abspath(spec), cfg
        if not os.path.exists(self.spec):
            raise StudioError(f"no such file: {spec}")
        self.name = os.path.splitext(os.path.basename(self.spec))[0]
        self.manyan = Library()

    def defines(self, op):
        return any(re.search(rf"^{op}\s*==", text, re.M) for text in sources(self.spec).values())

    # --- building the root module
    def build(self, starts):
        ir = IR()
        name, op, call = ir.name, ir.op, ir.call

        def define(n, body, *params):
            ir.add(ir.define(n, [ir.param(p, 0) for p in params], body), 0)

        def read(field):
            return ir.field(call("TLCGet", [ir.int(REGISTER)]), field)

        def studio(value, primed=False):
            v = name("studio")
            return op(ir.EQ, [op(ir.PRIME, [v]) if primed else v, value])

        ir.module("Play")
        ir.extends(self.name)
        ir.extends("TLC")
        ir.add(ir.variable("studio"), 0)
        for n, field in (("Held", "held"), ("Tapped", "tapped")):
            known = op(ir.SUBSETEQ, [name("K"), read("keys")])
            check = call("Assert", [known, ir.string(f"{n} asks for a key that does not exist")])
            define("Play" + n, ir.if_(check, op(ir.SET_ENUM, [op(ir.CAP, [name("K"), read(field)])]),
                                      op(ir.SET_ENUM, [])), "K")

        def within(field, size):
            return call("Clamp", [read(field), ir.int(0), call("-", [name(size), ir.int(1)])])
        define("PlayMouse", op(ir.SET_ENUM, [op(ir.TUPLE, [within("x", "w"), within("y", "h")])]), "w", "h")

        if starts is None:
            init = op(ir.AND, [name(self.cfg["init"][0]), studio(op(ir.TUPLE, []))])
        else:
            init = op(ir.OR_LIST, [
                op(ir.AND_LIST, [studio(ir.int(i)), *(op(ir.EQ, [name(k), self.node(ir, v)])
                                                      for k, v in state.items())])
                for i, state in enumerate(starts)])
        define("PlayInit", init)
        sound = name("Sound") if self.defines("Sound") else op(ir.TUPLE, [])
        define("PlayNext", op(ir.AND, [name(self.cfg["next"][0]), studio(sound, primed=True)]))

        ir.model(ir.INIT, "PlayInit")
        ir.model(ir.NEXT, "PlayNext")
        ir.model(ir.CHECK_DEADLOCK, "FALSE")
        for inv in self.cfg["invariants"]:
            ir.model(ir.INVARIANT, inv)
        for k, v in self.cfg["constants"].items():
            ir.assign(k, self.constant(ir, v))
        for k, v in {**self.cfg["replace"], "Held": "PlayHeld", "Tapped": "PlayTapped",
                     "Mouse": "PlayMouse"}.items():
            ir.replace(k, v)
        if ir.error:
            raise StudioError(f"cannot build the root module: {ir.error}")
        return ir

    def constant(self, ir, v):
        if type(v) is frozenset:
            return ir.op(ir.SET_ENUM, [self.constant(ir, x) for x in v])
        if type(v) is ModelValue:
            return ir.model_value(v)
        return ir.bool(int(v)) if type(v) is bool else ir.int(v) if type(v) is int else ir.string(v)

    def node(self, ir, v):
        """An IR expression for a value."""
        go = lambda x: self.node(ir, x)
        if type(v) is bool:
            return ir.bool(int(v))
        if type(v) is int:
            return ir.int(v)
        if type(v) is str:
            return ir.string(v)
        seq = items(v)
        if seq is not None:
            return ir.op(ir.TUPLE, [go(x) for x in seq])
        if "#set" in v:
            return ir.op(ir.SET_ENUM, [go(x) for x in v["#set"]])
        if "#map" in v:
            def join(ps):  # k1 :> v1 @@ k2 :> v2 @@ ..., as a balanced tree
                if len(ps) == 1:
                    return ir.call(":>", [go(ps[0][0]), go(ps[0][1])])
                return ir.call("@@", [join(ps[:len(ps) // 2]), join(ps[len(ps) // 2:])])
            return join(v["#map"])
        if "#tla" in v:  # a model value: the constant that was given it
            for k, c in self.cfg["constants"].items():
                if type(c) is ModelValue and c == v["#tla"]:
                    return ir.name(k)
            raise StudioError(f"cannot write {v['#tla']} back into a spec")
        return ir.record(list(v), [go(x) for x in v.values()])

    # --- running it
    def load(self, starts=None):
        """Load the spec, to begin in any of `starts` (by default, in Init). Returns the steps."""
        folder = os.path.dirname(self.spec)
        status, out = self.manyan.explore(
            self.build(starts), properties=[f"TLA-Library={folder}{os.pathsep}{LIBRARY}"])
        if status:
            raise StudioError(errors(out) or f"manyan stopped with exit status {status}")
        steps = self.manyan.ask("manyan_initial")
        for s in steps:
            s["studio"] = s["state"].pop("studio")
        if starts is not None:
            steps.sort(key=lambda s: s["studio"])
        return steps

    def next(self, step, keys, held=(), tapped=(), mouse=(0, 0)):
        """Every state the game can step to, given what the player is doing."""
        def names(ks):
            return "{" + ",".join(f'"{k}"' for k in sorted(ks)) + "}"
        self.eval(step, f"TLCSet({REGISTER}, [keys |-> {names(keys)}, held |-> {names(held)}, "
                        f"tapped |-> {names(tapped)}, x |-> {int(mouse[0])}, y |-> {int(mouse[1])}])")
        steps = self.manyan.ask("manyan_next", step["id"])
        for s in steps:
            s["studio"] = s["state"].pop("studio")
        return steps

    def eval(self, step, expr):
        return self.manyan.ask("manyan_eval", step["id"], expr.encode())


def errors(out):
    """The useful part of a report on a model that does not load."""
    noise = re.compile(r"manyan version|Parsing file|Semantic |Starting|Finished|Computing|\*\*\* |"
                       r"Error: Parsing or semantic analysis failed")
    lines = dict.fromkeys(x for x in out.splitlines() if x.strip() and not noise.match(x))
    return "\n".join([*lines][:12])
