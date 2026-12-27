"""What the tests share."""
import host

from studio.values import StudioError

GAMES = sorted([f[:-4] for f in host.listdir("examples") if f.endswith(".tla")])
TMP = host.tempdir()
made = [0]

COUNTER = """VARIABLE n
Init == n = 0
Next == \\E k \\in KeysDown({"up", "down"}), t \\in KeysPressed({"space"}) :
    n' = IF "space" \\in t THEN 0 ELSE IF "up" \\in k THEN n + 1 ELSE n
Draw == <<ClearBackground("black"), DrawText(n, 0, 0, 10, "white")>>
Sound == IF n' > n THEN PlayTone(440, 10) ELSE <<>>
Small == n < 3
"""


def place():
    """A new folder."""
    made[0] += 1
    host.mkdir(f"{TMP}/{made[0]}")
    return f"{TMP}/{made[0]}"


def write(body, cfg="", **files):
    """A game in a folder of its own: its path. files are others beside it, _ for a dot in the name."""
    here = place()
    host.write(f"{here}/G.tla", f"---- MODULE G ----\nEXTENDS Studio\n{body}\n====\n")
    host.write(f"{here}/G.cfg", cfg)
    for name, content in files.items():
        host.write(f"{here}/{name.replace('_', '.')}", content)
    return f"{here}/G.tla"


def fails(message, f, *args):
    """f(*args) has to say so."""
    try:
        f(*args)
    except StudioError as err:
        assert message in str(err), str(err)
    else:
        raise AssertionError(f"nothing said {message!r}")


class Recorder:
    def __init__(self):
        self.calls = []

    def __getattr__(self, name):
        return lambda *args: self.calls.append((name, *args)) or 0
