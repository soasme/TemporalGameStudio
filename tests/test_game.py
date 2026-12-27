"""Playing: input, dice, invariants, and carrying on from any state."""
import engine
import host

from helpers import COUNTER, GAMES, fails, write
from studio.game import Dice, Game, RandomPlayer
from studio.values import fmt, same, json

VALUES = """CONSTANT Red
VARIABLE v
Init == v = [r |-> [a |-> 1, b |-> "x\\"y"], s |-> {{}, {1, 2}}, t |-> <<<<>>, <<TRUE, -3>>>>,
             f |-> 0 :> "zero" @@ 5 :> "five", p |-> (1..2) \\X (3..4), c |-> Red]
Next == v' = v
Draw == <<>>"""


def test_input_and_sound():
    g = Game(write(COUNTER))
    assert g.state == {"n": 0}
    assert g.tick(held=["up"]) and g.state == {"n": 1}
    assert g.sound() == [["PlayTone", 440, 10]]
    assert g.tick() and g.state == {"n": 1} and g.sound() == []
    assert g.tick(held=["up", "space"], tapped=["space"]) and g.state == {"n": 0}


def test_mouse_is_clamped():
    g = Game(write("VARIABLE p\nInit == p = <<0, 0>>\nNext == p' \\in MousePosition(10, 5)\nDraw == <<>>"))
    g.tick(mouse=(3, 99))
    assert g.state == {"p": [3, 4]}


def test_invariants_are_watched():
    g = Game(write(COUNTER, "INVARIANT Small"))
    for _ in range(3):
        assert not g.violated
        g.tick(held=["up"])
    assert g.violated == ["Small"]


def test_the_game_stutters_when_nothing_can_happen():
    g = Game(write("VARIABLE n\nInit == n = 0\nNext == n < 1 /\\ n' = n + 1\nDraw == <<>>"))
    assert g.tick() and not g.tick() and g.state == {"n": 1}


def test_dice():
    spec = write("VARIABLE n\nInit == n \\in 1..100\nNext == n' \\in 1..100\nDraw == <<>>")

    def play(seed):
        g, out = Game(spec, seed=seed), []
        for _ in range(20):
            g.tick()
            out.append(g.state["n"])
        return out
    assert play(1) == play(1) != play(2)
    d, seen = Dice(0), [0] * 6
    for _ in range(6000):
        seen[d.below(6)] += 1
    assert min(seen) > 850 and max(seen) < 1150, seen


def test_forgetting_changes_nothing():
    """A game that is reloaded from its state all the time goes the same way as one that is not."""
    def play(name, forget):
        g, p, out = Game(f"examples/{name}.tla", seed=3), RandomPlayer(3), []
        g.FORGET, g.SLOW = forget, 1e9
        for _ in range(60):
            g.tick(**p())
            out.append(same(g.state))
        return out
    for name in GAMES:
        assert play(name, 5) == play(name, 10 ** 9), name


def test_every_kind_of_value_survives():
    g = Game(write(VALUES, "CONSTANT Red = Red"))
    before = g.state
    g.jump(before)
    g.tick()
    assert fmt(g.state) == fmt(before)
    assert g.model.eval(g.step, "v.c = Red /\\ v.p = (1..2) \\X (3..4) /\\ v.f[5] = \"five\"") is True
    assert engine.parse(json(before)) == before
    assert engine.parse('"\\u00e9\\u2203\\ud83d\\ude00"') == "é∃😀"


def test_reload_keeps_the_state():
    spec = write(COUNTER)
    g = Game(spec)
    g.tick(held=["up"])
    source = host.read(spec).decode()
    for old, new in (("VARIABLE n", "VARIABLES n, m"), ("Init == n = 0", "Init == n = 0 /\\ m = 7"),
                     ("Next ==", "Next == m' = m /\\")):
        source = source.replace(old, new)
    host.write(spec, source)
    g.reload(g.state)
    assert g.state == {"n": 1, "m": 7}


def test_functions_over_cells():
    """Which manyan would give as {}, or not at all, if they were not worked out first."""
    g = Game(write('VARIABLE b\nCells == (1..2) \\X (1..2)\nEmpty == [c \\in Cells |-> ""]\nInit == b = Empty\nNext == b\' = b\n'
                   'Draw == DrawText([c \\in Cells |-> c[1]], 0, 0, 10, RED)'))
    assert len(g.model.eval(g.step, "[c \\in Cells |-> 1]")["#map"]) == 4
    assert dict([(tuple(k), v) for k, v in g.model.eval(g.step, '[Empty EXCEPT ![<<2, 2>>] = "O"]')["#map"]])[2, 2] == "O"
    assert g.draw()[0][1] == {"#map": [[[1, 1], 1], [[1, 2], 1], [[2, 1], 2], [[2, 2], 2]]}


def test_a_window_has_a_size():
    fails("Window: tps is to be a number from 1, not 0", lambda: Game(write(COUNTER + "Window == [tps |-> 0]\n")))
