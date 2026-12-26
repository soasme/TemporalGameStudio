"""tstudio: make games by writing TLA+."""
import argparse
import json
import os
import re
import subprocess
import sys
import tempfile

import manyan

from . import __version__
from .game import Game, RandomPlayer
from .model import LIBRARY
from .rules import Raylib
from .values import StudioError, show

TEMPLATE = r'''------------------------------ MODULE {name} ------------------------------
EXTENDS Studio

CONSTANTS W, H          \* set in {name}.play.cfg (to play) and {name}.cfg (to check)

VARIABLES x, y

Size   == 32
Window == [title |-> "{name}", width |-> W, height |-> H]
Arrows == {{"left", "right", "up", "down"}}

Init ==
    /\ x = (W - Size) \div 2
    /\ y = (H - Size) \div 2

Axis(keys, neg, pos) ==
    (IF pos \in keys THEN 4 ELSE 0) - (IF neg \in keys THEN 4 ELSE 0)

Tick(keys) ==
    /\ x' = Clamp(x + Axis(keys, "left", "right"), 0, W - Size)
    /\ y' = Clamp(y + Axis(keys, "up", "down"), 0, H - Size)

Next == \E keys \in Held(Arrows) : Tick(keys)

Draw == <<
    Clear("raywhite"),
    Rect(x, y, Size, Size, "maroon"),
    Text("arrow keys to move", 10, 10, 20, "gray")
  >>

InBounds == x \in 0..(W - Size) /\ y \in 0..(H - Size)
=============================================================================
'''


def cmd_new(a):
    name = os.path.basename(os.path.normpath(a.path))
    name = re.sub(r"\W", "", name[:1].upper() + name[1:])
    if not re.match(r"[A-Za-z]", name):
        raise StudioError("the game's name must start with a letter")
    files = {f"{name}.tla": TEMPLATE.format(name=name),
             f"{name}.cfg": "\\* A small world for the model checker: tstudio check\n"
                            "CONSTANTS\n    W = 64\n    H = 48\nINIT Init\nNEXT Next\nINVARIANT InBounds\n",
             f"{name}.play.cfg": "\\* The world you play in: tstudio run\nCONSTANTS\n    W = 640\n    H = 360\n"}
    os.makedirs(a.path, exist_ok=True)
    for f in files:
        if os.path.exists(os.path.join(a.path, f)):
            raise StudioError(f"{os.path.join(a.path, f)} already exists")
    for f, src in files.items():
        with open(os.path.join(a.path, f), "w", encoding="utf-8") as out:
            out.write(src)
    spec = os.path.join(a.path, name + ".tla")
    print(f"created {spec}\n\n  tstudio run --watch {spec}\n  tstudio check {spec}")


def cmd_run(a):
    from .window import Window
    game = Game(a.spec, a.cfg, a.seed)
    if a.tps:
        game.window["tps"] = a.tps
    states = [] if a.record else None
    Window(game).play(watch=a.watch, record=states)
    if a.record:
        save(a.record, a.spec, a.cfg, states)
        print(f"recorded {len(states)} states; watch them with  tstudio replay {a.spec} {a.record}")


def cmd_sim(a):
    """Random play without a window. Draw is evaluated too, so its mistakes show up."""
    game, player = Game(a.spec, a.cfg, a.seed), RandomPlayer(a.seed)
    ray = Raylib(Nothing())
    for run in range(a.runs):
        if run:
            game.start()
        for i in range(a.ticks + 1):
            for cmd in game.draw():
                ray.run(cmd)
            if game.violated:
                print(f"Violated at tick {i} of run {run + 1}: {', '.join(game.violated)}\n{show(game.state)}")
                return 1
            if i < a.ticks and game.tick(**player()):
                for cmd in game.sound():
                    ray.run(cmd)
    print(f"ok: {a.runs} run(s) of {a.ticks} ticks, "
          f"invariants: {', '.join(game.model.cfg['invariants']) or 'none'}")
    if a.verbose:
        print(show(game.state))


class Nothing:
    """A raylib that does nothing, so that commands can be checked without a window."""

    def __getattr__(self, name):
        return lambda *args: 0


def save(path, spec, cfg, states):
    """Write a trace, noting which .cfg it was made with (None: the one for playing)."""
    cfg = cfg and os.path.relpath(cfg, os.path.dirname(os.path.abspath(spec)))
    with open(path, "w", encoding="utf-8") as f:
        json.dump({"cfg": cfg, "states": states}, f)


def cmd_check(a):
    base = os.path.splitext(a.spec)[0]
    cfg = a.cfg or base + ".cfg"
    for f in (a.spec, cfg):
        if not os.path.exists(f):
            raise StudioError(f"no such file: {f}")
    trace = os.path.splitext(cfg)[0] + ".trace"
    with tempfile.TemporaryDirectory() as tmp:
        result = os.path.join(tmp, "result.json")
        # -deadlock turns deadlock checking *off*: a game that has ended may stop.
        code = subprocess.call([manyan.find_manyan_bin(), f"-DTLA-Library={LIBRARY}", "-deadlock",
                                "-noGenerateSpecTE", "-workers", "auto", "-result", result,
                                "-config", os.path.abspath(cfg), *a.manyan, a.spec])
        states = []
        if os.path.exists(result):
            with open(result, encoding="utf-8") as f:
                states = json.load(f).get("states") or []
    if states:
        save(trace, a.spec, cfg, states)
        print(f"\nsaved these {len(states)} states; watch them with  tstudio replay {a.spec} {trace}", flush=True)
        if a.replay:
            replay(a.spec, cfg, states, a.tps)
    return code


def cmd_replay(a):
    with open(a.trace, encoding="utf-8") as f:
        t = json.load(f)
    # Draw a trace with the constants it was made with.
    cfg = t["cfg"] and os.path.join(os.path.dirname(os.path.abspath(a.spec)), t["cfg"])
    replay(a.spec, a.cfg or cfg, t["states"], a.tps)


def replay(spec, cfg, states, tps):
    from .window import Window
    Window(Game(spec, cfg)).replay(states, tps)


def main(argv=None):
    p = argparse.ArgumentParser(prog="tstudio", description="Make games by writing TLA+.")
    p.add_argument("--version", action="version", version=__version__)
    sub = p.add_subparsers(dest="cmd", required=True, metavar="command")

    def command(name, f, help, spec=True):
        s = sub.add_parser(name, help=help, description=help)
        s.set_defaults(f=f)
        if spec:
            s.add_argument("spec", help="the game, a .tla file")
            s.add_argument("--cfg", help="use this .cfg file")
        return s

    s = command("new", cmd_new, "start a new game", spec=False)
    s.add_argument("path", help="folder to create it in; its name becomes the module name")
    s = command("run", cmd_run, "play a game")
    s.add_argument("--watch", action="store_true", help="reload when the spec changes, keeping the state")
    s.add_argument("--record", metavar="FILE", help="save every state as a trace")
    s.add_argument("--seed", type=int, help="make the dice repeatable")
    s.add_argument("--tps", type=int, help="ticks per second")
    s = command("sim", cmd_sim, "play randomly without a window, checking invariants")
    s.add_argument("--ticks", type=int, default=1000)
    s.add_argument("--runs", type=int, default=10)
    s.add_argument("--seed", type=int, default=0)
    s.add_argument("-v", "--verbose", action="store_true", help="print the final state")
    s = command("check", cmd_check, "check every possible play with manyan")
    s.add_argument("--replay", action="store_true", help="if there is a counterexample, play it")
    s.add_argument("--tps", type=int, default=8, help="replay speed")
    s.add_argument("manyan", nargs="*", metavar="-- option", help="more options for manyan")
    s = command("replay", cmd_replay, "watch a trace from check or run --record")
    s.add_argument("trace")
    s.add_argument("--tps", type=int, default=8)

    a = p.parse_args(argv)
    try:
        sys.exit(a.f(a) or 0)
    except (StudioError, OSError) as err:
        sys.exit(f"tstudio: {err}")
    except KeyboardInterrupt:
        sys.exit(130)


if __name__ == "__main__":
    main()
