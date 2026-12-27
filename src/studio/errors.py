"""Say what is wrong with a spec, and show where.

    E.tla, line 5: there is no operator called foo

      5 | Next == n' = foo(n)
                       ^^^

web/errors.js does the same in the browser, and tests/errors.json holds both to it.
"""

KINDS = {"StringValue": "a string", "IntValue": "an integer", "BoolValue": "TRUE or FALSE", "TupleValue": "a sequence",
         "RecordValue": "a record", "FcnRcdValue": "a function", "SetEnumValue": "a set", "IntervalValue": "a set",
         "ModelValue": "a model value"}
SIGNS = {"Plus": "+", "Minus": "-", "Times": "*", "Divide": "\\div", "Mod": "%", "LT": "<", "GT": ">", "LE": "<=",
         "GEQ": ">=", "DotDot": "..", "Neg": "-", "Expt": "^"}


def between(s, a, b):
    """What stands between a and b in s, or ""."""
    _, found, rest = s.partition(a)
    return rest.partition(b)[0] if found and b in rest else ""


def number(s):
    digits = ""
    for c in s:
        if not c.isdigit():
            break
        digits += c
    return int(digits or 0)


def place(line):
    """(module, line, column, end line, end column), where a line of a report is one, as `line 5, col 14 to line 5, col 16 of module E`."""
    head, of, module = line.strip().partition(" of module ")
    if of and head.startswith("line ") and " to line " in head:
        a, _, b = head.partition(" to line ")
        return (module.split()[0].rstrip(",."), number(a[5:]), number(a.partition("col ")[2]), number(b), number(b.partition("col ")[2]))
    return None


def simplify(text):
    """The message of a report, and the place in it."""
    lines, where = [], None
    if "module.TLCEval.tlcEval(" in text:   # which Model.eval puts around what it asks
        text = text.partition("following error:\n")[2] or text
    for line in text.split("\n"):
        at = place(line)
        where = where or at
        if at is None and line.strip() and line.strip() != "***Parse Error***":
            lines.append(line)
    s = "\n".join(lines)
    if s.startswith("Encountered ") or " at line " in s and s.rstrip().endswith(".tla"):   # a parse error
        head, _, tail = s.rpartition(" at line ")
        module = tail.rpartition("/")[2].removesuffix(".tla")
        n, col = number(tail), number(tail.partition("column ")[2])
        found, _, wanted = head[12:].partition(": ") if head.startswith("Encountered ") else ("", "", head)
        found = found.strip('"')
        where = (module, n, col, n, col + max(len(found), 1) - 1)
        if found:
            wanted = wanted.strip()
            s = f"{wanted if wanted.startswith('expected') else 'expected ' + wanted}, but found {found}"
        else:
            s = head[:1].lower() + head[1:]
    elif s.startswith("Unknown operator: "):
        s = "there is no operator called " + between(s, "`", "'")
    elif s.startswith("Could not find declaration or definition of symbol '/'"):
        s = "there is no / for numbers: they are whole, and \\div divides them"
    elif "overridden by the Java method" in s:
        name = between(s, "tlc2.module.", "(").partition(".")[2]
        given, wanted = [KINDS.get(between(s + " ", a, " ").strip().rpartition(".")[2], "something else") for a in ("Cannot cast ", " to ")]
        if " to tlc2" in s:
            wanted = KINDS.get(s.rpartition(" to ")[2].strip().rpartition(".")[2], "something else")
        s = (f"{SIGNS.get(name, name)} was given {given}, but needs {wanted}" if "Cannot cast" in s
             else f"{SIGNS.get(name, name)}: " + s.partition("following error:\n")[2])
    elif s.startswith("Attempted to compute the value of an expression of form\nCHOOSE"):
        s = "CHOOSE found nothing that satisfies its condition"
    elif "state is not completely specified" in s:
        name = between(s, "(variable ", " undefined")
        s = f"Init does not say what {name} is" if "initial" in s else f"Next does not say what becomes of {name}: give {name}' a value, or say UNCHANGED {name}"
    elif s.startswith("The first argument of Assert evaluated to FALSE"):
        s = s.partition("\n")[2].strip().strip('"')
    elif s.startswith("Attempted to "):
        s = "cannot " + s[13:]
    return s, where


def find(sources, word, start=False):
    """The place of a word in the modules, or None. With `start`, of the definition of an operator."""
    for path, text in sources.items():
        for n, line in enumerate(text.split("\n"), 1):
            at = line.find(word)
            if at >= 0 and (not start or at == 0 and line[len(word):].lstrip().startswith("==")):
                return path.rpartition("/")[2].removesuffix(".tla"), n, at + 1, n, at + len(word)
    return None


def too_early(name, at, sources):
    """What to do about an operator that is defined, but not before the place where it is used; or ""."""
    for path, text in sources.items():
        for n, line in enumerate(text.split("\n"), 1):
            head = line.partition("==")[0].strip()
            if path.rpartition("/")[2] == at[0] + ".tla" and "==" in line and line.startswith(name) and head.partition("(")[0].strip() == name:
                if n > at[1]:
                    return f" yet: it is defined further down, in line {n}"
                blanks = "(" + ", ".join(["_"] * len(between(head, "(", ")").split(","))) + ")" if "(" in head else ""
                return f" yet: if it is to use itself, write  RECURSIVE {name}{blanks}  before it"
    return ""


def one_key(s):
    """The key that is compared with a set of keys, or ""."""
    if s.startswith('cannot compare string "') and "with non-string:\n{" in s:
        return s.split('"')[1]
    if s.startswith("cannot check equality of the set {"):
        return between(s, 'with the value:\n"', '"')
    return ""


def explain(text, where, sources, keys=()):
    """The report `text` as a message that shows the place, which is `where` if the report has none.

    `sources` is the modules' text by path. Returns (message, place).
    """
    s, at = simplify(text)
    at = at or where
    if s.endswith("asks for a key that does not exist"):
        for source in sources.values():
            for part in source.split("Keys")[1:]:
                for k in between(part, "({", "})").split('"')[1::2]:
                    if k not in keys and part.startswith(("Down(", "Pressed(")):
                        s, at = f'there is no key called "{k}"', find(sources, f'"{k}"')
    elif s.startswith(("Init does", "Next does")):
        at = find(sources, s[:4], start=True)
    elif s.startswith(("<<", "not a frame")) and at is None:   # a command that a rule refuses
        s = s.partition(">>: ")[2] or s
        at = (find(sources, '"' + s.split('"')[1] + '"') if s.startswith('"') else None) or find(sources, "Draw", start=True)
    elif s.startswith("there is no operator called ") and at:
        s += too_early(s[28:], at, sources)
    elif one_key(s) in keys:
        s += f'\nKeysDown and KeysPressed give a set of keys. Ask  "{one_key(s)}" \\in keys'
    if at:
        for path, source in sources.items():
            name, lines = path.rpartition("/")[2], source.split("\n")
            if name == at[0] + ".tla" and 0 < at[1] <= len(lines):
                line = lines[at[1] - 1]
                end = at[4] if at[3] == at[1] else len(line)
                pad, width = len(str(at[1])), max(1, min(end, len(line)) - at[2] + 1)
                return (f"{name}, line {at[1]}: {s}\n\n  {at[1]} | {line}\n  {' ' * pad}   {' ' * (at[2] - 1)}{'^' * width}", at)
    return s, at
