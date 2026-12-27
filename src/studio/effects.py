"""What is seen but is no part of the state, so that it costs the checker nothing.

`Smooth` and `Animation` are commands of Draw. `Burst`, `Shake` and `Flash` are
commands of Effects, which is evaluated over a step, as Sound is. A Stage knows
the time, and turns a frame into plain raylib commands. web/effects.js does the
same in the browser.
"""
from .game import Dice
from .rules import CONVERT, EFFECTS, color
from .values import StudioError, fmt


def between(a, b, t):
    """From a to b, for t from 0 to 1. What cannot be mixed is b."""
    if type(a) is int and type(b) is int:
        return a + round((b - a) * t)
    if type(a) is list and type(b) is list and len(a) == len(b):
        return [between(x, y, t) for x, y in zip(a, b)]
    if type(a) is dict and type(b) is dict and list(a) == list(b):
        return {k: between(a[k], b[k], t) for k in b}
    return b


def glided(a, b, t):
    """A command, on its way from a to b. Which part of a sheet it shows does not glide, nor which way it looks."""
    c = between(a, b, t)
    if b[0] in ("DrawTextureRec", "DrawTexturePro"):
        c[2] = b[2]
    elif b[0] == "DrawPixels":
        c[4] = b[4]
    return c


class Stage:
    def __init__(self, width, height):
        self.size = width, height
        self.dice = Dice(1)   # not the game's, which a seed must repeat
        self.gliding = {}     # id -> [from, to, since]
        self.bursts, self.shakes, self.flashes = [], [], []

    def clear(self):
        self.bursts, self.shakes, self.flashes = [], [], []

    def add(self, cmd, now):
        """Start a Burst, Shake or Flash. `now` is in milliseconds."""
        name, args = cmd[0], cmd[1:]
        kinds = EFFECTS[name]
        if len(args) != len(kinds):
            raise StudioError(f"{fmt(cmd)}: takes {len(kinds)} arguments, given {len(args)}")
        try:
            args = [CONVERT[k](a) for k, a in zip(kinds, args)]
        except StudioError as err:
            raise StudioError(f"{fmt(cmd)}: {err}") from None
        if name == "Shake":
            self.shakes.append((now, *args))
        elif name == "Flash":
            self.flashes.append((now, *args))
        else:
            (x, y), count, c, speed, ms = args
            bits = []
            while len(bits) < min(count, 200):   # points in a disc: directions, and speeds
                dx, dy = self.dice.below(201) - 100, self.dice.below(201) - 100
                if dx * dx + dy * dy <= 10000:
                    bits.append((dx, dy))
            self.bursts.append((now, x, y, bits, c, speed, max(ms, 1)))

    def offset(self, now):
        """How far the picture is shaken off its place."""
        x = y = 0
        for since, pixels, ms in self.shakes:
            left = 1 - (now - since) / max(ms, 1)
            if left > 0:
                x += round((self.dice.below(201) - 100) * pixels * left / 100)
                y += round((self.dice.below(201) - 100) * pixels * left / 100)
        self.shakes = [s for s in self.shakes if now - s[0] < s[2]]
        return x, y

    def resolve(self, frame, now):
        """The plain commands of a frame, now."""
        self.seen = set()
        out = self.plain(frame, now)
        self.gliding = {k: v for k, v in self.gliding.items() if k in self.seen}
        self.bursts = [b for b in self.bursts if now - b[0] < b[6]]
        self.flashes = [f for f in self.flashes if now - f[0] < f[2]]
        for since, x, y, bits, c, speed, ms in self.bursts:
            age = now - since
            left = 1 - age / ms
            far = speed * age / 1000 * (1 + left) / 2   # slowing down
            size, faded = 2 + round(4 * left), [c[0], c[1], c[2], round(c[3] * min(1, 2 * left))]
            for dx, dy in bits:
                out.append(["DrawRectangle", x + round(dx * far / 100) - size // 2, y + round(dy * far / 100) - size // 2,
                            size, size, faded])
        for since, c, ms in self.flashes:
            out.append(["DrawRectangle", 0, 0, *self.size, [c[0], c[1], c[2], round(c[3] * (1 - (now - since) / ms))]])
        return out

    def plain(self, frame, now):
        out = []
        for cmd in frame:
            if cmd[0] == "Smooth":
                out += self.glide(fmt(cmd[1]), cmd[2], self.plain(cmd[3], now), now)
            elif cmd[0] == "Animation":
                if cmd[2]:
                    out += self.plain(cmd[2][int(now // max(cmd[1], 1)) % len(cmd[2])], now)
            else:
                out.append(cmd)
        return out

    def glide(self, key, ms, want, now):
        self.seen.add(key)
        g = self.gliding.get(key)
        if g is None or [c[0] for c in g[1]] != [c[0] for c in want]:   # new, or drawn in another way: no gliding
            self.gliding[key] = [want, want, now]
            return want
        t = min((now - g[2]) / max(ms, 1), 1)
        at = g[1] if t == 1 else [glided(a, b, t) for a, b in zip(g[0], g[1])]
        if g[1] != want:
            self.gliding[key] = [at, want, now]
        return at
