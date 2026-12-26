"""Film an example for the README, frame by frame, into build/frames: make film

Small bots play the games, through the same input that you do.
"""
import sys

import engine
import host

from studio.files import text
from studio.game import Game
from studio.values import items
from studio.window import Window


def pong(s, i):
    d = s["ball"]["y"] + 6 - (s["left"] + 36)
    return {"held": ["down"] if d > 14 else ["up"] if d < -14 else [], "tapped": ["space"]}


def breakout(s, i):
    d = s["ball"]["x"] + 6 - (s["pad"] + 48) + (25 if i // 90 % 2 else -25)
    return {"held": ["right"] if d > 8 else ["left"] if d < -8 else [], "tapped": ["space"]}


def snake(s, i):
    (x, y), (fx, fy) = s["snake"][0], s["food"]
    best = []
    for k, (dx, dy) in {"left": (-1, 0), "right": (1, 0), "up": (0, -1), "down": (0, 1)}.items():
        c = [x + dx, y + dy]
        if c not in s["snake"] and 1 <= c[0] <= 24 and 1 <= c[1] <= 16:
            best.append((abs(c[0] - fx) + abs(c[1] - fy), k))
    return {"held": [min(best)[1]] if best else []}


def tetris(s, i):
    """Aim for the column whose stack is lowest, one move every other tick."""
    if i % 2 or s["phase"] != "play":
        return {}
    board = [items(row) for row in items(s["board"])]
    height = [next((20 - r for r in range(20) if board[r][c]), 0) for c in range(10)]
    near = [height[max(0, c - 1):c + 2] for c in range(10)]
    want = min(range(1, 9), key=lambda c: (sum(near[c]) / len(near[c]), c)) + 1
    x = s["piece"]["at"][0]
    return {"tapped": ["left"] if x > want else ["right"] if x < want else ["space"]}


def life(s, i):
    path = [(20 + d, 8) for d in range(10)] + [(24, y) for y in range(6, 18)] + [(8 + d, 18) for d in range(9)]
    if i < len(path):
        return {"held": ["mouse_left"], "mouse": (path[i][0] * 16, path[i][1] * 16)}
    return {"tapped": ["space"] if i == len(path) else []}


# bot, seed, ticks, keep every nth frame
FILMS = {"Pong": (pong, 4, 420, 3), "Snake": (snake, 5, 130, 1), "Breakout": (breakout, 2, 600, 4),
         "Tetris": (tetris, 7, 190, 2), "Life": (life, 0, 110, 1)}


def main(name):
    host.mkdir("build/frames")
    n = 0

    def shot():
        nonlocal n
        window.shot(f"build/frames/{n:04}.png")
        n += 1
    if name == "Sokoban":   # as the model checker solved it
        game = Game("examples/Sokoban.tla")
        window = Window(game)
        for window.frame in game.frames(engine.parse(text("examples/Sokoban.solve.trace"))["states"]):
            shot()
        for _ in range(6):
            shot()
    else:
        bot, seed, ticks, every = FILMS[name]
        game = Game(f"examples/{name}.tla", seed=seed)
        window = Window(game)
        for i in range(ticks):
            game.tick(**bot(game.state, i))
            if i % every == 0:
                window.refresh()
                shot()
    window.close()


main(sys.argv[1])
