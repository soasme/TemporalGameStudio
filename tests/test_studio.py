"""The studio's tests, on the engine it runs on: make test

Set DISPLAY (or use xvfb-run) to test the window too.
"""
import sys

import engine
import host

from studio import cli, config
from studio.files import extends, of_game
from studio.game import Dice, Game, RandomPlayer
from studio.rules import RULES, SPECIAL, Nothing, Screen
from studio.values import StudioError, flatten, fmt, json

GAMES = sorted([f[:-4] for f in host.listdir("examples") if f.endswith(".tla")])
TMP = host.tempdir()
count = 0

COUNTER = """VARIABLE n
Init == n = 0
Next == \\E k \\in Held({"up", "down"}), t \\in Tapped({"space"}) :
    n' = IF "space" \\in t THEN 0 ELSE IF "up" \\in k THEN n + 1 ELSE n
Draw == <<Clear("black"), Text(n, 0, 0, 10, "white")>>
Sound == IF n' > n THEN Beep(440, 10) ELSE <<>>
Small == n < 3
"""


def write(body, cfg=""):
    """A game in a folder of its own."""
    global count
    count += 1
    here = f"{TMP}/{count}"
    host.mkdir(here)
    host.write(f"{here}/G.tla", f"---- MODULE G ----\nEXTENDS Studio\n{body}\n====\n")
    host.write(f"{here}/G.cfg", cfg)
    return f"{here}/G.tla"


def fails(message, f, *args):
    try:
        f(*args)
    except StudioError as err:
        assert message in str(err), str(err)
    else:
        raise AssertionError(f"nothing said {message!r}")


# --- the examples

def test_examples_survive_random_play():
    for name in GAMES:
        assert cli.main(["sim", "--ticks", "700", "--runs", "2", f"examples/{name}.tla"]) == 0


def test_the_checker_solves_sokoban():
    here = f"{TMP}/sokoban"
    host.mkdir(here)
    for f in ("Sokoban.tla", "Sokoban.solve.cfg"):
        host.write(f"{here}/{f}", host.read(f"examples/{f}"))
    spec, cfg = f"{here}/Sokoban.tla", f"{here}/Sokoban.solve.cfg"
    assert cli.main(["check", "--cfg", cfg, spec]) == 12
    trace = engine.parse(host.read(f"{here}/Sokoban.solve.trace").decode())
    assert trace["cfg"] == "Sokoban.solve.cfg" and len(trace["states"]) == 24
    game = Game(spec, cfg)
    assert len(list(game.frames(trace["states"]))) == 24
    # The solution is a legal play: walk it, choosing keys by looking one step ahead.
    game.jump(trace["states"][0])
    for want in trace["states"][1:]:
        keys = ["left", "right", "up", "down"]
        steps = [s for k in keys for s in game.model.next(game.step, keys + ["r"], tapped=[k])]
        game.step = next(s for s in steps if fmt(s["state"]["man"]) == fmt(want["man"]))
        game.jump(game.state)
    assert game.model.eval(game.step, "Solved") is True


def test_examples_check():
    # TLC 2.19 finds the same numbers of distinct states (4165, 33667, ...); `check` prints them.
    for name in ("Pong", "Snake", "Life", "Tetris"):
        assert cli.main(["check", f"examples/{name}.tla"]) == 0


# --- playing

def test_input_and_sound():
    g = Game(write(COUNTER))
    assert g.state == {"n": 0}
    assert g.tick(held=["up"]) and g.state == {"n": 1}
    assert g.sound() == [["PlayTone", 440, 10]]
    assert g.tick() and g.state == {"n": 1} and g.sound() == []
    assert g.tick(held=["up", "space"], tapped=["space"]) and g.state == {"n": 0}


def test_mouse_is_clamped():
    g = Game(write("VARIABLE p\nInit == p = <<0, 0>>\nNext == p' \\in Mouse(10, 5)\nDraw == <<>>"))
    g.tick(mouse=(3, 99))
    assert g.state == {"p": [3, 4]}


def test_invariants_are_watched():
    g = Game(write(COUNTER, "INVARIANT Small"))
    for _ in range(3):
        assert not g.violated
        g.tick(held=["up"])
    assert g.violated == ["Small"]


def test_the_game_stutters_when_nothing_can_happen():
    g = Game(write("VARIABLE n\nInit == n = 0\nNext == n < 1 /\\ n' = n + 1\nDraw == <<>>"))
    assert g.tick() and not g.tick() and g.state == {"n": 1}


def test_dice():
    spec = write("VARIABLE n\nInit == n \\in 1..100\nNext == n' \\in 1..100\nDraw == <<>>")

    def play(seed):
        g, out = Game(spec, seed=seed), []
        for _ in range(20):
            g.tick()
            out.append(g.state["n"])
        return out
    assert play(1) == play(1) != play(2)
    d, seen = Dice(0), [0] * 6
    for _ in range(6000):
        seen[d.below(6)] += 1
    assert min(seen) > 850 and max(seen) < 1150, seen


def test_forgetting_changes_nothing():
    """A game that is reloaded from its state all the time goes the same way as one that is not."""
    def play(name, forget):
        g, p, out = Game(f"examples/{name}.tla", seed=3), RandomPlayer(3), []
        g.FORGET, g.SLOW = forget, 1e9
        for _ in range(60):
            g.tick(**p())
            out.append(fmt(g.state))
        return out
    for name in GAMES:
        assert play(name, 5) == play(name, 10 ** 9), name


VALUES = """CONSTANT Red
VARIABLE v
Init == v = [r |-> [a |-> 1, b |-> "x\\"y"], s |-> {{}, {1, 2}}, t |-> <<<<>>, <<TRUE, -3>>>>,
             f |-> 0 :> "zero" @@ 5 :> "five", p |-> (1..2) \\X (3..4), c |-> Red]
Next == v' = v
Draw == <<>>"""


def test_every_kind_of_value_survives():
    g = Game(write(VALUES, "CONSTANT Red = Red"))
    before = g.state
    g.jump(before)
    g.tick()
    assert fmt(g.state) == fmt(before)
    assert g.model.eval(g.step, "v.c = Red /\\ v.p = (1..2) \\X (3..4) /\\ v.f[5] = \"five\"") is True
    assert engine.parse(json(before)) == before
    assert engine.parse('"\\u00e9\\u2203\\ud83d\\ude00"') == "é∃😀"


def test_reload_keeps_the_state():
    spec = write(COUNTER)
    g = Game(spec)
    g.tick(held=["up"])
    source = host.read(spec).decode()
    for old, new in (("VARIABLE n", "VARIABLES n, m"), ("Init == n = 0", "Init == n = 0 /\\ m = 7"),
                     ("Next ==", "Next == m' = m /\\")):
        source = source.replace(old, new)
    host.write(spec, source)
    g.reload(g.state)
    assert g.state == {"n": 1, "m": 7}


# --- reading files

def test_play_cfg_wins_and_shares_invariants():
    spec = write("", 'CONSTANTS N = 2 \\* small\n S = {"a", b, -1}\n (* a\n comment *) T <- U\nINVARIANTS A B')
    host.write(spec[:-4] + ".play.cfg", "CONSTANT N = 100")
    cfg = config.for_play(spec)
    assert cfg["constants"] == {"N": 100} and cfg["invariants"] == ["A", "B"]
    small = config.read(spec[:-4] + ".cfg")
    assert small["constants"]["S"] == frozenset({"a", "b", -1}) and small["replace"] == {"T": "U"}


def test_what_a_game_is_made_of():
    assert extends("---- MODULE M ----\nEXTENDS A, B,\n   C\nVARIABLE x") == ["A", "B", "C"]
    spec = write(COUNTER + 'Pic == Sprite("cat.png", 0, 0, 100)')
    host.write(spec[:-5] + "cat.png", b"\n\0png")
    files = of_game(spec)
    assert sorted(files) == ["G.cfg", "G.tla", "cat.png"]
    assert cli.unpack(cli.archive(files, "G")) == ("G", files)
    assert cli.base64(b"\0\1\2\377") == "AAEC/w=="


# --- mistakes are explained

def test_mistakes():
    for old, new, message in (("n + 1", "oops", "Unknown operator: `oops'"),
                              ('"up", "down"', '"upp"', "a key that does not exist"),
                              ("Draw ==", "Paint ==", "does not define Draw")):
        fails(message, lambda: Game(write(COUNTER.replace(old, new))).tick())
    fails("no such file", Game, "nowhere.tla")
    fails("there is no command", cli.parse, ["paly"])
    fails("--seed needs a number", cli.parse, ["run", "--seed", "x", "G.tla"])
    assert cli.parse(["run", "--seed=3", "G.tla", "--watch"])[1]["seed"] == 3


def test_drawing_mistakes():
    for cmd, message in ((["DrawRectangle", 0, 0, 1, 1, "blurple"], "not a colour"), (["DrawTeapot", 1], "no rule"),
                         (["DrawCircle", 1], "takes 4 arguments, given 1"), (["DrawTexture", "x.png", 0, 0, 1], "no such file")):
        fails(message, Screen(Nothing()).run, cmd)
    fails("not a frame", flatten, 42)


# --- rules

class Recorder:
    def __init__(self):
        self.calls = []

    def __getattr__(self, name):
        return lambda *args: self.calls.append((name, *args)) or 0


def test_rules():
    rl = Recorder()
    frame = [["ClearBackground", "black"], {"#set": [["DrawCircle", 1, 2, 3, [9, 8, 7]]]},
             {"#map": [[2, ["EndMode2D"]], [1, ["DrawText", {"a": True}, 0, 0, 10, "white"]]]}, []]
    for cmd in flatten(frame):
        Screen(rl).run(cmd)
    assert rl.calls == [("ClearBackground", (0, 0, 0, 255)), ("DrawCircle", 1, 2, 3, (9, 8, 7, 255)),
                        ("DrawText", "[a |-> TRUE]", 0, 0, 10, (255, 255, 255, 255)), ("EndMode2D",)]
    import raylib
    assert all(hasattr(raylib, name) for name in RULES) and not set(RULES) & set(SPECIAL)


# --- the command line and the window

def test_new_and_build():
    spec = f"{TMP}/space-cats/Spacecats.tla"
    assert cli.main(["new", f"{TMP}/space-cats"]) == 0
    assert cli.main(["sim", "--ticks", "50", "--runs", "1", spec]) == 0
    assert cli.main(["check", spec]) == 0
    assert cli.main(["new", f"{TMP}/space-cats"]) == 1
    assert cli.main(["build", "--html", "-o", f"{TMP}/cats.html", spec]) == 0
    page = host.read(f"{TMP}/cats.html").decode()
    assert "MODULE Spacecats" in page and "{{" not in page.partition("<script type=\"text/plain\"")[0]
    assert cli.main(["build", "-o", f"{TMP}/cats", spec]) == 0
    assert b"MODULE Spacecats" in host.read(f"{TMP}/cats")


def test_window():
    """Every command, on a real window."""
    import raylib
    from studio.window import Window
    g = Game(write(COUNTER))
    w = Window(g)
    red = [255, 0, 0]
    w.frame = [["ClearBackground", "raywhite"], ["DrawPixel", 1, 1, red], ["DrawLine", 0, 0, 9, 9, red],
               ["DrawLineEx", [0, 0], [9, 9], 2, red], ["DrawRectangle", 1, 1, 5, 5, red], ["DrawRectangleLines", 1, 1, 5, 5, red],
               ["DrawRectangleGradientV", 1, 1, 5, 5, red, "blue"], ["DrawRectangleGradientH", 1, 1, 5, 5, red, "blue"],
               ["DrawCircle", 9, 9, 5, red], ["DrawCircleLines", 9, 9, 5, red], ["DrawEllipse", 9, 9, 5, 3, red],
               ["DrawPoly", [9, 9], 5, 5, 0, red], ["DrawText", "hi", 9, 9, 20, red], ["DrawFPS", 0, 0],
               ["DrawRectangleRounded", 1, 1, 5, 5, 50, red], ["DrawRing", 9, 9, 3, 5, red],
               ["DrawTriangle", [0, 0], [9, 0], [0, 9], red], ["DrawTextCentered", "hi", 50, 50, 20, red],
               ["BeginMode2D", 0, 0, 200], ["EndMode2D"]]
    w.debug = True
    w.shot(f"{TMP}/shot.png")
    assert w.problem is None, w.problem
    w.frame = [["DrawTexture", "shot.png", 0, 0, 50]]
    w.ray.assets = TMP
    w.paint()
    assert w.problem is None, w.problem
    w.ray.run(["PlayTone", 440, 10])
    raylib.CloseWindow()


def test_gamepad():
    from studio import window

    class Pad:
        def IsGamepadAvailable(self, i):
            return i == 1

        def IsGamepadButtonDown(self, i, b):
            return b == 7

        def GetGamepadAxisMovement(self, i, axis):
            return -0.9 if axis == 0 else 0.2
    real, window.rl = window.rl, Pad()
    try:
        assert window.gamepad() == {"space", "left"}
    finally:
        window.rl = real


def test_the_playground_starts_with_a_good_game():
    here = f"{TMP}/start"
    host.mkdir(here)
    host.write(f"{here}/Mygame.tla", host.read("web/Start.tla"))
    host.write(f"{here}/Mygame.cfg", "INIT Init\nNEXT Next\nINVARIANT Sensible")
    assert cli.main(["sim", f"{here}/Mygame.tla"]) == 0 and cli.main(["check", f"{here}/Mygame.tla"]) == 0


# --- run them

def remove(path):
    try:
        names = host.listdir(path)
    except OSError:
        return host.remove(path)
    for name in names:
        remove(f"{path}/{name}")
    host.remove(path)


def main():
    failed = 0
    wanted = sys.argv[1:] or [n for n in globals() if n.startswith("test_") and (n != "test_window" or host.display())]
    for name in wanted:
        try:
            globals()[name]()
            print(f"ok    {name}")
        except Exception as err:
            failed += 1
            line = err.__traceback__
            while line.tb_next:
                line = line.tb_next
            print(f"FAIL  {name}: line {line.tb_lineno}: {type(err).__name__}: {err}")
    remove(TMP)
    print(f"{len(wanted) - failed} passed, {failed} failed")
    sys.exit(1 if failed else 0)


main()
