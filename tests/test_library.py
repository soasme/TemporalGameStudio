"""The TLA+ modules that a game can extend, and the pages made from them."""
import host

import llms
import reference
from helpers import fails, place, write
from studio import cli
from studio.files import text
from studio.game import Game


def test_every_example_in_the_reference_is_true():
    assert cli.main(["check", "docs/api/Examples.tla"]) == 0


def test_a_false_example_would_be_noticed():
    here = place()
    host.write(f"{here}/Examples.cfg", host.read("docs/api/Examples.cfg"))
    host.write(f"{here}/Examples.tla", text("docs/api/Examples.tla").replace("Min(3, 5) = 3", "Min(3, 5) = 5"))
    assert cli.main(["check", f"{here}/Examples.tla"]) != 0


def test_every_operator_is_described_and_shown():
    drawn, shown = reference.pictures(), reference.examples()
    for m in reference.MODULES:
        source = text(f"src/{m}.tla")
        known = [n for _, _, ops in reference.operators(source) for n, _, _ in ops]
        for line in source.split("\n"):
            head = line.partition("==")[0].partition("(")[0].strip()
            if "==" in line and head.isalnum() and head[0].isupper() and line[0] != " " and head != head.upper():
                assert head in known, f"{head} of {m}.tla has no comment before it"
        for n in known:
            timed = n in ("DrawFPS", "Camera2D", "Camera3D", "PlaySound", "PlayTone", "PlayToneEx", "SetSoundVolume", "SetSoundPitch", "SetSoundPan", "PlayMusicStream",
                               "SetMusicVolume", "PlayTune", "Smooth", "Animation", "Burst", "Shake", "Flash")
            assert timed or n in drawn or n in shown, f"{n} has neither a picture nor an example"


def test_the_pages_are_up_to_date():
    assert text("docs/reference.md") == reference.reference(), "run  make pictures"
    assert text("docs/commands.md") == reference.commands(), "run  make pictures"
    assert text("docs/llms.txt") == llms.llms(), "run  make pictures"


def test_nothing_moves_through_a_wall():
    """Every small rectangle, sent every way, among every two solids."""
    assert cli.main(["check", "tests/PhysicsTest.tla"]) == 0


def test_a_broken_physics_would_be_noticed():
    here = place()
    for f in ("PhysicsTest.tla", "PhysicsTest.cfg"):
        host.write(f"{here}/{f}", host.read(f"tests/{f}"))
    source = text("src/Physics.tla")
    for old, new in (("s.x >= rec.x + rec.width}}", "s.x > rec.x + rec.width}}"), ("above \\cup {rec.y + dy}", "{rec.y + dy}")):
        assert old in source
        host.write(f"{here}/Physics.tla", source.replace(old, new))
        assert cli.main(["check", f"{here}/PhysicsTest.tla"]) != 0, old


def test_modules_do_not_clash():
    """All of them at once, with the names that games often have."""
    spec = write("VARIABLE x\nInit == x = 0\nNext == x' = x\nDraw == <<>>\nMine == <<Cells(1, 1), OnFloor(Rectangle(0, 0, 1, 1), {})>>")
    host.write(spec, text(spec).replace("EXTENDS Studio", "EXTENDS Studio, Physics, Grid, Integers"))
    g = Game(spec)
    assert g.model.eval(g.step, "Mine") == [{"#set": [[1, 1]]}, False]
    fails("Nowhere", lambda: Game(write("").replace("G.tla", "G.tla")) if host.write(spec, text(spec).replace("Grid", "Nowhere")) else Game(spec))
