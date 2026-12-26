import json
import os
import subprocess
import sys

import pytest

from temporal_game_studio import config
from temporal_game_studio.game import Game, RandomPlayer
from temporal_game_studio.rules import RULES, SPECIAL, Raylib, tone_wav
from temporal_game_studio.values import StudioError, flatten, fmt

EXAMPLES = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "examples")
GAMES = sorted(f[:-4] for f in os.listdir(EXAMPLES) if f.endswith(".tla"))


def example(name):
    return os.path.join(EXAMPLES, name + ".tla")


def tstudio(*args):
    return subprocess.run([sys.executable, "-m", "temporal_game_studio", *map(str, args)],
                          capture_output=True, text=True)


@pytest.fixture
def write(tmp_path):
    def write(body, cfg="", name="G"):
        (tmp_path / f"{name}.cfg").write_text(cfg)
        path = tmp_path / f"{name}.tla"
        path.write_text(f"---- MODULE {name} ----\nEXTENDS Studio\n{body}\n====\n")
        return str(path)
    return write


COUNTER = """VARIABLE n
Init == n = 0
Next == \\E k \\in Held({"up", "down"}), t \\in Tapped({"space"}) :
    n' = IF "space" \\in t THEN 0 ELSE IF "up" \\in k THEN n + 1 ELSE n
Draw == <<Clear("black"), Text(n, 0, 0, 10, "white")>>
Sound == IF n' > n THEN Beep(440, 10) ELSE <<>>
Small == n < 3
"""


# --- the examples

@pytest.mark.parametrize("name", GAMES)
def test_example_survives_random_play(name):
    r = tstudio("sim", "--ticks", 700, "--runs", 2, example(name))
    assert r.returncode == 0, r.stdout + r.stderr


# TLC 2.19 finds the same numbers of distinct states.
@pytest.mark.parametrize("name, states", [("Pong", 4165), ("Snake", 33667), ("Life", 1024), ("Tetris", 4122),
                                          ("Breakout", 97583)])
def test_example_checks(name, states):
    r = tstudio("check", example(name))
    assert r.returncode == 0, r.stdout
    assert f"{states} distinct states found, 0 states left" in r.stdout


def test_the_checker_solves_sokoban(tmp_path):
    for f in ("Sokoban.tla", "Sokoban.solve.cfg"):
        (tmp_path / f).write_text(open(os.path.join(EXAMPLES, f)).read())
    spec, cfg = tmp_path / "Sokoban.tla", tmp_path / "Sokoban.solve.cfg"
    r = tstudio("check", "--cfg", cfg, spec)
    assert r.returncode == 12
    trace = json.loads((tmp_path / "Sokoban.solve.trace").read_text())
    states = trace["states"]
    assert trace["cfg"] == "Sokoban.solve.cfg"  # relative to the spec, wherever we ran
    game = Game(str(spec), str(cfg))
    assert len(list(game.frames(states))) == len(states) == 24
    # The solution is a legal play: walk it, choosing keys by looking one step ahead.
    game.jump(states[0])
    for want in states[1:]:
        steps = [s for k in ("left", "right", "up", "down") for s in game.model.next(game.step, ["left", "right", "up", "down", "r"], tapped=[k])]
        game.step = next(s for s in steps if fmt(s["state"]["man"]) == fmt(want["man"]))
        game.jump(game.state)
    assert game.model.eval(game.step, "Solved") is True


# --- playing

def test_input_and_sound(write):
    g = Game(write(COUNTER))
    assert g.state == {"n": 0}
    assert g.tick(held=["up"]) and g.state == {"n": 1}
    assert g.sound() == [["PlayTone", 440, 10]]
    assert g.tick() and g.state == {"n": 1} and g.sound() == []
    assert g.tick(held=["up", "space"], tapped=["space"]) and g.state == {"n": 0}


def test_mouse_is_clamped(write):
    g = Game(write("VARIABLE p\nInit == p = <<0, 0>>\nNext == p' \\in Mouse(10, 5)\nDraw == <<>>"))
    g.tick(mouse=(3, 99))
    assert g.state == {"p": [3, 4]}


def test_invariants_are_watched(write):
    g = Game(write(COUNTER, "INVARIANT Small"))
    for _ in range(3):
        assert not g.violated
        g.tick(held=["up"])
    assert g.violated == ["Small"]


def test_the_game_stutters_when_nothing_can_happen(write):
    g = Game(write("VARIABLE n\nInit == n = 0\nNext == n < 1 /\\ n' = n + 1\nDraw == <<>>"))
    assert g.tick() and not g.tick() and g.state == {"n": 1}


def test_dice_are_repeatable(write):
    spec = write("VARIABLE n\nInit == n \\in 1..100\nNext == n' \\in 1..100\nDraw == <<>>")

    def play(seed):
        g, out = Game(spec, seed=seed), []
        for _ in range(20):
            g.tick()
            out.append(g.state["n"])
        return out
    assert play(1) == play(1) != play(2)


@pytest.mark.parametrize("name", GAMES)
def test_forgetting_changes_nothing(name):
    """A game that is reloaded from its state all the time goes the same way as one that is not."""
    def play(forget):
        g, p, out = Game(example(name), seed=3), RandomPlayer(3), []
        g.FORGET, g.SLOW = forget, 1e9
        for _ in range(60):
            g.tick(**p())
            out.append(fmt(g.state))
        return out
    assert play(5) == play(10 ** 9)


def test_every_kind_of_value_survives_a_jump(write):
    g = Game(write("""CONSTANT Red
VARIABLE v
Init == v = [r |-> [a |-> 1, b |-> "x\\"y"], s |-> {{}, {1, 2}}, t |-> <<<<>>, <<TRUE, -3>>>>,
             f |-> 0 :> "zero" @@ 5 :> "five", p |-> (1..2) \\X (3..4), c |-> Red]
Next == v' = v
Draw == <<>>""", "CONSTANT Red = Red"))
    before = g.state
    g.jump(before)
    g.tick()
    assert fmt(g.state) == fmt(before)
    assert g.model.eval(g.step, "v.c = Red /\\ v.p = (1..2) \\X (3..4) /\\ v.f[5] = \"five\"") is True


def test_reload_keeps_the_state(write):
    g = Game(write(COUNTER))
    g.tick(held=["up"])
    write(COUNTER.replace("VARIABLE n", "VARIABLES n, m").replace("Init == n = 0", "Init == n = 0 /\\ m = 7")
          .replace("Next ==", "Next == m' = m /\\"))
    g.reload(g.state)
    assert g.state == {"n": 1, "m": 7}


def test_play_cfg_wins_and_shares_invariants(write, tmp_path):
    spec = write("", 'CONSTANTS N = 2 \\* small\n S = {"a", b, -1}\nINVARIANTS A B')
    (tmp_path / "G.play.cfg").write_text("CONSTANT N = 100")
    cfg = config.for_play(spec)
    assert cfg["constants"] == {"N": 100} and cfg["invariants"] == ["A", "B"]
    assert config.read(str(tmp_path / "G.cfg"))["constants"]["S"] == frozenset({"a", "b", -1})


# --- mistakes are explained

@pytest.mark.parametrize("old, new, message", [
    ("n + 1", "oops", "Unknown operator: `oops'"),
    ('"up", "down"', '"upp"', "a key that does not exist"),
    ("Draw ==", "Paint ==", "does not define Draw"),
])
def test_mistakes(write, old, new, message):
    with pytest.raises(StudioError, match=message):
        Game(write(COUNTER.replace(old, new))).tick()


@pytest.mark.parametrize("draw, message", [
    ('Rect(0, 0, 1, 1, "blurple")', "not a colour"),
    ('<<"DrawTeapot", 1>>', "no rule"),
    ('<<"DrawCircle", 1>>', "takes 4 arguments, given 1"),
    ("42", "not a frame"),
])
def test_drawing_mistakes(write, draw, message):
    r = tstudio("sim", write(f"VARIABLE n\nInit == n = 0\nNext == n' = n\nDraw == {draw}"))
    assert r.returncode == 1 and message in r.stderr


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
        Raylib(rl).run(cmd)
    assert rl.calls == [("clear_background", (0, 0, 0, 255)), ("draw_circle", 1, 2, 3, (9, 8, 7, 255)),
                        ("draw_text", "[a |-> TRUE]", 0, 0, 10, (255, 255, 255, 255)), ("end_mode_2d",)]


def test_rules_name_real_raylib_functions():
    import pyray
    assert all(hasattr(pyray, fn) for fn, _ in RULES.values())
    assert not RULES.keys() & SPECIAL.keys()


def test_tone():
    assert tone_wav(440, 100)[:4] == b"RIFF"


# --- the command line and the window

def test_new_game(tmp_path):
    folder = tmp_path / "space-cats"
    assert tstudio("new", folder).returncode == 0
    spec = folder / "Spacecats.tla"
    assert tstudio("sim", "--ticks", 50, "--runs", 1, spec).returncode == 0
    assert tstudio("check", spec).returncode == 0
    assert "already exists" in tstudio("new", folder).stderr


@pytest.mark.skipif(sys.platform.startswith("linux") and not os.environ.get("DISPLAY"), reason="needs a display")
def test_window(write, monkeypatch, tmp_path):
    from temporal_game_studio import window
    frames = iter(range(20))
    monkeypatch.setattr(window.rl, "window_should_close", lambda: next(frames, None) is None)
    monkeypatch.setattr(window.rl, "is_key_down", lambda k: k == window.CODES["up"])
    monkeypatch.setattr(window.rl, "get_frame_time", lambda: 1 / 60)
    states = []
    w = window.Window(Game(write(COUNTER)))
    monkeypatch.setattr(w, "close", lambda: (w.shot(tmp_path / "s.png"), window.rl.close_window()))
    w.play(record=states)
    assert [s["n"] for s in states[:4]] == [0, 1, 2, 3] and len(states) > 15
    assert (tmp_path / "s.png").stat().st_size > 0
