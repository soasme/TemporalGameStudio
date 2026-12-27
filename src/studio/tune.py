"""The numbers of a game that can be turned while it is played: web/tune.js does the same in the browser."""

SECTIONS = ("INIT", "NEXT", "VIEW", "INVARIANT", "INVARIANTS", "CONSTRAINT", "CONSTRAINTS", "SPECIFICATION", "PROPERTY", "PROPERTIES",
            "SYMMETRY", "ALIAS", "CHECK_DEADLOCK", "POSTCONDITION", "ACTION_CONSTRAINT", "ACTION_CONSTRAINTS")


def whole(s):
    """Is this text an integer?"""
    return s.removeprefix("-").isdigit()


def is_name(s):
    return bool(s) and s[0].isalpha() and all(c.isalnum() or c == "_" for c in s)


class Number:
    def __init__(self, name, value, at, end, about=""):
        self.name, self.value, self.at, self.end, self.about = name, value, at, end, about


def numbers(text):
    """The Numbers of a module: `Speed == 4` on a line of its own, and the tps of Window."""
    out, start, window = [], 0, False
    for line in text.split("\n"):
        name, eq, rest = line.partition("==")
        if eq and is_name(name.rstrip(" \t")):
            window = name.strip() == "Window"
            value, note, about = rest.partition("\\*")
            word = value.strip()
            if whole(word) and (note or value.strip(" \t") == word):
                at = start + len(name) + 2 + len(value) - len(value.lstrip())
                out.append(Number(name.strip(), int(word), at, at + len(word), about.strip()))
        if window and "tps" in line:
            at = line.index("tps") + 3
            value = line[at:].lstrip()
            if value.startswith("|->"):
                value = value[3:].lstrip()
                digits = value[:len(value) - len(value.lstrip("0123456789"))]
                if digits:
                    at = start + len(line) - len(value)
                    out.append(Number("tps", int(digits), at, at + len(digits), "ticks in a second"))
                    window = False
        start += len(line) + 1
    return sorted(out, key=lambda n: n.name == "tps")


def config_numbers(text):
    """The same, of the constants of a .cfg file."""
    out, start, inside = [], 0, False
    for line in text.split("\n"):
        code = line.partition("\\*")[0]
        i = 0
        words = []   # (word, where), and = is a word
        while i < len(code):
            j = i
            while j < len(code) and (code[j].isalnum() or code[j] in "_-"):
                j += 1
            if j == i:
                if not code[i].isspace():
                    words.append((code[i], start + i))
                j = i + 1
            else:
                words.append((code[i:j], start + i))
            i = j
        for k, (word, at) in enumerate(words):
            if word in ("CONSTANT", "CONSTANTS"):
                inside = True
            elif word in SECTIONS:
                inside = False
            elif inside and k >= 2 and words[k - 1][0] == "=" and whole(word) and is_name(words[k - 2][0]):
                out.append(Number(words[k - 2][0], int(word), at, at + len(word)))
        start += len(line) + 1
    return out


def limits(n):
    """How far a number can sensibly be turned."""
    return (min(3 * n, n - 5), 0) if n < 0 else (0, max(3 * n, n + 5))


def turned(text, number, value):
    return text[:number.at] + str(value) + text[number.end:]
