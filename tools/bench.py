"""How long a tick and a frame take, in milliseconds: make bench

The middle of 400, and the slowest of a hundred, on the desktop without a window.
"""
import host

from studio.game import Game, RandomPlayer
from studio.rules import Nothing, Screen


def times(spec, ticks=400):
    game, player, screen = Game(spec, None, 1), RandomPlayer(1), Screen(Nothing(), spec.rpartition("/")[0])
    tick, draw, paint = [], [], []
    for _ in range(ticks):
        p, a = player(), host.clock()
        game.tick(**p)
        b = host.clock()
        frame = game.draw()
        c = host.clock()
        for cmd in frame:
            if cmd[0] not in ("Smooth", "Animation"):
                screen.run(cmd)
        d = host.clock()
        tick.append(b - a)
        draw.append(c - b)
        paint.append(d - c)
    return [tick, draw, paint]


print("                 tick          Draw          rules    (ms: middle, slowest of a hundred)")
for spec in sorted([f"examples/{f}" for f in host.listdir("examples") if f.endswith(".tla")]) + ["tests/bench/Thousand.tla"]:
    print(f"{spec.rpartition('/')[2][:-4]:12}", *[f"{sorted(t)[len(t) // 2] * 1000:6.2f} {sorted(t)[-len(t) // 100] * 1000:6.2f}" for t in times(spec)])
