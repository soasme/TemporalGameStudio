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


GARDEN = [(6, 3, 1), (6, 5, 2), (4, 3, 2), (4, 5, 3), (3, 3, 1), (6, 3, 1), (6, 5, 2), (4, 3, 2)]   # column, row, and which kind


def salad(s, i):
    """Plant the garden, a tap at a time, and let the fifth wave come."""
    x, y, kind = GARDEN[min(i // 6, len(GARDEN) - 1)]
    if i // 6 >= len(GARDEN):
        return {"tapped": ["enter"] if s["phase"] == "plan" else []}
    if i % 6 == 0:
        return {"tapped": ["mouse_left"], "mouse": (kind * 120 - 60, 560)}
    return {"tapped": ["mouse_left"] if i % 6 == 3 else [], "mouse": (x * 60 - 30, y * 60 + 10)}


# bot, seed, ticks, keep every nth frame
FILMS = {"Pong": (pong, 4, 420, 3), "Snake": (snake, 5, 130, 1), "Breakout": (breakout, 2, 600, 4),
         "Tetris": (tetris, 7, 190, 2), "Life": (life, 0, 110, 1), "Salad": (salad, 0, 260, 2)}
# what `tgstudio solve` found: its .cfg, keep every nth frame, and frames to rest at the end
SOLVED = {"Sokoban": (None, 1, 6), "Cavern": ("Cavern.first.cfg", 1, 12),
          "Delve": ("Delve.first.cfg", 1, 4),
          "Tumble": ("Tumble.last.cfg", 1, 4), "Glide": ("Glide.last.cfg", 1, 4)}


def main(name):
    host.mkdir("build/frames")
    n = 0

    def shot():
        nonlocal n
        window.shot(f"build/frames/{n:04}.png")
        n += 1
    if name in SOLVED:   # as the model checker did
        cfg, every, rest = SOLVED[name]
        game = Game(f"examples/{name}.tla", cfg and f"examples/{cfg}")
        states = engine.parse(text(f"examples/{(cfg or name + '.cfg')[:-4]}.win.trace"))["states"]
        window = Window(game)
        now = 0
        window.clock = lambda: now
        frames = [*game.frames(states)]
        for i, frame in enumerate(frames + frames[-1:] * rest):
            if name == "Glide":   # turn by turn: on the way, and there
                now, window.frame = i, frame
                window.paint()
                for now in (i + 0.1, i + 0.5):
                    shot()
                continue
            now = i / game.window["tps"]
            window.frame = frame
            window.paint()
            now += 0.9 / game.window["tps"]
            if i % every == 0:
                shot()
    else:
        bot, seed, ticks, every = FILMS[name]
        game = Game(f"examples/{name}.tla", seed=seed)
        if name == "Salad":   # later in the season, with coins to spend
            game.jump({**game.state, "wave": 5, "coins": 50})
        window = Window(game)
        now = 0
        window.clock = lambda: now
        for i in range(ticks):
            now = i / game.window["tps"]
            held = bot(game.state, i)
            game.tick(**held)
            window.began()
            window.refresh()
            window.paint()
            now += 0.9 / game.window["tps"]
            if i % every == 0:
                shot()
    window.close()


main(sys.argv[1])
