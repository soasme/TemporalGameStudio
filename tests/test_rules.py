"""Frames become calls of raylib, and the API is raylib's."""
import host

from helpers import Recorder
from studio.rules import MUSIC, RULES, SOUNDS, SPECIAL, Screen
from studio.values import flatten


def test_rules():
    rl = Recorder()
    frame = [["ClearBackground", "black"], {"#set": [["DrawCircle", 1, 2, 3, [9, 8, 7]]]},
             {"#map": [[2, ["EndMode2D"]], [1, ["DrawText", {"a": True}, 0, 0, 10, "white"]]]}, []]
    for cmd in flatten(frame):
        Screen(rl).run(cmd)
    assert rl.calls == [("ClearBackground", (0, 0, 0, 255)), ("DrawCircle", 1, 2, 3, (9, 8, 7, 255)),
                        ("DrawText", "[a |-> TRUE]", 0, 0, 10, (255, 255, 255, 255)), ("EndMode2D",)]
    import raylib
    assert all(hasattr(raylib, name) for name in RULES if name not in SPECIAL) and all(s in RULES or s in SOUNDS for s in SPECIAL)


def signatures(source, start):
    """name -> parameter names, of the functions declared on lines that begin with `start`."""
    out = {}
    for line in source.split("\n"):
        if line.startswith(start) and "(" in line:
            head, _, rest = line.partition("(")
            ps = [p.split()[-1].lstrip("*") for p in rest.partition(")")[0].split(",")]
            out[head.split()[-1].lstrip("*")] = [] if ps == ["void"] else ps
    return out


def test_the_api_is_raylibs():
    """Every operator with the name of a raylib function takes its parameters, by the same names in the same order."""
    raylib = signatures(host.read("build/raylib/include/raylib.h").decode(), "RLAPI")
    raylib.update(signatures(host.read("build/raylib/include/raymath.h").decode(), "RMAPI"))
    source, ours = host.read("src/Studio.tla").decode(), {}
    for line in source.split("\n"):
        head, eq, _ = line.partition("==")
        if eq and head[:1].isalpha():
            name, _, ps = head.strip().rstrip(")").partition("(")
            ours[name] = [p.strip() for p in ps.split(",")] if ps else []
    shared = [n for n in ours if n in raylib]
    assert len(shared) > 45
    for n in shared:
        assert ours[n] == raylib[n], f"{n}: {ours[n]} here, {raylib[n]} in raylib"
    own = {"DrawTextCentered", "BeginTurn3D", "EndTurn3D", "PlayTone", "PlayToneEx", "PlayTune"}
    for n, kinds in {**RULES, **SOUNDS, **MUSIC}.items():
        assert n in own or len(kinds) == len(raylib[n]), n
        assert f'"{n}"' in source, n
