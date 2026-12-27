"""The rules that turn TLA+ values into raylib calls.

`Draw` evaluates to commands such as <<"DrawCircle", 10, 20, 5, "red">>: the
name of a raylib function and its arguments, in raylib's order. Each rule says
what the arguments are, one letter for each:

    i  int      f  float, given as an integer    %  float, given in percent
    c  Color, a name or <<r, g, b>> or <<r, g, b, a>>
    p  Vector2, <<x, y>>        r  Rectangle, [x, y, width, height]
    s  text, any value          t  Texture2D, the name of a picture's file
    m  Camera2D, [offset, target, rotation, zoom], the zoom in percent
    v  Vector3, <<x, y, z>>, in hundredths      q  Vector2, in hundredths
    M  Camera3D, [position, target, up, fovy, projection]        o  Model, the name of a model's file
    g  rows of dots, a string for each      k  colours by letter, [r |-> RED]
    w  a kind of wave    n  the notes of a tune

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
    "BeginMode3D": "M", "EndMode3D": "", "BeginTurn3D": "vvf", "EndTurn3D": "",
    "DrawLine3D": "vvc", "DrawTriangle3D": "vvvc", "DrawPlane": "vqc", "DrawCube": "v%%%c", "DrawCubeV": "vvc",
    "DrawCubeWires": "v%%%c", "DrawCubeWiresV": "vvc", "DrawSphere": "v%c", "DrawCylinder": "v%%%ic", "DrawGrid": "i%",
    "DrawBillboard": "Mtv%c", "DrawModel": "ov%c", "DrawModelEx": "ovvfvc",
    "DrawTextCentered": "siiic", "DrawPixels": "giiik",   # not of raylib: see Screen
}

#: The commands of Sound, and of Music.
SOUNDS = {"PlaySound": "s", "SetSoundVolume": "s%", "SetSoundPitch": "s%", "SetSoundPan": "s%", "PlayTone": "ii", "PlayToneEx": "wiii%"}
MUSIC = {"PlayMusicStream": "s", "SetMusicVolume": "s%", "PlayTune": "niw%"}
WAVES = ("square", "sine", "triangle", "noise")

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
    """Words as they are, several things one after the other, and other values as TLA+ writes them."""
    if type(v) is list:
        return " ".join([text(x) for x in v])
    return v if type(v) is str else fmt(v)


def color(v):
    if type(v) is str:
        c = NAMED.get(v) or NAMED.get(v.lower())
        if c:
            return c
    if type(v) is list and len(v) in (3, 4) and all([type(x) is int and 0 <= x <= 255 for x in v]):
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
NAMED = {n.lower(): c for n, c in PALETTE.items()}


def fields(v, names, kind):
    if type(v) is not dict or set(v) != set(names):
        raise StudioError(f"expected a {kind} with {', '.join(names)}, got {fmt(v)}")
    return [v[n] for n in names]


def rectangle(v):
    if type(v) is dict and len(v) == 4 and "x" in v and "y" in v and "width" in v and "height" in v:   # there are many
        return [integer(v["x"]), integer(v["y"]), integer(v["width"]), integer(v["height"])]
    return fields(v, ("x", "y", "width", "height"), "Rectangle")


def camera(v):
    offset, target, rotation, zoom = fields(v, ("offset", "target", "rotation", "zoom"), "Camera2D")
    return (*point(offset), *point(target), integer(rotation), integer(zoom) / 100)


def vector(v):
    if type(v) is not list or len(v) != 3:
        raise StudioError(f"expected a point in space <<x, y, z>>, got {fmt(v)}")
    return integer(v[0]) / 100, integer(v[1]) / 100, integer(v[2]) / 100


def size(v):
    x, y = point(v)
    return x / 100, y / 100


def camera3(v):
    position, target, up, fovy, projection = fields(v, ("position", "target", "up", "fovy", "projection"), "Camera3D")
    return (*vector(position), *vector(target), *vector(up), integer(fovy) / (100 if projection == 1 else 1), integer(projection))


def wave(v):
    if v not in WAVES:
        raise StudioError(f"{fmt(v)} is not a wave; use one of {', '.join([fmt(w) for w in WAVES])}")
    return v


def notes(v):
    if type(v) is not list or not v or any(type(x) is not int or x < 0 for x in v):
        raise StudioError(f"expected a sequence of frequencies, got {fmt(v)}")
    return " ".join([str(x) for x in v])


def rows(v):
    if type(v) is not list or any(type(row) is not str for row in v):
        raise StudioError(f"expected rows of dots, a sequence of strings, got {fmt(v)}")
    return v


def letters(v):
    if type(v) is dict and "#map" in v:   # a function from strings, some of which are no names
        v = dict([(k, x) for k, x in v["#map"]])
    if type(v) is not dict or any(type(k) is not str or len(k) != 1 for k in v):
        raise StudioError(f"expected a colour for each letter, such as [r |-> RED], got {fmt(v)}")
    return {k: color(c) for k, c in v.items()}


CONVERT = {"g": rows, "k": letters, "i": integer, "f": integer, "%": lambda v: integer(v) / 100, "c": color, "p": point, "r": rectangle,
           "s": text, "m": camera, "w": wave, "n": notes, "v": vector, "q": size, "M": camera3}


class Screen:
    """Carries out commands. `rl` is the module raylib, or a stand-in for it."""

    def __init__(self, rl, assets="."):
        self.rl, self.assets, self.loaded = rl, assets, {}
        self.plans = {}
        self.pictures = {}   # rows of dots -> their rectangles
        self.playing = {}   # music -> [its stream, its volume now, the volume it goes to]

    def run(self, cmd):
        name = cmd[0]
        try:
            does, converters = self.plans.get(name) or self.plan(name)
            if len(cmd) - 1 != len(converters):
                raise StudioError(f"takes {len(converters)} arguments, given {len(cmd) - 1}")
            args, i = [], 1
            for convert in converters:
                v = cmd[i]
                args.append(v if convert is integer and type(v) is int else convert(v))
                i += 1
            does(*args)
        except StudioError as err:
            raise StudioError(f"{fmt(cmd)}: {err}") from None
        except (TypeError, ValueError) as err:
            raise StudioError(f"{fmt(cmd)}: wrong arguments ({err})") from None

    def plan(self, name):
        """(what carries out a command, how to convert each argument), worked out once."""
        kinds = RULES.get(name, SOUNDS.get(name))
        if kinds is None:
            raise StudioError("there is no rule for this command")
        special = SPECIAL.get(name)
        does = (lambda *args: special(self, *args)) if special else getattr(self.rl, name)
        self.plans[name] = does, [self.texture if k == "t" else self.model if k == "o" else CONVERT[k] for k in kinds]
        return self.plans[name]

    def texture(self, file):
        return self.load(file, self.rl.LoadTexture)

    def model(self, file):
        return self.load(file, self.rl.LoadModel)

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

    def pixels(self, rows, x, y, scale, colors):
        """Dots of the same colour beside each other are one rectangle, and so are such rows of them below each other."""
        size, rectangle = abs(scale), self.rl.DrawRectangle
        for dot, i, j, w, h in self.blocks(rows, scale < 0):
            if dot in colors:
                rectangle(x + i * size, y + j * size, w * size, h * size, colors[dot])

    def blocks(self, rows, mirrored):
        """The rectangles of one letter in rows of dots, [letter, x, y, width, height]. web/draw.js finds the same.

        A picture is drawn in every frame, so what was found is kept.
        """
        key = mirrored, "\n".join(rows)
        out = self.pictures.get(key)
        if out is not None:
            return out
        out, above = [], {}
        for j, row in enumerate(rows):
            i, n, here = 0, len(row), {}
            while i < n:
                k = i + 1
                while k < n and row[k] == row[i]:
                    k += 1
                same = row[i], (n - k if mirrored else i), k - i
                block = above.get(same)
                if block:
                    block[4] += 1
                else:
                    block = [same[0], same[1], j, same[2], 1]
                    out.append(block)
                here[same] = block
                i = k
            above = here
        if len(self.pictures) >= 500:
            self.pictures.clear()
        self.pictures[key] = out
        return out

    def centered(self, s, x, y, size, c):
        self.rl.DrawText(s, x - self.rl.MeasureText(s, size) // 2, y, size, c)

    def tone(self, frequency, ms):
        self.slide("square", frequency, frequency, ms, 1)

    def slide(self, *shape):
        if self.rl.IsAudioDeviceReady():
            if shape not in self.loaded:
                self.loaded[shape] = self.rl.LoadTone(*shape)
            self.rl.PlaySound(self.loaded[shape])

    def sound(self, does, file, *args):
        if self.rl.IsAudioDeviceReady():
            getattr(self.rl, does)(self.load(file, self.rl.LoadSound), *args)

    def music(self, cmds):
        """What Music says is to be heard. What was, and is not, fades."""
        want = {}
        for name, *args in cmds:
            kinds = MUSIC.get(name)
            shown = fmt([name, *args])
            if kinds is None:
                raise StudioError(f"{shown}: there is no music like this; the commands are {', '.join(MUSIC)}")
            if len(args) != len(kinds):
                raise StudioError(f"{shown}: takes {len(kinds)} arguments, given {len(args)}")
            try:
                args = [CONVERT[k](a) for k, a in zip(kinds, args)]
            except StudioError as err:
                raise StudioError(f"{shown}: {err}") from None
            if name == "PlayMusicStream":
                want.setdefault(args[0], 1)
            elif name == "SetMusicVolume":
                want[args[0]] = args[1]
            else:
                want[tuple(args[:3])] = args[3]
        if not self.rl.IsAudioDeviceReady():
            return
        for key, volume in want.items():
            if key not in self.playing:
                stream = self.rl.LoadTune(*key) if type(key) is tuple else self.load(key, self.rl.LoadMusicStream)
                self.rl.PlayMusicStream(stream)
                self.playing[key] = [stream, volume, volume]
        for key, m in self.playing.items():
            m[2] = want.get(key, 0)

    def hear(self, seconds):
        """Keep the music going: called for every frame."""
        for key, m in list(self.playing.items()):
            stream, now, to = m
            step = seconds * 2   # half a second from full to nothing
            m[1] = min(now + step, to) if now < to else max(now - step, to)
            if m[1] <= 0 and to == 0:
                self.rl.StopMusicStream(stream)
                del self.playing[key]
            else:
                self.rl.SetMusicVolume(stream, m[1])
                self.rl.UpdateMusicStream(stream)


SPECIAL = {"DrawTriangle": Screen.triangle, "DrawTextCentered": Screen.centered, "DrawPixels": Screen.pixels, "PlayTone": Screen.tone,
           "PlayToneEx": Screen.slide,
           **{n: (lambda n: lambda screen, *args: screen.sound(n, *args))(n)
              for n in ("PlaySound", "SetSoundVolume", "SetSoundPitch", "SetSoundPan")}}


class Nothing:
    """A raylib that does nothing, so that commands can be checked without a window."""

    def __getattr__(self, name):
        return lambda *args: 0


def for_browser():
    return {"rules": RULES, "sounds": {**SOUNDS, **MUSIC}, "effects": EFFECTS, "colors": PALETTE}
