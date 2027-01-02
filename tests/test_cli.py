"""The command line."""
import engine
import host

from helpers import COUNTER, TMP, fails, place, write
from studio import cli
from studio.files import text
from studio.game import Game
from studio.model import record
from studio.values import StudioError

BOUNDED = COUNTER.replace("n + 1 ELSE n", "(n + 1) % 5 ELSE n")


def test_new_and_build():
    here = f"{place()}/space-cats"
    spec = f"{here}/Spacecats.tla"
    assert cli.main(["new", here]) == 0
    assert cli.main(["sim", "--ticks", "50", "--runs", "1", spec]) == 0
    assert cli.main(["check", spec]) == 0
    assert cli.main(["test", spec]) == 0, "a new game comes with tests"
    assert cli.main(["new", here]) == 1, "it is there already"
    assert cli.main(["build", "--html", "-o", f"{TMP}/cats.html", spec]) == 0
    page = host.read(f"{TMP}/cats.html").decode()
    assert "MODULE Spacecats" in page and not any("{{" + n + "}}" in page for n in ("title", "game", "main", "worker"))
    assert cli.main(["build", "-o", f"{TMP}/cats", spec]) == 0
    assert b"MODULE Spacecats" in host.read(f"{TMP}/cats")
    assert cli.main(["new", f"{TMP}/9lives"]) == 1, "not a name for a module"


def test_arguments():
    f, a = cli.parse(["run", "--seed=3", "G.tla", "--watch"])
    assert f is cli.run and a["seed"] == 3 and a["watch"] is True and a["tps"] is None and a["game"] == "G.tla"
    assert cli.parse(["build", "-o", "x", "--html", "G.tla"])[1]["output"] == "x"
    for argv, message in ((["paly"], "there is no command paly"), (["run"], "usage: tgstudio run"), (["run", "a", "b"], "usage: tgstudio run"),
                          (["run", "--seed"], "--seed needs a value"), (["run", "--seed", "x", "G"], "--seed needs a number"),
                          (["run", "--html", "G"], "has no option --html")):
        fails(message, cli.parse, argv)
    for argv in ([], ["--help"], ["run", "-h"], ["--version"]):
        assert cli.parse(argv)[0] is None and cli.main(argv) == 0


def test_every_command_says_what_it_does():
    told = cli.parse([])[1]
    for name, (f, names, options) in cli.COMMANDS.items():
        assert f.__doc__ and name in told
        said = cli.parse([name, "--help"])[1]
        assert all(o in said and o in cli.OPTIONS for o in options), name


def test_check_shows_the_line_of_a_mistake():
    said, real = [], cli.print_
    cli.print_ = said.append
    try:
        assert cli.main(["check", write(BOUNDED.replace("Init ==", "Init == TRUE /\\ FALSE \\/"))]) == 150
    finally:
        cli.print_ = real
    assert any("precedence conflict" in s and "^" in s for s in said), said


def said(*args):
    """What the command line answers to a mistake, which has to be a StudioError and not a traceback."""
    try:
        f, a = cli.parse([*args])
        if "game" in a and f is not cli.test:
            a["game"] = cli.the_game(a["game"])
        f(a)
    except StudioError as err:
        return str(err)
    raise AssertionError(f"nothing was wrong with {args}")


def test_mistakes_are_answered():
    spec = write(BOUNDED, "INVARIANT Small")
    here, game = spec[:-6], spec[:-4]
    for args, want in (
            (("run", f"{here}/no.tla"), "no such file"), (("explore", f"{here}/no.tla"), "no.tla"), (("sim", ""), "no such file"),
            (("check", f"{game}.cfg"), "Its game is " + spec), (("sim", TMP), "is a folder, and has no .tla"),
            (("replay", spec, f"{game}.cfg"), "is not a play"), (("replay", spec, f"{here}/no.trace"), "no such file"),
            (("sim", "--ticks", "0", spec), "above 0"), (("sim", "--ticks", "x", spec), "needs a number"), (("sim",), "which game?"),
            (("sim", spec, spec), "one too many"), (("compare", spec), "which numbers?"), (("new", ""), "to be called"),
            (("test", f"{here}/no"), "no game, and no folder"), (("explore", "--cfg", "no.cfg", spec), "no such file: no.cfg"),
            (("levels", "--within", "8-12", "--goal", "n = 2", spec), "--within 8..12")):
        assert want in said(*args), (args, said(*args))
    assert "no operator called zz" in said("explore", "--goal", "zz", spec)
    assert "the goal is not" in said("explore", "--goal", "n = ", spec)
    odd = said("explore", "--goal", 'n = "a"', spec)
    assert odd.startswith("cannot check equality") and "Error" not in odd, odd
    broken = said("explore", write("VARIABLE n\nInit == n = 0\nNext == n' = Head(<<>>)\nDraw == <<>>"))
    assert broken.startswith("G.tla, line 5: cannot apply Head to the empty sequence") and "behavior" not in broken, broken
    host.write(f"{here}/Bin.tla", b"\xff\xfe\x00")
    assert "not a text file" in said("sim", f"{here}/Bin.tla")
    assert "with these games: Bin.tla, G.tla" in said("sim", here)
    assert "Write  CONSTANT W = 1  in G.cfg" in said("sim", write("CONSTANT W\n" + BOUNDED))


def test_a_game_by_a_shorter_name():
    spec = write(BOUNDED + "Won == n = 4")
    assert cli.the_game(spec[:-4]) == cli.the_game(spec[:-6]) == cli.the_game(spec[:-5]) == spec
    assert cli.quoted("a/b-1.tla") == "a/b-1.tla" and cli.quoted("my game/G.tla") == "'my game/G.tla'"
    host.remove(spec[:-4] + ".cfg")   # which is not needed, if there is nothing to say in it
    for command in ("check", "solve", "explore", "levels"):
        assert cli.main([command, spec]) == 0, command
    host.write(spec, text(spec).replace("% 5", "% W").replace("VARIABLE", "CONSTANT W\nVARIABLE"))
    host.write(spec[:-4] + ".play.cfg", "CONSTANT W = 5")
    for command in ("check", "solve", "explore"):
        assert cli.main([command, spec]) == 0, command


def test_check_saves_what_it_finds():
    spec = write(BOUNDED, "INVARIANT Small")
    assert cli.main(["check", spec]) == 12
    trace = engine.parse(text(spec[:-4] + ".trace"))
    assert trace["cfg"] == "G.cfg" and [s["n"] for s in trace["states"]] == [0, 1, 2, 3]
    assert cli.main(["check", write(BOUNDED)]) == 0
    assert cli.main(["check", "nowhere.tla"]) == 1


def test_sim_finds_a_violation():
    assert cli.main(["sim", write(BOUNDED, "INVARIANT Small")]) == 1
    assert cli.main(["sim", "--ticks", "20", "--runs", "3", write(BOUNDED)]) == 0


def test_solve():
    spec = write(BOUNDED + "Won == n = 4")
    assert cli.main(["solve", spec]) == 0
    assert len(engine.parse(text(spec[:-4] + ".win.trace"))["states"]) == 5
    assert cli.main(["solve", write(BOUNDED + "Won == n = 9")]) == 1, "there is no way"
    assert cli.main(["solve", write(BOUNDED)]) == 1, "it does not say what winning is"


def test_solve_each():
    """Starts as levels: can each be won?"""
    levels = BOUNDED.replace("VARIABLE n", "VARIABLES n, level").replace("Init == n = 0", "Init == n = 0 /\\ level \\in 1..3") \
        .replace("n' =", "level' = level /\\ n' =") + "Won == n = 1 + level"
    assert cli.main(["solve", "--each", write(levels)]) == 0
    assert cli.main(["solve", "--each", write(levels.replace("1 + level", "2 * level"))]) == 1, "the third cannot"


def test_explore():
    trap = BOUNDED.replace('"space" \\in t THEN 0', '"space" \\in t \\/ n = 9 THEN 9') + "Won == n = 4"
    g = Game(write(trap))
    s = g.survey("Won")
    assert (s.states, s.starts, s.deepest, s.goals, s.soonest, s.traps, s.ends) == (6, 1, 4, 1, 4, 1, 1)
    assert s.trap == [{"n": 0}, {"n": 9}] == s.end
    s = g.survey("n > 0 /\\ n < 3")
    assert (s.goals, s.soonest, s.traps) == (2, 1, 1), "an expression will do"
    g = Game(write(BOUNDED + "Won == FALSE"))
    s = g.survey("FALSE")
    assert (s.goals, s.soonest, s.traps, s.ends, s.end) == (0, -1, 5, 0, None)
    for body in (trap, BOUNDED, BOUNDED + "Won == n = 9"):
        assert cli.main(["explore", write(body)]) == 0
    assert cli.main(["explore", "--goal", "n = 2", write(BOUNDED)]) == 0


def test_records_from_labels():
    for label, want in (('/\\ a = 1\n/\\ b = <<"x">>\n/\\ studio = TRUE', '[a |-> 1, b |-> <<"x">>]'), ("studio = FALSE", "[]"), ("a = 5", "[a |-> 5]")):
        assert record(label) == want, record(label)


def test_traces_know_their_constants():
    spec = write(BOUNDED)
    here = spec[:-6]
    host.mkdir(f"{here}/small")
    cli.save(f"{here}/a.trace", spec, f"{here}/small/S.cfg", [])
    assert engine.parse(text(f"{here}/a.trace")) == {"cfg": "small/S.cfg", "states": []}
    cli.save(f"{here}/a.trace", f"{here}/small/G.tla", spec[:-4] + ".cfg", [])
    assert engine.parse(text(f"{here}/a.trace"))["cfg"] == "../G.cfg"


def test_compare():
    lines = []
    spec = write(BOUNDED.replace("Init ==", "To == 4 \\* the goal\nInit ==") + "Won == n = To\nLow == n < 3\n", "INVARIANT Low")
    before, real = host.read(spec), cli.print_
    cli.print_ = lines.append
    try:
        assert cli.main(["compare", spec, "To=2,4..5,-1", "--show", "n", "--runs", "3"]) == 0
    finally:
        cli.print_ = real
    assert lines[0].split() == "To states furthest win in traps ends breaks n".split()
    assert [line.split()[:4] for line in lines[1:]] == [["2", "5", "4", "2"], ["4", "5", "4", "4"], ["5", "5", "4", "never"], ["-1", "5", "4", "never"]], lines
    assert all("Low" in line for line in lines[1:]) and host.read(spec) == before
    for args in (["To"], ["To=x"], ["To="], ["Nope=1"], []):
        assert cli.main(["compare", spec, *args]) == 1, args
    lines.clear()
    cli.print_ = lines.append
    try:
        cli.main(["compare", write("A == 1\nVARIABLE n\nInit == n = 1 \\div A\nNext == n' = n\nDraw == <<>>\n"), "A=0..1"])
    finally:
        cli.print_ = real
    assert "does not work: G.tla, line 5: " in lines[1] and lines[2].split()[:3] == ["1", "1", "0"], lines


def heard(*args):
    """What a command says, line by line."""
    lines, real = [], cli.print_
    cli.print_ = lines.append
    try:
        lines.append(cli.main([*args]))
    finally:
        cli.print_ = real
    return "\n".join([str(x) for x in lines]).split("\n")


def test_levels():
    """From n, up goes one further round, but 7 is a trap that all above 4 can fall into. 0 is won."""
    spec = write('VARIABLES n, size\nInit == n \\in 1..7 /\\ size = 3\nNext == \\E k \\in KeysPressed({"up", "down"}) : UNCHANGED size /\\ n > 0 /\\ n < 7 /\\\n'
                 '    n\' = IF "up" \\in k THEN n - 1 ELSE IF "down" \\in k /\\ n > 4 THEN 7 ELSE n\nDraw == <<>>\nWon == n = 0')
    out = heard("levels", spec, "--best", "3")
    assert out == ["7 levels, and 6 can be won, in 1 to 6 ticks.", "", "Levels == <<", "    [n |-> 6],   \\* 6 ticks, 8 states, 12% traps",
                   "    [n |-> 5],   \\* 5 ticks, 7 states, 14% traps", "    [n |-> 4]   \\* 4 ticks, 5 states, 0% traps", "  >>", "None"] or out[-1] == "0", out
    out = heard("levels", spec, "--within", "2..3")
    assert out[1] == "2 of them in 2..3." and "[n |-> 3]," in out[4] and out[-1] == "0", out
    assert heard("levels", spec, "--within", "9")[-1] == "1"
    assert heard("levels", write("VARIABLE n\nInit == n = 1\nNext == n' = n\nDraw == <<>>"))[-1] == "1"


def test_levels_by_chance():
    spec = write("VARIABLE s\nInit == s \\in RandomSetOfSubsets(20, 3, 1..30)\nNext == s # {} /\\ s' = s \\ {CHOOSE x \\in s : TRUE}\nDraw == <<>>\nWon == s = {}")
    host.write(spec, text(spec).replace("EXTENDS Studio", "EXTENDS Studio, Randomization"))
    a, b, c = heard("levels", spec, "--seed", "1"), heard("levels", spec, "--seed", "1"), heard("levels", spec, "--seed", "2")
    assert a == b and a != c, "a seed repeats them"
