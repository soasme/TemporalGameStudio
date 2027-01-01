"""The raylib window: polls input, ticks the game, draws what it says."""
import host
import raylib as rl

from .errors import explain
from . import config, tune
from .files import folder, sources, text
from .effects import Stage
from .rules import EFFECTS, Screen
from .values import StudioError, json, show

CODES = {**{c: ord(c.upper()) for c in "abcdefghijklmnopqrstuvwxyz0123456789"},
         "left": 263, "right": 262, "up": 265, "down": 264, "space": 32, "enter": 257, "tab": 258,
         "backspace": 259, "shift": 340, "ctrl": 341, "alt": 342}
BUTTONS = {"mouse_left": 0, "mouse_right": 1, "mouse_middle": 2}

# A gamepad is a keyboard with fewer keys: raylib's numbers for its buttons.
PAD = {1: "up", 2: "right", 3: "down", 4: "left", 7: "space", 6: "x", 8: "z", 5: "c", 15: "enter"}


def gamepad():
    """The keys that the gamepads hold down."""
    down = set()
    for i in range(4):
        if rl.IsGamepadAvailable(i):
            down |= {k for b, k in PAD.items() if rl.IsGamepadButtonDown(i, b)}
            x, y = rl.GetGamepadAxisMovement(i, 0), rl.GetGamepadAxisMovement(i, 1)
            down |= {k for k, on in (("left", x < -0.5), ("right", x > 0.5), ("up", y < -0.5), ("down", y > 0.5)) if on}
    return down


HELP = "F1 state  F2 pause  F3 step  F4 rewind  F5 restart  F6 hint  F7 mute  F8 tune  F11 full"
F1, F2, F3, F4, F5, F6, F7, F8, F11 = 290, 291, 292, 293, 294, 295, 296, 297, 300
MINUS, EQUAL, KP_MINUS, KP_PLUS = 45, 61, 333, 334


def wrap(line, width):
    """The line in pieces of at most `width`, broken at spaces where it can be."""
    out = []
    while len(line) > width:
        at = line.rfind(" ", 1, width + 1)
        at = width if at < 1 else at
        out.append(line[:at])
        line = line[at:].lstrip()
    return out + [line]


class Window:
    def __init__(self, game, store=None):
        """With `store`, the name of a file, what the game's Kept names is kept there."""
        self.game, w = game, game.window
        self.store, self.stored = store, game.kept
        self.tune, self.muted, self.heard = [], False, None
        rl.SetTraceLogLevel(5)
        if rl.InitWindow(w["width"], w["height"], w["title"]) is False:
            raise StudioError("no window can be opened: is there a screen, and does it do OpenGL 3.3?\nWithout one there are  tgstudio test, check, explore, sim  and  tgstudio build --html")
        rl.SetTargetFPS(w["fps"])
        if not rl.IsAudioDeviceReady():
            rl.InitAudioDevice()
        self.ray = Screen(rl, folder(game.model.spec))
        self.stage = Stage(w["width"], w["height"])
        self.taps, self.pad = set(), set()
        self.state, self.frame = game.state, []
        self.debug = self.paused = False
        self.clock = host.clock   # that effects and animations go by
        self.problem = None  # (heading, details), shown over a stopped game
        self.hint = ""
        self.knob = None   # the number that F8 has in hand, by its place in knobs()

    def close(self):
        rl.CloseAudioDevice()
        rl.CloseWindow()

    def stop(self, heading, details):
        self.problem = (heading, details)
        print(f"\n{heading}\n{details}")

    def attempt(self, f, *args):
        """Run f; if the spec is at fault, stop the game and say so."""
        try:
            return f(*args)
        except StudioError as err:
            self.stop("Error", str(err))

    def refresh(self):
        self.state, self.frame, self.tune = self.game.state, self.game.draw(), self.game.music()
        if self.store:
            keep = self.game.keeping()
            if keep != self.stored:
                self.stored = self.game.kept = keep
                host.mkdir(folder(self.store))
                host.write(self.store, json(keep))

    # --- tuning
    def files(self):
        """The text of all that a game is made of, by path."""
        cfg = self.game.cfg or config.played(self.game.model.spec)
        return {**sources(self.game.model.spec), **({cfg: text(cfg)} if host.exists(cfg) else {})}

    def knobs(self):
        """(path, Number) of every number that can be turned."""
        spec, cfg = self.game.model.spec, self.game.cfg or config.played(self.game.model.spec)
        return ([(spec, n) for n in tune.numbers(text(spec))]
                + ([(cfg, n) for n in tune.config_numbers(text(cfg))] if host.exists(cfg) else []))

    def turn(self):
        """F8 takes the next number, and - and = change it, in the file that says it."""
        if rl.IsKeyPressed(F8):
            self.knob = 0 if self.knob is None else self.knob + 1
            self.knob = self.knob if self.knob < len(self.knobs()) else None
        by = sum(d for k, d in ((MINUS, -1), (KP_MINUS, -1), (EQUAL, 1), (KP_PLUS, 1)) if rl.IsKeyPressed(k) or rl.IsKeyPressedRepeat(k))
        if by and self.knob is not None:
            path, n = self.knobs()[self.knob]
            was = text(path)
            host.write(path, tune.turned(was, n, n.value + by))
            try:
                self.renew()
                self.problem = None
            except StudioError as err:   # as it was
                host.write(path, was)
                self.attempt(self.renew)
                self.hint = f"{n.name} cannot be {n.value + by}: " + str(err).split("\n")[0]
            return True
        return False

    def renew(self):
        """Go on with the files as they are now."""
        size = self.game.window["width"], self.game.window["height"]
        self.game.reload(self.state)
        w = self.game.window
        if (w["width"], w["height"]) != size:
            rl.ResizeCanvas(w["width"], w["height"])
            self.stage = Stage(w["width"], w["height"])
        self.refresh()

    def tuner(self):
        """The numbers, with the one in hand marked."""
        lines = []
        for i, (_, n) in enumerate(self.knobs()):
            lines.append(f"{'>' if i == self.knob else ' '} {n.name} = {n.value}" + (f"   {n.about}" if n.about else ""))
        return "\n".join(lines)

    # --- input
    def poll(self):
        """Called every frame, so that a quick tap between two ticks is not lost."""
        self.taps |= {k for k, code in CODES.items() if rl.IsKeyPressed(code)}
        self.taps |= {k for k, b in BUTTONS.items() if rl.IsMouseButtonPressed(b)}
        before, self.pad = self.pad, gamepad()
        self.taps |= self.pad - before

    def input(self):
        held = {k for k, code in CODES.items() if rl.IsKeyDown(code)}
        held |= {k for k, b in BUTTONS.items() if rl.IsMouseButtonDown(b)}
        held |= self.pad
        tapped, self.taps = self.taps, set()
        return {"held": held | tapped, "tapped": tapped, "mouse": self.pointer()}

    def fit(self):
        """Where the picture goes in the window: as large as it can, in the middle. (x, y, width, height)"""
        w, h = self.game.window["width"], self.game.window["height"]
        sw, sh = rl.GetScreenWidth(), rl.GetScreenHeight()
        if sw * h < sh * w:
            width, height = sw, h * sw // w
        else:
            width, height = w * sh // h, sh
        return (sw - width) // 2, (sh - height) // 2, width, height

    def pointer(self):
        """The mouse, in the game's pixels."""
        x, y, width, height = self.fit()
        return ((rl.GetMouseX() - x) * self.game.window["width"] // max(width, 1),
                (rl.GetMouseY() - y) * self.game.window["height"] // max(height, 1))

    # --- output
    def paint(self, status=""):
        """Draw the current frame, then any studio chrome on top."""
        if rl.IsKeyPressed(F11):
            rl.ToggleFullscreen()
        if rl.IsKeyPressed(F7):
            self.muted = not self.muted
            rl.SetMasterVolume(0.0 if self.muted else 1.0)
        now = self.clock() * 1000
        try:
            self.ray.music([] if self.paused or self.problem else self.tune)
            self.ray.hear((now - (self.heard or now)) / 1000)
        except StudioError as err:
            self.tune = []
            self.stop("Error in Music", explain(str(err), None, sources(self.game.model.spec))[0])
        self.heard = now
        rl.BeginDrawing()
        rl.ClearBackground((0, 0, 0, 255))
        rl.BeginCanvas()
        try:
            rl.ClearBackground((0, 0, 0, 255))
            for cmd in self.stage.resolve(self.frame, now):
                self.ray.run(cmd)
        except StudioError as err:
            self.frame = []
            self.stop("Error in Draw", explain(str(err), None, sources(self.game.model.spec))[0])
        x, y, width, height = self.fit()
        dx, dy = self.stage.offset(now)
        rl.EndCanvas(x + dx * width // self.game.window["width"], y + dy * width // self.game.window["width"], width, height)
        w, h = rl.GetScreenWidth(), rl.GetScreenHeight()
        if self.debug:
            self.panel("State", show(self.state), (0, 0, 0, 190))
        elif self.knob is not None:
            self.panel("Tune:  F8 next   - less   = more", self.tuner(), (23, 32, 92, 190))
        if self.problem:
            self.panel(*self.problem, (120, 10, 20, 225))
        status = status or self.hint
        if status or self.paused or self.debug or self.problem:
            rl.DrawRectangle(0, h - 18, w, 18, (0, 0, 0, 200))
            rl.DrawText(status or HELP, 6, h - 14, 10, (220, 220, 220, 255))
        rl.EndDrawing()

    @staticmethod
    def panel(heading, body, bg):
        w, h = rl.GetScreenWidth(), rl.GetScreenHeight()
        lines = [x for line in body.split("\n") for x in wrap(line, max(w // 7, 20))]
        lines = lines[:max((h - 60) // 13, 1)]
        rl.DrawRectangle(0, 0, w, 34 + 13 * len(lines), bg)
        rl.DrawText(heading, 8, 6, 20, (255, 255, 255, 255))
        for i, line in enumerate(lines):
            rl.DrawText(line, 8, 30 + 13 * i, 10, (240, 240, 240, 255))

    def shot(self, path):
        """Save the current frame as an image."""
        self.paint()
        rl.Screenshot(path)

    # --- playing
    def tick(self):
        if not self.game.tick(**self.input()):
            return False
        self.began()
        self.refresh()
        if self.game.violated:
            self.stop(f"Violated: {', '.join(self.game.violated)}", show(self.state))
        return True

    def began(self):
        """Start the sounds and effects of the tick just taken."""
        for cmd in self.game.sound():
            if cmd[0] in EFFECTS:
                self.stage.add(cmd, self.clock() * 1000)
            else:
                self.ray.run(cmd)

    def play(self, watch=False, record=None, tuning=False):
        """The game loop. `record`, if given, is a list that collects every state. `tuning` lets F8 change the files."""
        g = self.game
        past = []  # (state, frame), a minute of them: states never change, so rewinding is just a list
        rewound = False
        owed, seen = 0.0, self.files() if watch else None

        self.attempt(self.refresh)
        if record is not None:
            record.append(self.state)
        while not rl.WindowShouldClose():
            self.poll()
            tps = g.window["tps"]
            if tuning and self.turn():
                seen, rewound = self.files() if watch else None, False
            if watch:
                now = self.files()
                if now != seen:
                    seen, self.problem, rewound = now, None, False
                    self.attempt(self.renew)
                    if not self.problem:
                        print("reloaded")
            if rl.IsKeyPressed(F1):
                self.debug = not self.debug
            if rl.IsKeyPressed(F2):
                self.paused = not self.paused
            if rl.IsKeyPressed(F5):
                self.problem, rewound = None, False
                past.clear()
                self.attempt(lambda: (g.start(), self.refresh()))
            if rl.IsKeyPressed(F6) and self.game.state and not self.problem:
                if rewound:
                    rewound = False
                    self.attempt(g.jump, self.state)
                self.hint = "Hint: thinking..."
                self.paint()
                try:
                    self.hint = "Hint: " + g.hint()
                except StudioError as err:
                    self.hint = f"Hint: {err}"
                owed = 0.0
                rl.GetFrameTime()
            if rl.IsKeyDown(F4) and past:
                self.paused, self.problem, rewound = True, None, True
                self.stage.clear()
                self.state, self.frame = past.pop()
                if record and len(record) > 1:
                    record.pop()
            step = rl.IsKeyPressed(F3)
            self.paused = self.paused or step
            if self.problem or (self.paused and not step):
                owed = 0.0
                self.taps.clear()
            else:
                if rewound:
                    rewound = False
                    self.attempt(g.jump, self.state)
                owed = 1.0 if step else min(owed + rl.GetFrameTime() * tps, 4.0)
                while owed >= 0.999 and not self.problem:
                    before = self.state, self.frame
                    if self.attempt(self.tick):
                        if self.state != before[0]:
                            self.hint = ""
                        past.append(before)
                        if len(past) > 120 * tps:
                            past = past[-60 * tps:]
                        if record is not None:
                            record.append(self.state)
                    owed = max(owed - 1.0, 0.0)
            self.paint()
        self.close()

    # --- replaying a trace
    def replay(self, states, tps):
        frames = list(self.game.frames(states))
        i, clock = 0, 0.0
        while not rl.WindowShouldClose():
            if rl.IsKeyPressed(CODES["space"]):
                self.paused = not self.paused
                if i == len(states) - 1:
                    i, self.paused = 0, False
            for key, d in (("left", -1), ("right", 1)):
                if rl.IsKeyPressed(CODES[key]) or rl.IsKeyPressedRepeat(CODES[key]):
                    i, self.paused = max(0, min(len(states) - 1, i + d)), True
            if rl.IsKeyPressed(F1):
                self.debug = not self.debug
            clock = 0.0 if self.paused else clock + rl.GetFrameTime() * tps
            if clock >= 1:
                clock, i = 0.0, min(i + 1, len(states) - 1)
            self.state, self.frame = states[i], frames[i]
            self.paint(f"state {i + 1}/{len(states)}   space play/pause   left/right step   F1 state")
        self.close()
