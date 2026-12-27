"""recipes/*.md as games: each recipe is a heading, what it feels like, how it is made, and the inside of a module."""
import host
from studio.files import text


class Recipe:
    def __init__(self, chapter, name, lines):
        self.chapter, self.name = chapter, name
        self.slug = "-".join("".join([c.lower() if c.isalnum() else " " for c in name.replace("'", "")]).split())
        self.module = "".join([w[0].upper() + w[1:] for w in self.slug.split("-")])
        if self.module[0].isdigit():
            self.module = "R" + self.module
        at = lines.index("```tla")
        prose, self.body = "\n".join(lines[:at]).strip(), "\n".join(lines[at + 1:lines.index("```", at)])
        prose, _, also = prose.partition("\n\nAlso: ")
        self.also = also.rstrip(".")   # what others call it
        self.feel, _, self.how = prose.partition("\n\n")
        self.claims = [n for n in [line.partition(" ==")[0] for line in self.body.split("\n") if " ==" in line] if n.startswith(("Never", "Always"))]
        self.switch = "\nWith == 1" in "\n" + self.body
        window = "" if "\nWindow ==" in "\n" + self.body else f'\nWindow == [title |-> "{name}", width |-> 640, height |-> 360, tps |-> 60]'
        self.source = f"---- MODULE {self.module} ----\nEXTENDS Kit\n\n{self.body}{window}\n====\n"
        self.cfg = "INIT Init\nNEXT Next\n" + "".join([f"INVARIANT {c}\n" for c in self.claims]) + ("CONSTRAINT Small\n" if "\nSmall ==" in self.body else "")


class Chapter:
    def __init__(self, file):
        lines = text(f"recipes/{file}").split("\n")
        starts = [i for i, line in enumerate(lines) if line.startswith("## ")] + [len(lines)]
        self.file, self.name, self.say = file, lines[0][2:], "\n".join(lines[1:starts[0]]).strip()
        self.slug = "-".join(self.name.lower().replace(",", "").split())
        self.recipes = [Recipe(self, lines[a][3:].strip(), lines[a + 1:b]) for a, b in zip(starts, starts[1:])]


def chapters():
    return [Chapter(f) for f in sorted(host.listdir("recipes")) if f[0].isdigit()]
