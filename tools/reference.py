"""docs/reference.md, from the modules in src/, docs/api/Examples.tla and docs/api/Pictures.tla; and docs/commands.md."""
from studio import cli, harness
from studio.files import text

MODULES = ("Studio", "Grid", "Physics", "Kit")
#: a heading for each section of a module, by how its comment begins
HEADINGS = {"Input.": "Input", "raylib's structures": "Structures and colours", "Drawing.": "Drawing", "In space.": "Drawing in space", "Sound.": "Sound", "Music.": "Music",
            "What is seen,": "Effects and animation", "raymath,": "Numbers and vectors", "Collisions.": "Collisions",
            "Cells, and": "Cells and levels", "Between cells": "Between cells and pixels", "Moving,": "Moving among solids",
            "Sums that": "Feel in whole numbers", "Pictures, written": "Pictures to begin with", "Scenery,": "Scenery and gauges"}


def operators(source):
    """[(heading, intro, [(name, signature, what it says)])] of a module, by its sections."""
    out = []
    for part in source.split("\n" + "-" * 77 + "\n")[1:]:
        lines, intro, ops, i = part.split("\n"), "", [], 0
        while i < len(lines):
            line = lines[i]
            if line.startswith("(*"):
                j = i
                while "*)" not in lines[j]:
                    j += 1
                said = "\n".join(lines[i:j + 1]).replace("(*", "  ").replace("*)", "  ")
                intro += "\n".join([x[3:].rstrip() for x in said.split("\n")]) + "\n\n"
                i = j
            elif line.startswith("\\* "):
                said = [line[3:]]
                while lines[i + 1].startswith("\\* ") or lines[i + 1].startswith("RECURSIVE"):
                    i += 1
                    if lines[i].startswith("\\* "):
                        said.append(lines[i][3:])
                head = lines[i + 1].partition("==")[0].strip()
                ops.append((head.partition("(")[0], head, " ".join(said)))
                i += 1
            i += 1
        heading = [h for start, h in HEADINGS.items() if intro.strip().startswith(start)]
        assert len(heading) == 1, intro
        out.append((heading[0], intro.strip(), ops))
    return out


def pictures():
    """name -> the TLA+ that draws its picture, of docs/api/Pictures.tla."""
    out, name = {}, None
    for line in text("docs/api/Pictures.tla").partition("Pictures == [\n")[2].partition("\n====")[0].split("\n"):
        head, arrow, rest = line.strip().partition(" |-> ")
        if line.startswith("    ") and line[4] != " " and arrow:
            name = head
            shift = 4 + len(head) + len(arrow)
            out[name] = rest
        else:
            out[name] += "\n" + line[shift:]
    return {k: v.rstrip("]").rstrip().rstrip(",") if v == list(out.values())[-1] else v.rstrip(",") for k, v in out.items()}


def examples():
    """operator -> [example], of docs/api/Examples.tla."""
    out = {}
    for line in text("docs/api/Examples.tla").split("\n"):
        if line.startswith("ASSUME "):
            said = line[7:]
            words = "".join([c if c.isalnum() or c == "_" else " " for c in said]).split()
            left, _, right = said.rpartition(" = ")
            shown = f"{left}   \\* {right}" if left and "\\in" not in left else said
            name = "MousePosition" if "MousePosition" in words else "Around" if "Around" in words else words[0]
            out.setdefault(name, []).append(shown)
    return out


def anchor(heading):
    return "".join([c for c in heading.lower().replace(" ", "-") if c.isalnum() or c == "-"])


def reference():
    drawn, shown = pictures(), examples()
    contents, body = [], []
    for m in MODULES:
        for heading, intro, ops in operators(text(f"src/{m}.tla")):
            if intro.startswith(heading + ". "):
                intro = intro[len(heading) + 2:]
            note = "" if m == "Studio" else f" ({m})"
            contents.append(f"- [{heading}](#{anchor(heading)}){note}: " + ", ".join([f"[{n}](#{n.lower()})" for n, _, _ in ops]))
            # What is further in is code, or a list.
            told, code = [], False
            for block in intro.split("\n\n"):
                deep = all(x.startswith("    ") for x in block.split("\n") if x)
                told.append("```tla\n" + "\n".join([x[4:] for x in block.split("\n")]) + "\n```" if deep else
                            "\n".join([x[2:] if x.startswith("  - ") else x for x in block.split("\n")]).replace(":\n- ", ":\n\n- ").replace(".\n- ", ".\n\n- ")
                            if "\n  - " in block else block)
            body.append(f"## {heading}\n\n" + (f"`EXTENDS Studio, {m}`\n\n" if m != "Studio" else "") + "\n\n".join(told).replace("<<", "&lt;&lt;") + "\n")
            if heading == "Structures and colours":
                body.append("| | | | | |\n|-|-|-|-|-|\n" + colours() + "\n")
            for n, signature, said in ops:
                body.append(f"### {n}\n\n```tla\n{signature}\n```\n\n{said.replace('<<', '&lt;&lt;')}\n")
                if n in drawn:
                    body.append(f"```tla\n{drawn[n]}\n```\n\n![{n}](api/{n}.png)\n")
                if n in shown:
                    body.append("```tla\n" + "\n".join(shown[n]) + "\n```\n")
    return ("<!-- Made by  make pictures  from src/*.tla and docs/api/. Do not edit it here. -->\n"
            "# Reference\n\nEverything a spec can use, besides what TLA+ has. The names are\n"
            "[raylib's](https://www.raylib.com/cheatsheet/cheatsheet.html), with its arguments in its order. TLA+ has integers\n"
            "only, so where raylib has a float, lengths are whole pixels, angles are whole\ndegrees, and scale, zoom, roundness and "
            "amount are in percent.\n\nThe pictures are drawn by the code beside them, and what is after `\\*` is checked, each time\nthe tests run.\n\n"
            + "\n".join(contents) + "\n\n" + "\n".join(body))


def colour_names():
    from studio.rules import PALETTE
    return list(PALETTE)


def colours():
    from studio.rules import PALETTE
    cells = [f"`{n}` " + ("(clear)" if n == "BLANK" else "#%02X%02X%02X" % c[:3]) for n, c in PALETTE.items()]
    return "\n".join(["| " + " | ".join(cells[i:i + 5] + [""] * (5 - len(cells[i:i + 5]))) + " |" for i in range(0, len(cells), 5)])


def commands():
    """docs/commands.md: what `tgstudio` can do."""
    out = ["<!-- Made by  make pictures  from src/studio/cli.py and harness.py. Do not edit it here. -->\n# Commands\n"]
    for name, (f, names, options) in cli.COMMANDS.items():
        out.append(f"## tgstudio {name}\n\n```sh\ntgstudio {name} " + " ".join([f"[{o}{' ' + cli.OPTIONS[o][0] if cli.OPTIONS[o][0] else ''}]" for o in options] + [n.upper() for n in names])
                   + f"\n```\n\n{f.__doc__[0].upper()}{f.__doc__[1:]}.\n")
        if options:
            out.append("| Option | |\n|-|-|\n" + "\n".join([f"| `{o}{' ' + cli.OPTIONS[o][0] if cli.OPTIONS[o][0] else ''}` | {cli.OPTIONS[o][1]} |" for o in options]) + "\n")
    out.append("## The words of a test\n\nSee [Testing](testing.md) for how they are used.\n\n| Step | |\n|-|-|\n" +
               "\n".join([f"| `{w}` | {f.__doc__.replace('|', 'or')} |" for w, f in harness.STEPS.items()]) + "\n")
    return "\n".join(out)
