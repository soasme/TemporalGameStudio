"""tgstudio test: what its words do, and how it says what went wrong."""
import host

from helpers import COUNTER, fails, write
from studio import cli, harness
from studio.files import text

DICE = """VARIABLES n, at
Init == n \\in 1..3 /\\ at = <<0, 0>>
Next == \\E b \\in KeysDown({"mouse_left", "a", "b"}), p \\in MousePosition(100, 100) :
    /\\ n' \\in 1..6
    /\\ at' = IF "mouse_left" \\in b THEN p ELSE IF {"a", "b"} \\subseteq b THEN <<9, 9>> ELSE at
Draw == <<DrawText(n, 0, 0, 10, WHITE), Smooth(1, 50, DrawPixel(at[1], at[2], RED))>>
"""


def run(tests, body=COUNTER, cfg="", update=False, only=None, spec=None):
    """(how many failed, what it said)"""
    spec = spec or write(body, cfg)
    said = []
    host.write(spec[:-4] + ".test", tests)
    failed = harness.run(spec, only, seconds=20, update=update, say=said.append)
    return failed, "\n".join(said)


def good(tests, body=COUNTER, cfg="", **more):
    failed, said = run(tests, body, cfg, **more)
    assert not failed, said
    return said


def bad(message, tests, body=COUNTER, cfg=""):
    failed, said = run(tests, body, cfg)
    assert failed == 1 and message in said, said


def test_playing():
    good("""
test holding
    hold up
    hold up 3
    expect n = 4
    hold up until n = 10
    expect n = 10
    hold up+down 2      \\* two at once
    expect n = 12

test tapping
    hold up 2
    press space
    expect n = 0
    press up up up
    expect n = 3
    press up+space
    expect n = 0

test waiting
    wait
    wait 5
    expect n = 0

test each starts afresh
    expect n = 0""")


def test_until_plays_at_least_once():
    good("test a\n  hold up until n < 5\n  expect n = 1")


def test_given():
    good("test a\n  given n = 40 + 2\n  hold up\n  expect n = 43\n  given n = n * 2\n  expect n = 86")
    bad("write  given VARIABLE = VALUE, with one of n", "test a\n  given m = 1")


def test_dice_can_be_told_how_to_fall():
    good("""
test a
    start n = 2
    expect n = 2
    wait where n = 6
    expect n = 6
    hold a 3 where n = 5
    expect n = 5
    press a+b where n = 1
    expect <<n, at>> = <<1, <<9, 9>>>>""", DICE)
    bad("of the 6 ways it can go, none is like that", "test a\n  wait where n = 7", DICE)
    bad("no state of Init is like that", "test a\n  start n = 4", DICE)


def test_the_dice_are_the_same_each_time():
    body = "test {0}\n  {1}\n  wait 9\n  given at = <<n, n>>\n  snapshot same"
    spec = write(DICE)
    run(body.format("a", "seed 5"), update=True, spec=spec)
    assert run(body.format("a", "seed 5"), spec=spec)[0] == 0


def test_the_mouse():
    good("""
test a
    click 30 40
    expect at = <<30, 40>>
    point <<n - n, 7>>
    hold mouse_left
    expect at = <<0, 7>>""", DICE)
    bad("give a position", "test a\n  click here", DICE + "here == 5")


def test_what_is_drawn_and_played():
    good("""
test a
    hold up
    expect draws DrawText
    expect draws DrawText(1, 0, 0, 10, WHITE)
    expect not draws DrawCircle
    expect not draws DrawText(2, 0, 0, 10, WHITE)
    expect plays PlayTone(440, 10)
    expect draws <<ClearBackground(BLACK), DrawText(1, 0, 0, 10, WHITE)>>
    wait
    expect not plays PlayTone""")
    good("test inside Smooth\n  expect draws DrawPixel(0, 0, RED)\n  expect draws Smooth", DICE)
    bad('it draws:\n        <<"DrawText", 0, 0, 0, 10, "white">>', "test a\n  expect draws DrawText(5, 0, 0, 10, WHITE)")
    bad("it plays:\n        nothing", "test a\n  expect plays PlayTone")
    bad("it draws", "test a\n  expect not draws DrawText")


def test_what_went_wrong():
    bad("n is 1, not 5", "test a\n  hold up\n  expect n = 5")
    bad("line 3, after 1 tick:", "test a\n  hold up\n  expect n = 5")
    bad("it is FALSE", "test a\n  expect n > 5")
    bad("/\\ n = 0", "test a\n  expect n > 5")
    bad("n + 1 is 1, neither TRUE nor FALSE", "test a\n  expect n + 1")
    bad("nope", "test a\n  expect nope = 1")
    bad('there is no key called "upp"', "test a\n  hold upp")
    bad("which keys?", "test a\n  press")
    bad("is not a number of ticks", 'test a\n  hold up "x"')


def test_an_expression_over_lines():
    good("test a\n  expect\n      /\\ n = 0\n      /\\ n < 1\n  hold up\n  expect n =\n    1")
    good("""
test lists within lists keep their columns
    expect /\\ n = 0
           /\\ \\/ n = 1
              \\/ n = 0 /\\ n < 5
           /\\ n < 2
    given n = LET a == 1
                  b == 2
              IN  a + b
    expect n = 3
    never /\\ n = 1
          /\\ n = 2""", COUNTER.replace("n + 1 ELSE n", "(n + 1) % 5 ELSE n"))


def test_invariants_are_watched():
    bad("the invariant Small does not hold any more", "test a\n  hold up 9", cfg="INVARIANT Small")
    bad("after 3 ticks", "test a\n  hold up 9", cfg="INVARIANT Small")
    bad("the invariant Small", "test a\n  given n = 7\n  wait", cfg="INVARIANT Small")
    good("test two that need each other\n  given n = 9\n  given n = 1\n  wait", cfg="INVARIANT Small")


BOUNDED = COUNTER.replace("n + 1 ELSE n", "(n + 1) % 5 ELSE n")


def test_asking_the_checker():
    good("""
test a
    can n = 4
    can n = 4 in 4
    never n = 5
    given n = 2
    can n = 4 in 2
    can n = 0 in 1
    can n = 2 in 0
    expect n = 2""", BOUNDED)
    bad("the shortest way takes 4 ticks, not 3:\n        up up up up", "test a\n  can n = 4 in 3", BOUNDED)
    bad("no player can", "test a\n  can n = 5", BOUNDED)
    bad("it takes 2 ticks:\n        up up", "test a\n  never n = 2", BOUNDED)


def test_traps():
    good("test a\n  always can n = 4", BOUNDED)
    trap = BOUNDED.replace('"space" \\in t THEN 0', '"space" \\in t \\/ n = 9 THEN 9')
    bad("there is no way on from 1 of 6 states. The soonest is after 1 ticks:\n        space", "test a\n  always can n = 4", trap)
    bad("write  always can EXPR", "test a\n  always n = 4")


def test_a_constraint_bounds_a_search():
    good("test a\n  never n = -1", COUNTER + "Few == n < 9", "CONSTRAINT Few")


def test_checking_invariants():
    good("test a\n  check", BOUNDED + "Five == n < 5", "INVARIANT Five")
    good("test a\n  check Five Five", BOUNDED + "Five == n < 5")
    bad("after 3 ticks one does not hold", "test a\n  check", BOUNDED, "INVARIANT Small")
    bad("which invariants?", "test a\n  check", BOUNDED)


def test_other_constants():
    spec = write("CONSTANT N\nVARIABLE n\nInit == n = N\nNext == n' = n\nDraw == <<>>", "CONSTANT N = 1")
    host.write(spec[:-4] + ".play.cfg", "CONSTANT N = 100")
    assert run("test play\n  expect n = 100\ntest check\n  config G.cfg\n  expect n = 1\ntest play again\n  expect n = 100", spec=spec)[0] == 0
    assert run("config G.cfg\ntest both\n  expect n = 1\ntest of them\n  expect n = 1", spec=spec)[0] == 0
    assert "no such file" in run("test a\n  config Other.cfg", spec=spec)[1]


def test_snapshots():
    spec, tests = write(COUNTER), "test a b\n  snapshot\n  hold up\n  snapshot after"
    failed, said = run(tests, spec=spec)
    assert failed == 1 and "--update" in said
    assert "2 snapshots written" in run(tests, spec=spec, update=True)[1]
    here = spec[:-4] + ".snapshots"
    assert sorted(host.listdir(here)) == ["a-b-1.txt", "a-b-after.txt"]
    assert text(f"{here}/a-b-after.txt") == '<<"ClearBackground", "black">>\n<<"DrawText", 1, 0, 0, 10, "white">>\n'
    assert run(tests, spec=spec)[0] == 0
    assert "0 snapshots written" in run(tests, spec=spec, update=True)[1]
    failed, said = run(tests.replace("hold up", "hold up 2"), spec=spec)
    assert failed == 1 and '- <<"DrawText", 1' in said and '+ <<"DrawText", 2' in said, said


def test_a_recording_must_stay_possible():
    from studio.game import Game
    spec = write(COUNTER)
    g = Game(spec)
    states = [g.state]
    for held in (["up"], ["up"], [], ["up"]):
        g.tick(held=held)
        states.append(g.state)
    cli.save(spec[:-5] + "play.trace", spec, None, states)
    good("test a\n  replay play.trace\n  expect n = 3", spec=spec)
    host.write(spec, text(spec).replace("n + 1", "n + 2"))
    failed, said = run("test a\n  replay play.trace", spec=spec)
    assert failed and "step 1 cannot happen any more" in said, said


def test_a_monkey():
    good("test a\n  play 50", DICE)
    bad("the invariant Small", "test a\n  play 500", cfg="INVARIANT Small")
    bad("not a colour", "test a\n  play 500", COUNTER.replace('"white"', 'IF n > 2 THEN "whit" ELSE WHITE'))


def test_files_of_tests():
    def read(source):
        return [(t.name, [s[1:] for s in t.steps]) for t in harness.read(source, "G.test")]
    assert read("seed 1\ntest a\n wait\n\ntest b \\* second\n hold up\n   2") == [
        ("a", [["seed", "     1"], ["wait", ""]]), ("b", [["seed", "     1"], ["hold", "      up\n   2"]])]
    fails("line 2: a step cannot begin with 'jump'", read, "test a\n  jump 5")
    fails("line 3: a test needs a name of its own", read, "test a\n  wait\ntest a")
    fails("needs a name", read, "test")
    fails("no such file", harness.run, write(COUNTER))
    fails("there are no .test files", harness.run, "docs")


def test_choosing_tests():
    said = good("test one\n  wait\ntest two\n  wait", only="TW")
    assert "one" not in said and "1 passed" in said
    fails("no test has a name like that", lambda: run("test one\n  wait", only="three"))


def test_the_command():
    spec = write(COUNTER)
    host.write(spec[:-4] + ".test", "test a\n  expect n = 0")
    assert cli.main(["test", spec]) == 0 and cli.main(["test", spec[:-6]]) == 0
    host.write(spec[:-4] + ".test", "test a\n  expect n = 1")
    assert cli.main(["test", spec]) == 1


def test_every_word_is_in_the_guide():
    guide = text("docs/testing.md")
    for word in harness.STEPS:
        assert f"`{word}" in guide or f"    {word}" in guide, word
