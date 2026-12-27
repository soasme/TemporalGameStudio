"""The window, where there is a display."""
import host
import raylib

from helpers import COUNTER, TMP, write
from studio import window
from studio.game import Game
from studio.rules import RULES
from studio.window import Window

NEEDS_DISPLAY = True


def test_window():
    """Every command, on a real window."""
    import raylib
    from studio import window
    from studio.window import Window
    g = Game(write(COUNTER))
    w = Window(g)
    red = [255, 0, 0]
    p, q, r = [40, 40], [90, 60], {"x": 20, "y": 20, "width": 60, "height": 30}
    camera = {"offset": [0, 0], "target": [5, 5], "rotation": 10, "zoom": 150}
    of = {"i": 9, "f": 12, "%": 50, "c": red, "p": p, "r": r, "s": "hi", "m": camera, "v": [10, 20, 30], "q": [40, 50],
          "g": ["ab.", "bba"], "k": {"a": red, "b": [0, 0, 255]}, "M": {"position": [300, 300, 300], "target": [0, 0, 0], "up": [0, 1, 0], "fovy": 45, "projection": 0}}
    w.frame = [[n] + [of[k] for k in kinds] for n, kinds in RULES.items()
               if "t" not in kinds and "o" not in kinds and n != "ClearBackground"]
    w.frame = [["ClearBackground", "raywhite"]] + w.frame + [["DrawTriangle", [0, 0], [9, 0], [0, 9], red], ["DrawLineEx", p, q, 3, red]]
    w.debug = True
    w.shot(f"{TMP}/shot.png")
    assert w.problem is None, w.problem
    w.frame = [[n] + ["shot.png" if k == "t" else "tree.obj" if k == "o" else of[k] for k in kinds] for n, kinds in RULES.items() if "t" in kinds or "o" in kinds]
    host.write(f"{TMP}/tree.obj", host.read("docs/api/tree.obj"))
    w.ray.assets = TMP
    w.paint()
    assert w.problem is None, w.problem
    w.ray.run(["PlayTone", 440, 10])
    sizes = {(640, 480): (0, 0, 640, 480), (1280, 480): (320, 0, 640, 480), (320, 480): (0, 120, 320, 240)}
    real = window.rl
    try:
        for (width, height), want in sizes.items():
            window.rl = type("Size", (), {"GetScreenWidth": lambda s: width, "GetScreenHeight": lambda s: height,
                                          "GetMouseX": lambda s: width // 2, "GetMouseY": lambda s: height // 2})()
            assert w.fit() == want and w.pointer() == (320, 240)
    finally:
        window.rl = real
    w.close()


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
