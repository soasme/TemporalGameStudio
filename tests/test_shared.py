"""What the desktop and the browser must agree on, from tests/shared.json. tests/web/shared.test.mjs is the other half."""
import engine
import host

from studio.effects import Stage
from studio.files import keys_in
from studio.game import KEYS
from studio import tune
from studio.values import StudioError, flatten, fmt

DATA = engine.parse(host.read("tests/shared.json").decode())


def test_text():
    for v, want in DATA["text"]:
        assert fmt(v) == want, fmt(v)


def test_frames():
    for frame, want in DATA["frames"]:
        try:
            got = flatten(frame)
        except StudioError as err:
            got = str(err)
        assert got == want, got


def test_stage():
    for case in DATA["stage"]:
        s = Stage(100, 100)
        for now, frame, want in case["at"]:
            got = s.resolve(frame, now)
            assert got == want, f"{case['about']}, at {now}: {got}"


def test_keys():
    for source, want in DATA["keys"]:
        assert [k for k in keys_in([source], KEYS) if not k.startswith("mouse")] == want


def test_numbers():
    for source, want in DATA["numbers"]:
        assert [[n.name, n.value, n.at, n.end, n.about] for n in tune.numbers(source)] == want, source
    for source, want in DATA["config numbers"]:
        assert [[n.name, n.value, n.at, n.end] for n in tune.config_numbers(source)] == want, source
