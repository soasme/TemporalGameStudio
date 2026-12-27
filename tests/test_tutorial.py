"""The tutorial works: do what it says, step by step."""
import host

from helpers import fails, place
from studio import cli, harness
from studio.files import text
from studio.game import Game, RandomPlayer


def blocks():
    """[(step, language, text)] of the code in the tutorial, in order."""
    out, step, inside = [], "", None
    for line in text("docs/tutorial.md").split("\n"):
        if inside is not None:
            if line == "```":
                out.append((step, kind, "\n".join(inside)))
                inside = None
            else:
                inside.append(line)
        elif line.startswith("```"):
            kind, inside = line[3:], []
        elif line.startswith("## "):
            step = line[3:]
    return out


def definitions(source):
    """[(name, text)] of a module, or of a piece of one."""
    out = []
    for line in source.split("\n"):
        if line[:1] not in ("", " ", "(", "\\"):
            name = line if line.startswith("====") else line.partition("==")[0].partition("(")[0].split()[0]
            out.append((name, line))
        elif out:
            out[-1] = (out[-1][0], out[-1][1] + "\n" + line)
    return out


def test_the_tutorial():
    here = place()
    spec, module, seen = f"{here}/Catch.tla", {}, 0
    for step, kind, source in blocks():
        if kind == "cfg":
            host.write(f"{here}/Catch.cfg", source)
            assert cli.main(["check", spec]) == 12, "there is a bug to be found"
            continue
        if kind == "test":
            host.write(f"{here}/Catch.test", source)
            assert harness.run(spec) == 0
            continue
        if kind != "tla":
            continue
        # What has a known name takes the place of the old; what is new goes before what follows it in the piece.
        piece = definitions(source)
        for i, (name, body) in enumerate(piece):
            if name not in module:
                after = next((n for n, _ in piece[i + 1:] if n in module), "====")
                at = list(module).index(after) if module and name != "====" and after in module else len(module)
                module = dict([*module.items()][:at] + [(name, body)] + [*module.items()][at:])
            module[name] = body
        host.write(spec, "\n\n".join(module.values()) + "\n")
        if "star" in module.get("VARIABLES", "") + source and "Fall" not in module:
            fails("Next does not say what becomes of", lambda: Game(spec).tick())
            continue
        game, player = Game(spec, None, 1), RandomPlayer(1)
        for _ in range(200):
            game.tick(**player())
            game.draw()
            game.sound()
        seen += 1
    assert seen >= 7
    assert cli.main(["check", spec]) == 0, "and it has been fixed"
    assert cli.main(["build", "--html", "-o", f"{here}/Catch.html", spec]) == 0
