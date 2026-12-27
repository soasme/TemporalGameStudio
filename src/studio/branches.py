"""Which way each IF of a spec goes, when it is checked, or tested.

`IF c THEN` becomes `IF PlaySeen(7, (c)) THEN`, which notes that c was TRUE, or
FALSE, and gives it back. Everything keeps its column, as the lists of /\\ and
\\/ go by those, so what is put in stands on lines of its own.
"""
import engine as ir
import host

from .files import base, stem
from .values import StudioError

FIRST = 7800000   # the register of the first note
made = [0]


def tokens(source):
    """(offset, text) of what is not a comment or a string."""
    i, n = 0, len(source)
    while i < n:
        c = source[i]
        if source.startswith("\\*", i):
            i = source.find("\n", i) % (n + 1)
        elif source.startswith("(*", i):
            depth, i = 1, i + 2
            while i < n and depth:
                if source.startswith("(*", i):
                    depth, i = depth + 1, i + 2
                elif source.startswith("*)", i):
                    depth, i = depth - 1, i + 2
                else:
                    i += 1
        elif c == '"':
            i += 1
            while i < n and source[i] != '"':
                i += 2 if source[i] == "\\" else 1
            i += 1
        elif c.isalnum() or c == "_":
            j = i
            while j < n and (source[j].isalnum() or source[j] == "_"):
                j += 1
            yield i, source[i:j]
            i = j
        else:
            i += 1


def definitions(source):
    """[(name, start, end)] of what begins in the first column."""
    out, at = [], 0
    for line in source.split("\n"):
        if line[:1].isalpha():
            head = line.partition("==")[0].partition("(")[0].split()
            name = head[1] if head[0] in ("LOCAL", "RECURSIVE") and len(head) > 1 else head[0]
            if out:
                out[-1][2] = at
            out.append([name, at, len(source)])
        at += len(line) + 1
    return out


def reached(texts, names):
    """The definitions that these names lead to, of all the modules."""
    bodies = {}
    for source in texts:
        for name, a, b in definitions(source):
            bodies.setdefault(name, []).append({w for _, w in tokens(source[a:b])})
    seen, todo = set(), list(names)
    while todo:
        name = todo.pop()
        if name not in seen:
            seen.add(name)
            for words in bodies.get(name, []):
                todo += [w for w in words if w in bodies and w not in seen]
    return seen


class Probes:
    """A copy of a game in a folder of its own, that notes which way each IF goes. With `names`, only what those lead to."""

    def __init__(self, sources, cfgs, names=None, say=False):
        self.found = []       # (file, line, condition)
        made[0] += 1
        self.module, self.folder = f"PlayBranches{made[0]}", host.tempdir()
        wanted = reached(sources.values(), names) if names else None
        for path, source in sources.items():
            host.write(f"{self.folder}/{base(path)}", self.probed(base(path), source, wanted))
        for path in cfgs:
            if host.exists(path):
                host.write(f"{self.folder}/{base(path)}", host.read(path))
        self.files = [base(p) for p in [*sources, *cfgs]]
        # The checker says each once, and a model that is played keeps them to be asked.
        mark = f"TLCSet({FIRST} + k, TRUE)"
        if say:
            mark = f"IF TLCGet({FIRST} + k) THEN TRUE ELSE {mark} /\\ PrintT(<<\"PlaySeen\", k>>)"
        ir.provide(self.module, f"---- MODULE {self.module} ----\nEXTENDS TLC, Integers\nPlayMark(k) == {mark}\n"
                   "PlaySeen(i, c) == IF c THEN PlayMark(2 * i) ELSE ~PlayMark(2 * i + 1)\n"
                   + (f"ASSUME \\A k \\in 0..{2 * len(self.found) + 1} : TLCSet({FIRST} + k, FALSE)\n" if say else "") + "====\n")
        self.seen = set()     # 2i where condition i was TRUE, 2i + 1 where it was FALSE

    def probed(self, file, source, wanted):
        """The text of a module, with a probe in each IF."""
        spans = [(a, b) for name, a, b in definitions(source) if wanted is None or name in wanted]
        opened, edits = [], []
        extends = None
        for at, word in tokens(source):
            if word == "EXTENDS" and extends is None:
                extends = at + len(word)
            elif word == "IF":
                opened.append(at)
            elif word == "THEN" and opened:
                start = opened.pop() + 2
                if any(a <= start < b for a, b in spans):
                    edits.append((start, at))
        if extends is None:
            return source
        put = [(extends, f" {self.module},")]
        column = lambda at: at - (source.rfind("\n", 0, at) + 1)
        for start, end in sorted(edits):
            first = start + len(source[start:end]) - len(source[start:end].lstrip())
            i = len(self.found)
            self.found.append((file, source[:first].count("\n") + 1, " ".join(source[first:end].split())))
            put.append((start, f" PlaySeen({i}, (\n{' ' * column(first)}", first))
            put.append((end, f"\n{' ' * max(column(end) - 2, 0)}))"))
        out, at = [], 0
        # An outer condition may end where nothing inner does, so sorting by place is enough.
        for p in sorted(put, key=lambda p: p[0]):
            out += [source[at:p[0]], p[1]]
            at = p[2] if len(p) > 2 else p[0]
        return "".join(out + [source[at:]])

    def spec(self, path):
        return f"{self.folder}/{base(path)}"

    def heard(self, report):
        """Take the notes out of what the checker printed."""
        for part in report.split('<<"PlaySeen", ')[1:]:
            self.seen.add(int(part.partition(">>")[0]))

    def ask(self, evaluate):
        """Take the notes from a model that is loaded."""
        self.seen |= set(evaluate(f'{{k \\in 0..{2 * len(self.found) + 1} : ({FIRST} + k) \\in DOMAIN TLCGet("all")}}')["#set"])

    def one_way(self):
        """[(file, line, condition, what it never was)] of the IFs that only ever went one way; and how many were never come to."""
        out, never = [], 0
        for i, (file, line, code) in enumerate(self.found):
            yes, no = 2 * i in self.seen, 2 * i + 1 in self.seen
            if yes != no:
                out.append((file, line, code, "FALSE" if yes else "TRUE"))
            elif not yes:
                never += 1
        return out, never

    def close(self):
        for f in self.files:
            if host.exists(f"{self.folder}/{f}"):
                host.remove(f"{self.folder}/{f}")
        host.remove(self.folder)


def clipped(code, width=70):
    return code if len(code) <= width else code[:width - 4] + " ..."
