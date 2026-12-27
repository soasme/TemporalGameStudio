"""Frames become calls of raylib, and the API is raylib's."""
import host

from helpers import Recorder
from studio.rules import MUSIC, RULES, SOUNDS, SPECIAL, Screen
from studio.values import StudioError, flatten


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
    own = {"DrawTextCentered", "DrawPixels", "BeginTurn3D", "EndTurn3D", "PlayTone", "PlayToneEx", "PlayTune"}
    for n, kinds in {**RULES, **SOUNDS, **MUSIC}.items():
        assert n in own or len(kinds) == len(raylib[n]), n
        assert f'"{n}"' in source, n


def test_pictures_written_as_rows():
    rl = Recorder()
    red, white = (230, 41, 55, 255), (255, 255, 255, 255)
    Screen(rl).run(["DrawPixels", ["rr.w", "r"], 10, 20, 2, {"r": "red", "w": "white"}])
    assert rl.calls == [("DrawRectangle", 10, 20, 4, 2, red), ("DrawRectangle", 16, 20, 2, 2, white), ("DrawRectangle", 10, 22, 2, 2, red)]
    rl.calls.clear()
    Screen(rl).run(["DrawPixels", ["rr.w"], 10, 20, -2, {"#map": [["r", "red"], ["1", "gold"]]}])
    assert rl.calls == [("DrawRectangle", 14, 20, 4, 2, red)], "mirrored, in the same place"
    rl.calls.clear()
    for scale in (2, -2):
        Screen(rl).run(["DrawPixels", ["rrw", "rrw", ".rr", "r"], 10, 20, scale, {"r": "red", "w": "white"}])
    assert rl.calls == [("DrawRectangle", 10, 20, 4, 4, red), ("DrawRectangle", 14, 20, 2, 4, white), ("DrawRectangle", 12, 24, 4, 2, red), ("DrawRectangle", 10, 26, 2, 2, red),
                        ("DrawRectangle", 12, 20, 4, 4, red), ("DrawRectangle", 10, 20, 2, 4, white), ("DrawRectangle", 10, 24, 4, 2, red), ("DrawRectangle", 10, 26, 2, 2, red)], \
        "the same dots below each other are one rectangle, if they begin and end together"
    for rows, colors, wrong in (("rr", {"r": "red"}, "rows of dots"), (["r"], {"red": "red"}, "a colour for each letter"), (["r"], {"r": "rde"}, "not a colour")):
        try:
            Screen(rl).run(["DrawPixels", rows, 0, 0, 1, colors])
        except StudioError as err:
            assert wrong in str(err), str(err)
        else:
            raise AssertionError(wrong)
