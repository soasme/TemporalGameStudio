"""Film the examples for the README:  xvfb-run -a python scripts/film.py [Game ...]

Small bots play the games, through the same input that you do.
"""
import json
import os
import sys
import tempfile

from PIL import Image

from temporal_game_studio.game import Game
from temporal_game_studio.window import Window

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def pong(s, i):
    d = s["ball"]["y"] + 6 - (s["left"] + 36)
    return {"held": ["down"] if d > 14 else ["up"] if d < -14 else [], "tapped": ["space"]}


def breakout(s, i):
    d = s["ball"]["x"] + 6 - (s["pad"] + 48) + (25 if i // 90 % 2 else -25)
    return {"held": ["right"] if d > 8 else ["left"] if d < -8 else [], "tapped": ["space"]}


def snake(s, i):
    body = [tuple(c) for c in s["snake"]]
    (x, y), (fx, fy) = body[0], s["food"]
    best = []
    for k, (dx, dy) in {"left": (-1, 0), "right": (1, 0), "up": (0, -1), "down": (0, 1)}.items():
        c = x + dx, y + dy
        if c not in body and 1 <= c[0] <= 24 and 1 <= c[1] <= 16:
            best.append((abs(c[0] - fx) + abs(c[1] - fy), k))
    return {"held": [min(best)[1]] if best else []}


def tetris(s, i):
    """Aim for the column whose stack is lowest, one move every other tick."""
    if i % 2 or s["phase"] != "play":
        return {}
    board = [dict(row["#map"]) if type(row) is dict else dict(enumerate(row, 1))
             for row in (s["board"] if type(s["board"]) is list else [r for _, r in s["board"]["#map"]])]
    height = [next((20 - r for r in range(20) if board[r][c]), 0) for c in range(1, 11)]
    want = min(range(1, 11), key=lambda c: (sum(height[max(0, c - 2):c + 1]) / len(height[max(0, c - 2):c + 1]), c))
    want, x = min(max(want, 2), 9), s["piece"]["at"][0]
    return {"tapped": ["left"] if x > want else ["right"] if x < want else ["space"]}


def life(s, i):
    path = [(20 + d, 8) for d in range(10)] + [(24, y) for y in range(6, 18)] + [(8 + d, 18) for d in range(9)]
    if i < len(path):
        return {"held": ["mouse_left"], "mouse": (path[i][0] * 16, path[i][1] * 16)}
    return {"tapped": ["space"] if i == len(path) else []}


# bot, seed, ticks, keep every nth frame, milliseconds per kept frame
FILMS = {"Pong": (pong, 4, 420, 3, 50), "Snake": (snake, 5, 130, 1, 90), "Breakout": (breakout, 2, 600, 4, 60),
         "Tetris": (tetris, 7, 320, 3, 90), "Life": (life, 0, 110, 1, 80)}


def film(name):
    bot, seed, ticks, every, ms = FILMS[name]
    game = Game(os.path.join(ROOT, "examples", name + ".tla"), seed=seed)
    window, shots = Window(game), []
    with tempfile.TemporaryDirectory() as tmp:
        path = os.path.join(tmp, "shot.png")
        for i in range(ticks):
            game.tick(**bot(game.state, i))
            if i % every == 0:
                window.refresh()
                window.shot(path)
                with Image.open(path) as im:
                    shots.append(im.convert("RGB"))
    window.close()
    save(name, shots, ms)


def solution():
    """Sokoban, as solved by  tstudio check --cfg Sokoban.solve.cfg Sokoban.tla"""
    with open(os.path.join(ROOT, "examples", "Sokoban.solve.trace")) as f:
        t = json.load(f)
    game = Game(os.path.join(ROOT, "examples", "Sokoban.tla"))
    window, shots = Window(game), []
    with tempfile.TemporaryDirectory() as tmp:
        path = os.path.join(tmp, "shot.png")
        for window.frame in game.frames(t["states"]):
            window.shot(path)
            with Image.open(path) as im:
                shots.append(im.convert("RGB"))
    window.close()
    save("Sokoban", shots + shots[-1:] * 6, 250)


def save(name, shots, ms):
    w, h = shots[0].size
    k = min(400 / w, 300 / h)
    small = [s.resize((round(w * k), round(h * k)), Image.LANCZOS).quantize(64, dither=0) for s in shots]
    small[0].save(os.path.join(ROOT, "docs", "img", name + ".gif"), save_all=True,
                  append_images=small[1:], duration=ms, loop=0)


if __name__ == "__main__":
    for name in sys.argv[1:] or [*FILMS, "Sokoban"]:
        solution() if name == "Sokoban" else film(name)
