"""Every command draws the picture that the reference shows. Needs a display."""
import raylib

import reference
from helpers import TMP
from studio.game import Game
from studio.rules import RULES
from studio.values import flatten
from studio.window import Window

NEEDS_DISPLAY = True
# Drivers do not agree on every pixel at an edge.
ENOUGH, LEAST = 60, 40


def test_every_picture():
    game = Game("docs/api/Pictures.tla")
    w, wrong, drawn = Window(game), [], set()
    for name in reference.pictures():
        w.frame = [["ClearBackground", "raywhite"]] + flatten(game.model.eval(game.step, f"Pictures.{name}"))
        drawn |= {c[0] for c in w.frame}
        w.shot(f"{TMP}/{name}.png")
        assert w.problem is None, w.problem
        n = raylib.ImageDifference(f"{TMP}/{name}.png", f"docs/api/{name}.png", LEAST)
        if not 0 <= n <= ENOUGH:
            wrong.append(f"{name}: {n} pixels")
    # and they are not all alike
    assert raylib.ImageDifference("docs/api/DrawCircle.png", "docs/api/DrawPoly.png", LEAST) > ENOUGH
    raylib.CloseWindow()
    assert not wrong, ", ".join(wrong)
    assert set(RULES) - drawn == {"DrawFPS", "PlayTone", "PlaySound"}
