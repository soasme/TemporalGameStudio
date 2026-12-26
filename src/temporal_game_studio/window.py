"""The raylib window: polls input, ticks the game, draws what it says."""
import os
import textwrap
from collections import deque

import pyray as rl

from .model import sources
from .rules import Raylib
from .values import StudioError, show

CODES = {**{c: ord(c.upper()) for c in "abcdefghijklmnopqrstuvwxyz0123456789"},
         "left": 263, "right": 262, "up": 265, "down": 264, "space": 32, "enter": 257, "tab": 258,
         "backspace": 259, "shift": 340, "ctrl": 341, "alt": 342}
BUTTONS = {"mouse_left": 0, "mouse_right": 1, "mouse_middle": 2}

HELP = "F1 state   F2 pause   F3 step   F4 rewind   F5 restart"
F1, F2, F3, F4, F5 = 290, 291, 292, 293, 294


class Window:
    def __init__(self, game):
        self.game, w = game, game.window
        rl.set_trace_log_level(rl.TraceLogLevel.LOG_WARNING)
        rl.init_window(w["width"], w["height"], w["title"])
        rl.set_target_fps(w["fps"])
        rl.init_audio_device()
        self.ray = Raylib(rl, os.path.dirname(game.model.spec))
        self.taps = set()
        self.state, self.frame = game.state, []
        self.debug = self.paused = False
        self.problem = None  # (heading, details), shown over a stopped game

    def close(self):
        rl.close_audio_device()
        rl.close_window()

    def stop(self, heading, details):
        self.problem = (heading, details)
        print(f"\n{heading}\n{details}", flush=True)

    def attempt(self, f, *args):
        """Run f; if the spec is at fault, stop the game and say so."""
        try:
            return f(*args)
        except StudioError as err:
            self.stop("Error", str(err))

    def refresh(self):
        self.state, self.frame = self.game.state, self.game.draw()

    # --- input
    def poll(self):
        """Called every frame, so that a quick tap between two ticks is not lost."""
        self.taps |= {k for k, code in CODES.items() if rl.is_key_pressed(code)}
        self.taps |= {k for k, b in BUTTONS.items() if rl.is_mouse_button_pressed(b)}

    def input(self):
        held = {k for k, code in CODES.items() if rl.is_key_down(code)}
        held |= {k for k, b in BUTTONS.items() if rl.is_mouse_button_down(b)}
        tapped, self.taps = self.taps, set()
        return {"held": held | tapped, "tapped": tapped, "mouse": (rl.get_mouse_x(), rl.get_mouse_y())}

    # --- output
    def paint(self, status=""):
        """Draw the current frame, then any studio chrome on top."""
        rl.begin_drawing()
        try:
            rl.clear_background((0, 0, 0, 255))
            for cmd in self.frame:
                self.ray.run(cmd)
        except StudioError as err:
            self.frame = []
            self.stop("Error in Draw", str(err))
        w, h = rl.get_screen_width(), rl.get_screen_height()
        if self.debug:
            self.panel("State", show(self.state), (0, 0, 0, 190))
        if self.problem:
            self.panel(*self.problem, (120, 10, 20, 225))
        if status or self.paused or self.debug or self.problem:
            rl.draw_rectangle(0, h - 18, w, 18, (0, 0, 0, 200))
            rl.draw_text(status or HELP, 6, h - 14, 10, (220, 220, 220, 255))
        rl.end_drawing()

    @staticmethod
    def panel(heading, body, bg):
        w, h = rl.get_screen_width(), rl.get_screen_height()
        lines = [x for line in body.split("\n") for x in textwrap.wrap(line, max(w // 7, 20)) or [""]]
        lines = lines[:max((h - 60) // 13, 1)]
        rl.draw_rectangle(0, 0, w, 34 + 13 * len(lines), bg)
        rl.draw_text(heading, 8, 6, 20, (255, 255, 255, 255))
        for i, line in enumerate(lines):
            rl.draw_text(line, 8, 30 + 13 * i, 10, (240, 240, 240, 255))

    def shot(self, path):
        """Save the current frame as an image."""
        self.paint()
        img = rl.load_image_from_screen()
        rl.export_image(img, str(path))
        rl.unload_image(img)

    # --- playing
    def tick(self):
        if not self.game.tick(**self.input()):
            return False
        for cmd in self.game.sound():
            self.ray.run(cmd)
        self.refresh()
        if self.game.violated:
            self.stop(f"Violated: {', '.join(self.game.violated)}", show(self.state))
        return True

    def play(self, watch=False, record=None):
        """The game loop. `record`, if given, is a list that collects every state."""
        g = self.game
        tps = g.window["tps"]
        past = deque(maxlen=60 * tps)  # (state, frame): states never change, so rewinding is just a list
        rewound = False
        owed, seen = 0.0, sources(g.model.spec)

        self.attempt(self.refresh)
        if record is not None:
            record.append(self.state)
        while not rl.window_should_close():
            self.poll()
            if watch:
                now = sources(g.model.spec)
                if now != seen:
                    seen, self.problem, rewound = now, None, False
                    self.attempt(lambda: (g.reload(self.state), self.refresh()))
                    if not self.problem:
                        print("reloaded", flush=True)
            if rl.is_key_pressed(F1):
                self.debug = not self.debug
            if rl.is_key_pressed(F2):
                self.paused = not self.paused
            if rl.is_key_pressed(F5):
                self.problem, rewound = None, False
                past.clear()
                self.attempt(lambda: (g.start(), self.refresh()))
            if rl.is_key_down(F4) and past:
                self.paused, self.problem, rewound = True, None, True
                self.state, self.frame = past.pop()
                if record and len(record) > 1:
                    record.pop()
            step = rl.is_key_pressed(F3)
            self.paused = self.paused or step
            if self.problem or (self.paused and not step):
                owed = 0.0
                self.taps.clear()
            else:
                if rewound:
                    rewound = False
                    self.attempt(g.jump, self.state)
                owed = 1.0 if step else min(owed + rl.get_frame_time() * tps, 4.0)
                while owed >= 0.999 and not self.problem:
                    before = self.state, self.frame
                    if self.attempt(self.tick):
                        past.append(before)
                        if record is not None:
                            record.append(self.state)
                    owed = max(owed - 1.0, 0.0)
            self.paint()
        self.close()

    # --- replaying a trace
    def replay(self, states, tps):
        frames = list(self.game.frames(states))
        i, clock = 0, 0.0
        while not rl.window_should_close():
            if rl.is_key_pressed(CODES["space"]):
                self.paused = not self.paused
                if i == len(states) - 1:
                    i, self.paused = 0, False
            for key, d in (("left", -1), ("right", 1)):
                if rl.is_key_pressed(CODES[key]) or rl.is_key_pressed_repeat(CODES[key]):
                    i, self.paused = max(0, min(len(states) - 1, i + d)), True
            if rl.is_key_pressed(F1):
                self.debug = not self.debug
            clock = 0.0 if self.paused else clock + rl.get_frame_time() * tps
            if clock >= 1:
                clock, i = 0.0, min(i + 1, len(states) - 1)
            self.state, self.frame = states[i], frames[i]
            self.paint(f"state {i + 1}/{len(states)}   space play/pause   left/right step   F1 state")
        self.close()
