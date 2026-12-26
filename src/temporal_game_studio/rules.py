"""The rules that turn TLA+ values into raylib calls.

`Draw` evaluates to commands such as <<"DrawCircle", 10, 20, 5, "red">>. Each
rule names a raylib function and says how to convert its arguments, one letter
per argument:

    i  integer        c  colour, a name or <<r, g, b>> or <<r, g, b, a>>
    p  point <<x, y>> s  any value, shown as text

Commands that need more than that are methods of `Raylib`. To teach the studio
a new command, add a line here.
"""
import io
import math
import os
import struct
import wave

from .values import StudioError, fmt

RULES = {
    "ClearBackground":      ("clear_background", "c"),
    "DrawPixel":            ("draw_pixel", "iic"),
    "DrawLine":             ("draw_line", "iiiic"),
    "DrawLineEx":           ("draw_line_ex", "ppic"),
    "DrawRectangle":        ("draw_rectangle", "iiiic"),
    "DrawRectangleLines":   ("draw_rectangle_lines", "iiiic"),
    "DrawRectangleGradientV": ("draw_rectangle_gradient_v", "iiiicc"),
    "DrawRectangleGradientH": ("draw_rectangle_gradient_h", "iiiicc"),
    "DrawCircle":           ("draw_circle", "iiic"),
    "DrawCircleLines":      ("draw_circle_lines", "iiic"),
    "DrawEllipse":          ("draw_ellipse", "iiiic"),
    "DrawPoly":             ("draw_poly", "piiic"),
    "DrawText":             ("draw_text", "siiic"),
    "DrawFPS":              ("draw_fps", "ii"),
    "EndMode2D":            ("end_mode_2d", ""),
}

COLORS = ("LIGHTGRAY GRAY DARKGRAY YELLOW GOLD ORANGE PINK RED MAROON GREEN LIME DARKGREEN SKYBLUE "
          "BLUE DARKBLUE PURPLE VIOLET DARKPURPLE BEIGE BROWN DARKBROWN WHITE BLACK BLANK MAGENTA RAYWHITE").split()


def integer(v):
    if type(v) is not int:
        raise StudioError(f"expected an integer, got {fmt(v)}")
    return v


def point(v):
    if type(v) is not list or len(v) != 2:
        raise StudioError(f"expected a point <<x, y>>, got {fmt(v)}")
    return integer(v[0]), integer(v[1])


def text(v):
    return v if type(v) is str else fmt(v)


def color(v):
    if type(v) is str and v.upper() in COLORS:
        return PALETTE[v.upper()]
    if type(v) is list and len(v) in (3, 4) and all(type(x) is int and 0 <= x <= 255 for x in v):
        return tuple(v) if len(v) == 4 else (*v, 255)
    raise StudioError(f"{fmt(v)} is not a colour; use <<r, g, b>> or one of {', '.join(COLORS).lower()}")


# raylib's own palette, spelled out so that rules can be tested without a window
PALETTE = dict(zip(COLORS, [
    (200, 200, 200, 255), (130, 130, 130, 255), (80, 80, 80, 255), (253, 249, 0, 255), (255, 203, 0, 255),
    (255, 161, 0, 255), (255, 109, 194, 255), (230, 41, 55, 255), (190, 33, 55, 255), (0, 228, 48, 255),
    (0, 158, 47, 255), (0, 117, 44, 255), (102, 191, 255, 255), (0, 121, 241, 255), (0, 82, 172, 255),
    (200, 122, 255, 255), (135, 60, 190, 255), (112, 31, 126, 255), (211, 176, 131, 255), (127, 106, 79, 255),
    (76, 63, 47, 255), (255, 255, 255, 255), (0, 0, 0, 255), (0, 0, 0, 0), (255, 0, 255, 255),
    (245, 245, 245, 255)]))

CONVERT = {"i": integer, "c": color, "p": point, "s": text}


class Raylib:
    """Executes commands. `rl` is the pyray module (or a stand-in, in tests)."""

    def __init__(self, rl, assets="."):
        self.rl, self.assets, self.cache = rl, assets, {}

    def run(self, cmd):
        name, args = cmd[0], cmd[1:]
        try:
            if name in RULES:
                fn, spec = RULES[name]
                if len(args) != len(spec):
                    raise StudioError(f"takes {len(spec)} arguments, given {len(args)}")
                getattr(self.rl, fn)(*(CONVERT[k](a) for k, a in zip(spec, args)))
            elif name in SPECIAL:
                SPECIAL[name](self, *args)
            else:
                raise StudioError("there is no rule for this command")
        except TypeError as err:
            raise StudioError(f"{fmt(cmd)}: wrong arguments ({err})") from None
        except StudioError as err:
            raise StudioError(f"{fmt(cmd)}: {err}") from None

    def load(self, file, loader):
        if file not in self.cache:
            path = os.path.join(self.assets, text(file))
            if not os.path.exists(path):
                raise StudioError(f"no such file: {path}")
            self.cache[file] = loader(path)
        return self.cache[file]

    def rounded(self, x, y, w, h, percent, c):
        self.rl.draw_rectangle_rounded((x, y, w, h), integer(percent) / 100, 8, color(c))

    def ring(self, x, y, inner, outer, c):
        self.rl.draw_ring((x, y), inner, outer, 0, 360, 48, color(c))

    def triangle(self, p, q, r, c):
        p, q, r = point(p), point(q), point(r)
        if (q[0] - p[0]) * (r[1] - p[1]) - (q[1] - p[1]) * (r[0] - p[0]) > 0:
            q, r = r, q  # raylib only shows counter-clockwise triangles
        self.rl.draw_triangle(p, q, r, color(c))

    def centered(self, s, x, y, size, c):
        s = text(s)
        self.rl.draw_text(s, integer(x) - self.rl.measure_text(s, size) // 2, y, size, color(c))

    def texture(self, file, x, y, percent):
        t = self.load(file, self.rl.load_texture)
        self.rl.draw_texture_ex(t, (x, y), 0, integer(percent) / 100, (255, 255, 255, 255))

    def camera(self, x, y, percent):
        self.rl.begin_mode_2d(self.rl.Camera2D((0, 0), (x, y), 0, integer(percent) / 100))

    def tone(self, hz, ms):
        if not self.rl.is_audio_device_ready():
            return
        key = (integer(hz), integer(ms))
        if key not in self.cache:
            data = tone_wav(*key)
            self.cache[key] = self.rl.load_sound_from_wave(
                self.rl.load_wave_from_memory(".wav", data, len(data)))
        self.rl.play_sound(self.cache[key])

    def sound(self, file):
        if self.rl.is_audio_device_ready():
            self.rl.play_sound(self.load(file, self.rl.load_sound))


SPECIAL = {"DrawRectangleRounded": Raylib.rounded, "DrawRing": Raylib.ring, "DrawTriangle": Raylib.triangle,
           "DrawTextCentered": Raylib.centered, "DrawTexture": Raylib.texture, "BeginMode2D": Raylib.camera,
           "PlayTone": Raylib.tone, "PlaySound": Raylib.sound}


def tone_wav(hz, ms, rate=22050):
    """A square-ish wave that fades out, as the bytes of a .wav file."""
    n = max(rate * ms // 1000, 1)
    frames = b"".join(struct.pack("<h", int(
        5000 * (1 - i / n) * max(-1, min(1, 3 * math.sin(2 * math.pi * hz * i / rate))))) for i in range(n))
    out = io.BytesIO()
    with wave.open(out, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(rate)
        w.writeframes(frames)
    return out.getvalue()
