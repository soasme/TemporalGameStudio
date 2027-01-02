"""A picture of each starting game, into docs/img/templates/: make templates"""
import host

from studio.game import Game
from studio.window import Window

# what is changed in the first state, and the keys of the ticks that follow, or the place of a click
SCENES = {
    "causeway": ({}, [(200, 200), (120, 200), (120, 120), (280, 200), (360, 280), (40, 360)]),
    "board": ({}, ["space", "left", "up", "space", "right", ""]),
    "cards": ({}, ["up", "down"]),
    "defence": ({"clock": 0, "coins": 40}, ["space", "right", "space", "up", "up", "", ""] + [""] * 46),
    "maze": ({"at": [10, 4], "facing": 1}, [""]),
    "platformer": ({"man": {"x": 27, "y": 11, "width": 3, "height": 3}, "v": -2}, ["right up"]),
    "puzzle": ({}, []),
    "runner": ({"y": 3, "v": 1}, [""] * 0),
    "shooter": ({"rocks": {"#set": [[2, 3], [6, 5], [8, 2], [4, 7]]}, "shots": {"#set": [[5, 6], [5, 3]]}, "score": 7}, []),
    "space": ({"ball": [4, 5]}, ["right"]),
    "stealth": ({"level": 2, "me": [4, 4], "turn": 13}, ["right"]),
    "story": ({}, ["down"]),
}
host.mkdir("docs/img/templates")
for kind, (change, keys) in SCENES.items():
    spec = f"templates/{kind[0].upper()}{kind[1:]}.tla"
    game = Game(spec, None, 4)
    if kind == "runner":
        change = {**change, "road": [1 if i in (2, 8, 13) else 0 for i in range(1, 17)], "run": 128}
    game.jump({**game.state, **change})
    window, now = Window(game), 0
    window.clock = lambda: now
    for k in keys:
        if type(k) is tuple:   # a click, at a place
            game.tick(held=["mouse_left"], tapped=["mouse_left"], mouse=k)
        else:
            game.tick(held=k.split(), tapped=k.split())
        window.refresh()
        window.paint()
        now += 0.5
    window.refresh()
    window.paint()
    now += 5
    window.shot(f"docs/img/templates/{kind}.png")
    window.close()
