"""Mistakes are explained, and the place is shown."""
import engine
import host

from helpers import COUNTER, fails, write
from studio import cli
from studio.errors import explain
from studio.game import Game
from studio.rules import Nothing, Screen
from studio.values import StudioError, flatten


def test_mistakes():
    for old, new, message in (("n + 1", "oops", "there is no operator called oops"),
                              ('"up", "down"', '"upp"', 'there is no key called "upp"'),
                              ("Draw ==", "Paint ==", "does not define Draw")):
        fails(message, lambda: Game(write(COUNTER.replace(old, new))).tick())
    fails("no such file", Game, "nowhere.tla")
    fails("there is no command", cli.parse, ["paly"])
    fails("--seed needs a number", cli.parse, ["run", "--seed", "x", "G.tla"])
    assert cli.parse(["run", "--seed=3", "G.tla", "--watch"])[1]["seed"] == 3


def test_drawing_mistakes():
    for cmd, message in ((["DrawRectangle", 0, 0, 1, 1, "blurple"], "not a colour"), (["DrawTeapot", 1], "no rule"),
                         (["DrawCircle", 1], "takes 4 arguments, given 1"), (["DrawPixel", 1, "a", "red"], "expected an integer"),
                         (["DrawRectangleRec", [1, 2], "red"], "expected a Rectangle with x, y, width, height"),
                         (["DrawTexture", "x.png", 0, 0, "white"], "no such file")):
        fails(message, Screen(Nothing()).run, cmd)
    fails("not a frame", flatten, 42)


def test_errors_show_the_place():
    """As web/errors.js, which tests/web/errors.test.mjs holds to the same answers."""
    data = engine.parse(host.read("tests/errors.json").decode())
    for case in data["cases"]:
        message, place = explain(case["report"], case["where"] and tuple(case["where"]), data["sources"], data["keys"])
        assert message == case["message"] and (list(place) if place else None) == case["place"], message


def test_errors_while_playing_show_the_place():
    for old, new, message in (("n + 1", "Head(<<>>)", "line 6: cannot apply Head"), ("n + 1", 'n + "a"', "+ was given a string"),
                              ('DrawText(n,', 'DrawText(Tail(<<>>),', "line 7: cannot apply Tail")):
        try:
            g = Game(write(COUNTER.replace(old, new)))
            g.tick(held=["up"])
            g.draw()
        except StudioError as err:
            assert message in str(err) and "^" in str(err), str(err)
        else:
            raise AssertionError(message)
