"""The recipes, the changes to each kind of game, and the example of prototyping: all of them play."""
import host
import library

from helpers import fails, place, write
from studio import cli, tune, harness
from studio.files import text
from studio.game import Game, RandomPlayer
from studio.rules import Nothing, Screen
from test_tutorial import definitions


def pieces(page):
    """[(the headings above it, text)] of the TLA+ in a page."""
    out, heads, inside = [], {}, None
    for line in text(page).split("\n"):
        if inside is not None:
            if line == "```":
                out.append((" / ".join(heads.values()), "\n".join(inside)))
                inside = None
            else:
                inside.append(line)
        elif line == "```tla":
            inside = []
        elif line.startswith("#"):
            level = line.index(" ")
            heads = {**{k: v for k, v in heads.items() if k < level}, level: line[level + 1:]}
    return out


def play(spec, ticks=150):
    """What anyone might do with it, drawn and heard. The states."""
    from studio.effects import Stage
    game, player, screen, seen = Game(spec, None, 1), RandomPlayer(1), Screen(Nothing()), []
    stage = Stage(game.window["width"], game.window["height"])
    for i in range(ticks):
        game.tick(**{**player(), "mouse": (i * 37 % 640, i * 23 % 480)})
        for cmd in stage.resolve(game.draw(), i * 16):
            screen.run(cmd)
        game.sound()
        seen.append(game.state)
    return seen


def changed(source, piece):
    """A module with the definitions of a piece in place of its own."""
    new = dict(definitions(piece))
    old = definitions(source)
    names = [n for n, _ in old]
    assert all(n in names for n in new), f"there is no {[n for n in new if n not in names]} to replace"
    head = source[:source.index(old[0][1])]
    return head + "\n".join([new.get(n, body) for n, body in old])


def test_every_recipe_plays():
    found = pieces("docs/recipes.md")
    assert len(found) >= 20, len(found)
    for name, body in found:
        try:
            states = play(write(body))
        except Exception as err:
            raise AssertionError(f"{name}: {err}") from None
        assert any(s != states[0] for s in states), f"{name}: nothing ever happens"


def test_every_kind_has_a_chapter_and_its_changes_play():
    found = pieces("docs/templates.md")
    chapters = text("docs/templates.md")
    for name, files in library.TEMPLATES.items():
        assert f"`tgstudio new --template {name.lower()}`" in chapters, name
        here = place()
        for f, source in files.items():
            host.write(f"{here}/{f}", source)
        spec = f"{here}/{name}.tla"
        play(spec)
        mine = [piece for heading, piece in found if f"--template {name.lower()}`" in chapters.partition(piece)[0].rpartition("\n## ")[2]]
        assert mine, f"{name} has no change to try"
        for piece in mine:
            host.write(spec, changed(files[f"{name}.tla"], piece))
            states = play(spec)
            assert any(s != states[0] for s in states), name


def test_every_kind_can_be_made_and_passes_its_tests():
    for name in library.TEMPLATES:
        here = f"{place()}/my-try"
        assert cli.main(["new", "--template", name.lower(), here]) == 0
        assert sorted(host.listdir(here))[0].startswith("Mytry."), host.listdir(here)
        assert f"MODULE {name}" not in text(f"{here}/Mytry.tla") and f"{name}.cfg" not in text(f"{here}/Mytry.test"), f"{name} is still called that"
        assert harness.run(f"{here}/Mytry.tla", say=lambda s: None) == 0, name
        assert cli.main(["check", f"{here}/Mytry.tla"]) == 0, name
    assert cli.main(["new", "--template", "opera", f"{place()}/x"]) == 1


def test_the_example_of_prototyping():
    first, second, turned = [p for _, p in pieces("docs/prototyping.md")]
    page = text("docs/prototyping.md")
    assert [n.name for n in tune.numbers(turned)] == ["Jump", "Speed", "tps"]
    lines, real = [], cli.print_
    cli.print_ = lines.append
    try:
        cli.main(["compare", "templates/Platformer.tla", "Jump=4", "Speed=1,2"])
    finally:
        cli.print_ = real
    assert len(lines) == 3 and all(line in page for line in lines), lines
    a = Game(write(first))
    s = a.survey("Won")
    assert f"{s.states} states, from {s.starts} start, the furthest {s.deepest} ticks away. {s.steps / s.states:.1f} ways on from each." in page, (s.states, s.deepest, s.steps / s.states)
    assert f"Won can be reached in {s.soonest} ticks." in page and (s.traps == 0) == ("there are no traps." in page), (s.soonest, s.traps)
    spec = write("")
    host.write(spec, changed("---- MODULE G ----\nEXTENDS Studio\n" + first + "\n====\n", second))
    b = Game(spec).survey("Won")
    assert f"{b.states} states, from 1 start, the furthest {b.deepest} ticks away. {b.steps / b.states:.1f} ways on from each." in page
    assert f"But from {b.traps} states ({100 * b.traps // b.states}%) there is no way to it any more." in page and b.soonest == s.soonest


def test_what_the_assistant_is_told():
    """The mistakes of tools/llms.py are mistakes, and what it says instead is right."""
    for wrong, right in (("1 + 5 % 2", "1 + (5 % 2)"), ("5 * 8 \\div 10", "(5 * 8) \\div 10"), ("UNION {{1}} \\ {1}", "(UNION {{1}}) \\ {1}"),
                         ("{1} \\cup {2} \\ {1}", "({1} \\cup {2}) \\ {1}"), ("TRUE /\\ TRUE \\/ FALSE", "TRUE /\\ (TRUE \\/ FALSE)")):
        fails("precedence conflict", lambda: Game(write(f"VARIABLE n\nInit == n = 0\nNext == n' = n\nDraw == <<>>\nA == {wrong}")))
        Game(write(f"VARIABLE n\nInit == n = 0\nNext == n' = n\nDraw == <<>>\nA == {right}"))
    g = Game(write("VARIABLE n\nInit == n = 0\nNext == n' = n\nDraw == <<>>"))
    assert g.model.eval(g.step, "<<(0 - 7) \\div 2, -7 \\div 2>>") == [-4, -3]
    told = text("docs/llms.txt")
    assert len(told) < 60000 and "](" not in told.replace("](_)", ""), len(told)
    for m in library.MODULES.values():
        for line in m.split("\n"):
            head, eq, _ = line.partition(" ==")
            if eq and head[:1].isalpha() and not head.startswith("LOCAL"):
                assert f"`{head.strip()}`" in told or f"{head.split('(')[0].strip()}" in told, head
    assert library.GUIDE == told
