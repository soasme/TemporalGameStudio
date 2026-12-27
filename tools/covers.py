"""A picture of each recipe, into docs/img/recipes/: make covers [ONLY=11]

Somebody holds right for a moment and then presses the first other key, unless SCENES says better.
"""
import sys

import engine
import host
import recipes

from studio.game import KEYS, Game
from studio.window import Window

SCENES = engine.parse(host.read("recipes/covers.json").decode())   # name: [[ticks, "keys held", "keys pressed at first", the mouse or null, how many times], ...]
HERE = "build/covers"


def usual(source):
    used = [k for k in KEYS if f'"{k}"' in source]
    other = next((k for k in ("space", "z", "x", "1", "mouse_left") if k in used), "")
    way = "right" if "right" in used or "DOMAIN Toward" in source else ""
    return [[24, way, way], [12, f"{way} {other}", other]]


def main():
    host.mkdir(HERE)
    host.mkdir("docs/img/recipes")
    only = sys.argv[1] if len(sys.argv) > 1 else ""
    for chapter in recipes.chapters():
        for r in chapter.recipes:
            if not (chapter.file.startswith(only) or r.slug == only):
                continue
            host.write(f"{HERE}/{r.module}.tla", r.source)
            game = Game(f"{HERE}/{r.module}.tla", None, 4)
            window, now = Window(game), 0
            window.clock = lambda: now
            window.muted = True
            step = 1 / game.window["tps"]
            for scene in SCENES.get(r.slug) or usual(r.body):
                ticks, held, pressed, mouse, times = scene + [None, 1][len(scene) - 3:]
                for i in range(ticks * (times or 1)):
                    game.tick(held=held.split(), tapped=pressed.split() if i % ticks == 0 else [], mouse=tuple(mouse or (400, 200)))
                    window.refresh()
                    window.paint()
                    now += step
            window.shot(f"docs/img/recipes/{r.slug}.png")
            window.close()


main()
