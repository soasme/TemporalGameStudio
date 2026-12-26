"""The rules that turn TLA+ values into raylib calls.

`Draw` evaluates to commands such as <<"DrawCircle", 10, 20, 5, "red">>. Each
rule is named after a raylib function and says how to convert its arguments,
one letter per argument:

    i  integer        c  colour, a name or <<r, g, b>> or <<r, g, b, a>>
    p  point <<x, y>> s  any value, shown as text

Commands that need more than that are methods of `Screen`. To teach the studio
a new command, add a line here and the function to raylib.c. The browser reads
the same table.
"""
import host

from .values import StudioError, fmt

RULES = {
    "ClearBackground": "c",
    "DrawPixel": "iic",
    "DrawLine": "iiiic",
    "DrawLineEx": "ppic",
    "DrawRectangle": "iiiic",
    "DrawRectangleLines": "iiiic",
    "DrawRectangleGradientV": "iiiicc",
    "DrawRectangleGradientH": "iiiicc",
    "DrawCircle": "iiic",
    "DrawCircleLines": "iiic",
    "DrawEllipse": "iiiic",
    "DrawPoly": "piiic",
    "DrawText": "siiic",
    "DrawFPS": "ii",
    "EndMode2D": "",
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


class Screen:
    """Carries out commands. `rl` is the module raylib, or a stand-in for it."""

    def __init__(self, rl, assets="."):
        self.rl, self.assets, self.loaded = rl, assets, {}

    def run(self, cmd):
        name, args = cmd[0], cmd[1:]
        try:
            if name in RULES:
                spec = RULES[name]
                if len(args) != len(spec):
                    raise StudioError(f"takes {len(spec)} arguments, given {len(args)}")
                getattr(self.rl, name)(*[CONVERT[k](a) for k, a in zip(spec, args)])
            elif name in SPECIAL:
                SPECIAL[name](self, *args)
            else:
                raise StudioError("there is no rule for this command")
        except (TypeError, ValueError) as err:
            raise StudioError(f"{fmt(cmd)}: wrong arguments ({err})") from None
        except StudioError as err:
            raise StudioError(f"{fmt(cmd)}: {err}") from None

    def load(self, file, loader):
        if file not in self.loaded:
            path = f"{self.assets}/{text(file)}"
            if not host.exists(path):
                raise StudioError(f"no such file: {path}")
            self.loaded[file] = loader(path)
        return self.loaded[file]

    def rounded(self, x, y, w, h, percent, c):
        self.rl.DrawRectangleRounded(x, y, w, h, integer(percent) / 100, color(c))

    def ring(self, x, y, inner, outer, c):
        self.rl.DrawRing((integer(x), integer(y)), inner, outer, color(c))

    def triangle(self, p, q, r, c):
        p, q, r = point(p), point(q), point(r)
        if (q[0] - p[0]) * (r[1] - p[1]) - (q[1] - p[1]) * (r[0] - p[0]) > 0:
            q, r = r, q  # raylib only shows counter-clockwise triangles
        self.rl.DrawTriangle(p, q, r, color(c))

    def centered(self, s, x, y, size, c):
        s = text(s)
        self.rl.DrawText(s, integer(x) - self.rl.MeasureText(s, size) // 2, y, size, color(c))

    def texture(self, file, x, y, percent):
        self.rl.DrawTextureEx(self.load(file, self.rl.LoadTexture), (integer(x), integer(y)), integer(percent) / 100)

    def camera(self, x, y, percent):
        self.rl.BeginMode2D((integer(x), integer(y)), integer(percent) / 100)

    def tone(self, hz, ms):
        key = (integer(hz), integer(ms))
        if self.rl.IsAudioDeviceReady():
            if key not in self.loaded:
                self.loaded[key] = self.rl.LoadTone(hz, ms)
            self.rl.PlaySound(self.loaded[key])

    def sound(self, file):
        if self.rl.IsAudioDeviceReady():
            self.rl.PlaySound(self.load(file, self.rl.LoadSound))


SPECIAL = {"DrawRectangleRounded": Screen.rounded, "DrawRing": Screen.ring, "DrawTriangle": Screen.triangle,
           "DrawTextCentered": Screen.centered, "DrawTexture": Screen.texture, "BeginMode2D": Screen.camera,
           "PlayTone": Screen.tone, "PlaySound": Screen.sound}


class Nothing:
    """A raylib that does nothing, so that commands can be checked without a window."""

    def __getattr__(self, name):
        return lambda *args: 0


def for_browser():
    return {"rules": RULES, "colors": PALETTE}
