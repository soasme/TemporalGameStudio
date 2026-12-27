"""Which way each IF goes: the probes change nothing but what they note."""
import engine

from helpers import COUNTER, GAMES, fails, write
from studio import cli, harness
from studio.branches import Probes, clipped, definitions, reached, tokens
from studio.files import sources, text
import host

BOUNDED = COUNTER.replace("n + 1 ELSE n", "(n + 1) % 5 ELSE n")


def test_tokens():
    source = 'IF "THEN \\" IF" \\* IF\n (* a (* THEN *) b *) x_1 THEN'
    assert [w for _, w in tokens(source)] == ["IF", "x_1", "THEN"]
    assert all(source[i:i + len(w)] == w for i, w in tokens(source))


def test_what_leads_where():
    source = "Init == A\nA == B(1)\nB(x) ==\n    x\nC == A\nLOCAL D == 1\nRECURSIVE E(_)\nE(x) == E(x)\n"
    assert [n for n, _, _ in definitions(source)] == ["Init", "A", "B", "C", "D", "E", "E"]
    assert reached([source], ["Init"]) == {"Init", "A", "B"} and reached([source], ["E"]) == {"E"}


def test_columns_are_kept():
    spec = write("""VARIABLE n
Init == n = 0
Next ==
    /\\ n' = IF /\\ n < 5
               /\\ n > -1
            THEN IF n = 2 THEN 4
                 ELSE n + 1
            ELSE 0
Draw == IF n = 1 THEN <<>> ELSE DrawFPS(1, 1)""")
    p = Probes(sources(spec), [])
    try:
        assert [(f, line, code) for f, line, code in p.found] == [("G.tla", 6, "/\\ n < 5 /\\ n > -1"), ("G.tla", 8, "n = 2"), ("G.tla", 11, "n = 1")]
        probed, was = text(p.spec(spec)).split("\n"), text(spec).split("\n")
        for part in ("/\\ n < 5", "/\\ n > -1", "THEN IF", "ELSE n + 1", "ELSE 0"):
            column = lambda lines: [x.index(part) for x in lines if part in x]
            assert column(probed) == column(was), part
    finally:
        p.close()
    assert not host.exists(p.spec(spec))


def test_the_same_states():
    """Every game has as many states with probes as without."""
    for name, states in (("Pong", 4900), ("Life", 1024), ("Tetris", 14331), ("Snake", 33667)):
        spec, cfg = f"examples/{name}.tla", f"examples/{name}.cfg"
        p = Probes(sources(spec), [], ["Init", "Next"], say=True)
        try:
            status, report = engine.report(p.spec(spec), cfg, 100)
            assert status == 0 and f" {states} distinct states found" in report, report[-300:]
            p.heard(report)
            assert p.one_way() == ([], 0), f"{name}: {p.one_way()}"
        finally:
            p.close()


def test_what_never_happens():
    spec = write(BOUNDED.replace("ELSE n", "ELSE IF n > 7 THEN IF n = 9 THEN 1 ELSE 2 ELSE n"))
    assert cli.branches(spec, spec[:-4] + ".cfg", 20) == ([("G.tla", 6, "n > 7", "TRUE")], 1)
    fine = write(BOUNDED)
    assert cli.branches(fine, fine[:-4] + ".cfg", 20) == ([], 0), "Sound has an IF too, but it is no part of the rules"
    endless = write(COUNTER)
    assert cli.branches(endless, endless[:-4] + ".cfg", 1) == (None, 0)
    broken = write(BOUNDED.replace("% 5", "% oops"))
    fails("there is no operator called oops", cli.branches, broken, broken[:-4] + ".cfg", 20)


def test_coverage_of_tests():
    spec, said = write(COUNTER), []
    host.write(spec[:-4] + ".test", "test a\n  hold up 2\n  press up\n  can n = 5\n  hold up\ntest b\n  press space")
    assert harness.run(spec, say=said.append, coverage=True) == 0
    assert '  6 of the 6 ways that the IFs of the spec can go (100%)' not in said, said
    assert '  5 of the 6 ways that the IFs of the spec can go (83%)' in said, said
    assert '    G.tla, line 6: IF "up" \\in k   was never FALSE' in said, said


def test_the_examples_tests_pass_and_cover_them():
    said = []
    failed = harness.run("examples", workers=host.cpus(), say=said.append, coverage=True)
    assert failed == 0, "\n".join(said)
    ways = [s for s in said if " ways that " in s]
    assert len(ways) == len(GAMES) and all("(100%)" in s for s in ways), [s for s in said if "never" in s]


def test_clipped():
    assert clipped("abc") == "abc" and clipped("x" * 80) == "x" * 66 + " ..."
