"""The games in examples/."""
import engine
import host

from helpers import COUNTER, GAMES, TMP, fails, write
from studio import cli, harness
from studio.files import text
from studio.game import Game
from studio.values import fmt


def test_every_example_has_tests():
    """They are run by test_branches, which looks at what they cover, too."""
    assert [f"examples/{g}.test" for g in GAMES] == [t for _, t in harness.files("examples")]


def test_solve():
    here = f"{TMP}/sokoban"
    host.mkdir(here)
    for f in ("Sokoban.tla", "Sokoban.cfg"):
        host.write(f"{here}/{f}", host.read(f"examples/{f}"))
    spec = f"{here}/Sokoban.tla"
    assert cli.main(["solve", spec]) == 0
    trace = engine.parse(host.read(f"{here}/Sokoban.win.trace").decode())
    states = trace["states"]
    assert trace["cfg"] == "Sokoban.cfg" and len(states) == 24
    # Press the keys it says, and the game is won.
    game = Game(spec)
    moves = game.moves(states)
    for m in moves:
        assert game.tick(held=[m], tapped=[m])
    assert game.model.eval(game.step, "Won") is True and game.hint() == "you have won"


def test_hints():
    game = Game("examples/Sokoban.tla")
    assert game.hint(60) == "right  (23 steps to win)"
    assert game.state["steps"] == 0 and game.tick(tapped=["right"])   # and the game goes on
    # Push a crate into a corner, and there is nothing for it but to start again.
    game.jump({"man": [2, 3], "crates": {"#set": [[2, 2], [5, 3], [5, 5]]}, "steps": 0})
    assert game.hint(60) == "r  (24 steps to win)"
    stuck = Game(write("VARIABLE n\nInit == n = 0\nNext == n < 1 /\ n' = n + 1\nDraw == <<>>\nWon == n = 2"))
    assert stuck.hint() == "you cannot win from here"
    g = Game(write(COUNTER + "Won == n = 2"))
    assert g.hint() == "up  (2 steps to win)"
    fails("does not say what winning is", Game(write(COUNTER)).hint)
    lucky = Game(write("VARIABLE n\nInit == n = 0\nNext == n' \in 0..9\nDraw == <<>>\nWon == n = 7"))
    assert lucky.hint() == "wait?  (1 step to win)"
    hopeless = Game(write("VARIABLE n\nInit == n = 0\nNext == n' = n + 1\nDraw == <<>>\nWon == n < 0"))
    fails("in 1 seconds", hopeless.solve, 1)
    assert hopeless.tick()


def test_examples_check():
    # TLC 2.19 finds the same numbers of distinct states (4900, 33667, ...); `check` prints them.
    for name in ("Pong", "Snake", "Life", "Tetris"):
        assert cli.main(["check", f"examples/{name}.tla"]) == 0


def test_the_playground_starts_with_a_good_game():
    here = f"{TMP}/start"
    host.mkdir(here)
    host.write(f"{here}/Mygame.tla", host.read("web/Start.tla"))
    host.write(f"{here}/Mygame.cfg", "INIT Init\nNEXT Next\nINVARIANT Sensible")
    assert cli.main(["sim", f"{here}/Mygame.tla"]) == 0 and cli.main(["check", f"{here}/Mygame.tla"]) == 0
