"""The window's loop, played by a script instead of a person: no display is needed."""
import engine
import host

from helpers import COUNTER, write
from studio import cli, window
from studio.files import text
from studio.game import Game
from studio.values import fmt

SMALL = COUNTER.replace("n + 1 ELSE n", "(n + 1) % 100 ELSE n") + 'Window == [title |-> "T", width |-> 100, height |-> 50, tps |-> 60]\n'


class Script:
    """A raylib whose keys are pressed by a script: a list, with what is held in each frame, by name."""

    def __init__(self, frames, before=None):
        self.frames, self.i, self.drawn, self.before, self.now = frames, -1, [], before or {}, []
        self.size, self.mouse = (100, 50), (0, 0)
        self.codes = {**window.CODES, "F1": 290, "F2": 291, "F3": 292, "F4": 293, "F5": 294, "F6": 295, "F7": 296, "F8": 297, "-": 45, "=": 61, "F11": 300}

    def __getattr__(self, name):
        def call(*args):
            self.now.append((name, *args))
            return 0
        return call

    def WindowShouldClose(self):
        self.i += 1
        self.now = []
        self.drawn.append(self.now)
        if self.i in self.before:
            self.before[self.i]()
        return self.i >= len(self.frames)

    def down(self, i):
        return {self.codes.get(k) for k in self.frames[i].split()} if 0 <= i < len(self.frames) else set()

    def InitWindow(self, *a): self.now = []
    def GetFrameTime(self): return 1 / 60
    def IsKeyDown(self, code): return code in self.down(self.i)
    def IsKeyPressed(self, code): return code in self.down(self.i) and code not in self.down(self.i - 1)
    def IsKeyPressedRepeat(self, code): return False
    def IsMouseButtonDown(self, b): return False
    def IsMouseButtonPressed(self, b): return False
    def IsGamepadAvailable(self, i): return False
    def GetScreenWidth(self): return self.size[0]
    def GetScreenHeight(self): return self.size[1]
    def GetMouseX(self): return self.mouse[0]
    def GetMouseY(self): return self.mouse[1]
    def IsAudioDeviceReady(self): return True
    def MeasureText(self, s, size): return len(s) * size

    def texts(self, i=-1):
        """What was written in the frame i."""
        return [c[1] for c in self.drawn[i] if c[0] == "DrawText"]


def play(frames, spec=None, cfg="", before=None, **options):
    """Play a script. (the window, the raylib, the states)"""
    rl, real, states = Script(frames, before), window.rl, []
    window.rl = rl
    try:
        w = window.Window(Game(spec or write(SMALL, cfg), None, 1))
        w.play(record=states, **options)
    finally:
        window.rl = real
    return w, rl, [s["n"] for s in states]


def test_a_tick_a_frame():
    w, rl, ns = play(["up"] * 5 + [""] * 3)
    assert ns == [0, 1, 2, 3, 4, 5, 5, 5, 5]
    assert rl.texts(4) == ["5"] and rl.now is not None
    assert [c[0] for f in rl.drawn for c in f].count("PlaySound") == 5


def test_a_tap_between_ticks_is_not_lost():
    spec = write(SMALL.replace("tps |-> 60", "tps |-> 20"))
    _, _, ns = play(["up"] * 9 + ["", "space", "", "", "", ""], spec)
    assert ns[-1] == 0 and max(ns) >= 2


def test_pausing_and_stepping():
    _, rl, ns = play(["up", "up", "up F2", "up", "up", "up F3", "up", "up F3", "up", "up F2", "up"])
    assert ns == [0, 1, 2, 3, 4, 5, 6], ns
    assert any("F3 step" in t for t in rl.texts(4)), "the keys are shown while it is paused"


def test_rewinding():
    w, _, ns = play(["up"] * 6 + ["F4"] * 3 + ["F2"] + ["up"])
    assert ns == [0, 1, 2, 3, 3, 4], ns


def test_restarting():
    _, _, ns = play(["up"] * 4 + ["F5"] + ["up"])
    assert ns[-1] == 1


def test_an_invariant_stops_the_game():
    w, rl, ns = play(["up"] * 9, cfg="INVARIANT Small")
    assert ns[-1] == 3 and w.problem[0] == "Violated: Small"
    assert "Violated: Small" in rl.texts(-2)
    w, _, ns = play(["up"] * 9 + ["F4", "F4", "F2", ""], cfg="INVARIANT Small")
    assert w.problem is None, "rewinding goes back to where it held"


def test_the_state_is_shown():
    _, rl, _ = play(["F1", ""])
    assert "State" in rl.texts(0) and "/\\ n = 0" in rl.texts(1)


def test_hints():
    _, rl, _ = play(["", "F6", ""], write(SMALL + "Won == n = 3"))
    assert any("up  (3 steps to win)" in t for t in rl.texts(1)), rl.texts(1)
    _, rl, _ = play(["", "F6", ""])
    assert any("does not say what winning is" in t for t in rl.texts(1))


def test_a_spec_that_changes_while_it_is_played():
    spec = write(SMALL)
    source = text(spec)
    before = {4: lambda: host.write(spec, source.replace("n + 1", "n + 10")),
              6: lambda: host.write(spec, source.replace("n + 1", "n + oops")),
              9: lambda: host.write(spec, source)}
    w, rl, ns = play(["up"] * 11, spec, before=before, watch=True)
    assert ns == [0, 1, 2, 3, 4, 14, 24, 25, 26], ns
    assert "Error" in rl.texts(7) and w.problem is None


def test_a_mistake_in_draw_is_shown():
    w, rl, ns = play(["up"] * 5, write(SMALL.replace('"white"', 'IF n = 2 THEN "whit" ELSE WHITE')))
    assert w.problem[0] == "Error in Draw" and '"whit" is not a colour' in w.problem[1]


def test_effects_shake_the_picture():
    spec = write(SMALL + "Effects == IF n' = 2 THEN Shake(20, 100000) ELSE <<>>")
    _, rl, _ = play(["up"] * 9, spec)
    places = [[c[1:3] for c in f if c[0] == "EndCanvas"] for f in rl.drawn]
    assert places[0] == [(0, 0)] and len({fmt([*p]) for f in places[2:] for p in f}) > 2


def test_recording_and_replaying():
    spec = write(SMALL)
    path, real = spec[:-5] + "run.trace", window.rl
    try:
        window.rl = Script(["up"] * 4)
        assert cli.main(["run", "--record", path, spec]) == 0
        assert [s["n"] for s in engine.parse(text(path))["states"]] == [0, 1, 2, 3, 4]
        window.rl = rl = Script(["right", "", "right", "", "left", ""] + [""] * 5)
        assert cli.main(["replay", spec, path]) == 0
        assert [t for t in rl.texts(-2) if t.startswith("state")][0].startswith("state 2/5")
    finally:
        window.rl = real


def test_the_mouse_in_a_window_of_another_size():
    spec = write('VARIABLE n\nInit == n = 0\nNext == \\E p \\in MousePosition(100, 50) : n\' = p[1]\nDraw == <<>>\n'
                 'Window == [title |-> "", width |-> 100, height |-> 50, tps |-> 60]')

    def move():
        window.rl.size, window.rl.mouse = (400, 100), (200, 50)
    _, _, ns = play(["", "", ""], spec, before={1: move})
    assert ns[-1] == 50


def test_tuning():
    """F8 takes a number, and - and = change it in its file."""
    source = SMALL.replace("(n + 1)", "(n + By)").replace("Init ==", "By == 1 \\* a tick\nInit ==").replace("width |-> 100", "width |-> 100 * By")
    spec = write(source, "INVARIANT Fine")
    host.write(spec, text(spec).replace("By ==", "Fine == n < 1000\nBy ==", 1))
    w, rl, states = play(["up", "", "F8", "", "=", "", "=", "up", "F8", "", "-", "", "F8"], spec, tuning=True)
    assert "By == 3 " in text(spec) and "tps |-> 59" in text(spec), text(spec)
    assert states[-1] >= 4 and w.game.window["tps"] == 59 and w.knob is None
    assert ("ResizeCanvas", 300, 50) in [c for f in rl.drawn for c in f]
    assert "> By = 2   a tick" in rl.texts(5), rl.texts(5)


def test_a_number_that_does_not_work_is_put_back():
    source = SMALL.replace("% 100", "% (100 \\div By)").replace("Init == n = 0", "By == 1\nInit == n = 1 % By")
    spec = write(source)
    w, rl, _ = play(["", "F8", "", "-", "", ""], spec, tuning=True)
    assert "By == 1\n" in text(spec) and w.hint.startswith("By cannot be 0: ") and w.problem is None, (w.hint, w.problem)


def test_the_cfg_is_watched_too():
    spec = write(SMALL.replace("VARIABLE", "CONSTANT By\nVARIABLE").replace("(n + 1)", "(n + By)"), "CONSTANT By = 1")
    w, rl, states = play(["up", "", "", "", "up", "up"], spec, watch=True, before={2: lambda: host.write(spec.replace(".tla", ".cfg"), "CONSTANT By = 10\nINIT Init\nNEXT Next\n")})
    assert states[-1] >= 21, states
