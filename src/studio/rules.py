"""The rules that turn TLA+ values into raylib calls.

`Draw` evaluates to commands such as <<"DrawCircle", 10, 20, 5, "red">>: the
name of a raylib function and its arguments, in raylib's order. Each rule says
what the arguments are, one letter for each:

    i  int      f  float, given as an integer    %  float, given in percent
    c  Color, a name or <<r, g, b>> or <<r, g, b, a>>
    p  Vector2, <<x, y>>        r  Rectangle, [x, y, width, height]
    s  text, any value          t  Texture2D, the name of a picture's file
    m  Camera2D, [offset, target, rotation, zoom], the zoom in percent

To teach the studio a new command, add a line here, one to raylib.c, and its
operator to Studio.tla. The browser reads the same table.
"""
import host

from .values import StudioError, fmt

RULES = {
    "ClearBackground": "c",
    "BeginMode2D": "m", "EndMode2D": "", "BeginScissorMode": "iiii",
    "EndScissorMode": "",
    "DrawPixel": "iic", "DrawLine": "iiiic", "DrawLineEx": "ppfc",
    "DrawLineBezier": "ppfc",
    "DrawCircle": "iifc", "DrawCircleV": "pfc", "DrawCircleSector": "pfffic",
    "DrawCircleGradient": "iifcc", "DrawCircleLines": "iifc", "DrawEllipse": "iiffc",
    "DrawEllipseLines": "iiffc", "DrawRing": "pffffic", "DrawRingLines": "pffffic",
    "DrawRectangle": "iiiic", "DrawRectangleV": "ppc", "DrawRectangleRec": "rc",
    "DrawRectanglePro": "rpfc", "DrawRectangleGradientV": "iiiicc", "DrawRectangleGradientH": "iiiicc",
    "DrawRectangleLines": "iiiic", "DrawRectangleLinesEx": "rfc", "DrawRectangleRounded": "r%ic",
    "DrawRectangleRoundedLines": "r%ic",
    "DrawTriangle": "pppc", "DrawTriangleLines": "pppc", "DrawPoly": "piffc",
    "DrawPolyLines": "piffc", "DrawPolyLinesEx": "pifffc",
    "DrawText": "siiic", "DrawFPS": "ii",
    "DrawTexture": "tiic", "DrawTextureV": "tpc", "DrawTextureEx": "tpf%c",
    "DrawTextureRec": "trpc", "DrawTexturePro": "trrpfc",
    "DrawTextCentered": "siiic", "PlayTone": "ii", "PlaySound": "s",   # not of raylib: see Screen
}

#: The commands of Effects, with the same letters: see effects.py.
EFFECTS = {"Burst": "picii", "Shake": "ii", "Flash": "ci"}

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

def fields(v, names, kind):
    if type(v) is not dict or set(v) != set(names):
        raise StudioError(f"expected a {kind} with {', '.join(names)}, got {fmt(v)}")
    return [v[n] for n in names]


def rectangle(v):
    return [integer(x) for x in fields(v, ("x", "y", "width", "height"), "Rectangle")]


def camera(v):
    offset, target, rotation, zoom = fields(v, ("offset", "target", "rotation", "zoom"), "Camera2D")
    return (*point(offset), *point(target), integer(rotation), integer(zoom) / 100)


CONVERT = {"i": integer, "f": integer, "%": lambda v: integer(v) / 100, "c": color, "p": point, "r": rectangle,
           "s": text, "m": camera}


class Screen:
    """Carries out commands. `rl` is the module raylib, or a stand-in for it."""

    def __init__(self, rl, assets="."):
        self.rl, self.assets, self.loaded = rl, assets, {}

    def run(self, cmd):
        name, args = cmd[0], cmd[1:]
        try:
            kinds = RULES.get(name)
            if kinds is None:
                raise StudioError("there is no rule for this command")
            if len(args) != len(kinds):
                raise StudioError(f"takes {len(kinds)} arguments, given {len(args)}")
            args = [self.load(a, self.rl.LoadTexture) if k == "t" else CONVERT[k](a) for k, a in zip(kinds, args)]
            special = SPECIAL.get(name)
            if special:
                special(self, *args)
            else:
                getattr(self.rl, name)(*args)
        except StudioError as err:
            raise StudioError(f"{fmt(cmd)}: {err}") from None
        except (TypeError, ValueError) as err:
            raise StudioError(f"{fmt(cmd)}: wrong arguments ({err})") from None

    def load(self, file, loader):
        if file not in self.loaded:
            path = f"{self.assets}/{text(file)}"
            if not host.exists(path):
                raise StudioError(f"no such file: {path}")
            self.loaded[file] = loader(path)
        return self.loaded[file]

    def triangle(self, v1, v2, v3, c):
        if (v2[0] - v1[0]) * (v3[1] - v1[1]) - (v2[1] - v1[1]) * (v3[0] - v1[0]) > 0:
            v2, v3 = v3, v2  # raylib only shows counter-clockwise triangles
        self.rl.DrawTriangle(v1, v2, v3, c)

    def centered(self, s, x, y, size, c):
        self.rl.DrawText(s, x - self.rl.MeasureText(s, size) // 2, y, size, c)

    def tone(self, frequency, ms):
        if self.rl.IsAudioDeviceReady():
            key = frequency, ms
            if key not in self.loaded:
                self.loaded[key] = self.rl.LoadTone(frequency, ms)
            self.rl.PlaySound(self.loaded[key])

    def sound(self, file):
        if self.rl.IsAudioDeviceReady():
            self.rl.PlaySound(self.load(file, self.rl.LoadSound))


SPECIAL = {"DrawTriangle": Screen.triangle, "DrawTextCentered": Screen.centered, "PlayTone": Screen.tone,
           "PlaySound": Screen.sound}


class Nothing:
    """A raylib that does nothing, so that commands can be checked without a window."""

    def __getattr__(self, name):
        return lambda *args: 0


def for_browser():
    return {"rules": RULES, "effects": EFFECTS, "colors": PALETTE}
