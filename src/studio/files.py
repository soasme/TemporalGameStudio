"""Paths, and what is in the files of a game."""
import host

from .values import StudioError


def absolute(path):
    parts = []
    for p in (path if path.startswith("/") else host.cwd() + "/" + path).split("/"):
        if p == "..":
            parts = parts[:-1]
        elif p and p != ".":
            parts.append(p)
    return "/" + "/".join(parts)


def folder(path):
    return path.rpartition("/")[0] or ("/" if path.startswith("/") else ".")


def base(path):
    return path.rpartition("/")[2]


def stem(path):
    """The path without its extension."""
    head, dot, tail = path.rpartition(".")
    return head if dot and "/" not in tail else path


def text(path):
    if not host.exists(path):
        raise StudioError(f"no such file: {path}")
    try:
        return host.read(path).decode()
    except UnicodeDecodeError:
        raise StudioError(f"{path} is not a text file") from None


def extends(source):
    """The modules that a module EXTENDS."""
    lines = source.split("\n")
    for i, line in enumerate(lines):
        if line.strip().startswith("EXTENDS"):
            names = []
            for part in " ".join(lines[i:]).strip()[7:].split(","):
                words = part.split()
                if words:
                    names.append(words[0])
                if len(words) != 1:   # the next word is not a comma: the list has ended
                    break
            return names
    return []


def sources(spec):
    """The text of the spec and of every module beside it that it extends, by path."""
    out, todo = {}, [spec]
    while todo:
        path = todo.pop()
        if path not in out and host.exists(path):
            out[path] = text(path)
            todo += [f"{folder(path)}/{m}.tla" for m in extends(out[path])]
    return out


def defines(texts, name):
    """Does a module define the operator `name`, which takes no arguments?"""
    return any(line.startswith(name) and line[len(name):].lstrip().startswith("==")
               for t in texts for line in t.split("\n"))


def strings(source):
    """The string literals in a module, more or less: comments are not told apart."""
    return {part for line in source.split("\n") for part in line.split('"')[1::2]}


def letters(source):
    """The strings of one letter that are keys, not the squares of a level: asked for, as in KeysDown({"z"}), or
    looked for, as in "z" \\in taps."""
    out, parts = set(), source.split('"')
    for i in range(1, len(parts) - 1, 2):
        if len(parts[i]) == 1 and (parts[i + 1].lstrip().startswith("\\in ") or parts[i - 1].rstrip().endswith("=")):
            out.add(parts[i])
    for ask in ("KeysDown(", "KeysPressed("):
        for part in source.split(ask)[1:]:
            asked = part.partition(")")[0]
            out |= {x for x in asked.split('"')[1::2] if len(x) == 1}
            for name in "".join([c if c.isalnum() or c == "_" else " " for c in asked]).split():
                out |= named(source, name)
    return out


def named(source, name):
    """The letters among the strings and the fields of what is defined as this name: Keys == {"a", "d"}, or Way == [a |-> ..., d |-> ...]."""
    _, found, rest = ("\n" + source).partition(f"\n{name} ==")
    if not found:
        return set()
    lines = rest.split("\n")
    end = next((i for i, line in enumerate(lines) if i and line[:1] not in (" ", "]", "}")), len(lines))
    text = "\n".join(lines[:end])
    fields = [part.split("[")[-1].split(",")[-1].strip() for part in text.split("|->")[:-1]]
    return {x for x in [*text.split('"')[1::2], *fields] if len(x) == 1}


def keys_in(texts, keys):
    """Which of the keys the modules name, words before letters.

    A key is named by a string, or by a field, as in [left |-> <<-1, 0>>, ...] whose DOMAIN is the keys;
    the arrows also by Toward of Grid. A letter names much else, so see `letters`.
    """
    used = set()
    for t in texts:
        used |= {s for s in strings(t) if len(s) > 1} | letters(t)
        fields = [part.split("[")[-1].split(",")[-1].strip() for part in t.split("|->")[:-1]]
        used |= {f for f in fields if len(f) > 1}
        if "Toward" in t:
            used |= {"left", "right", "up", "down"}
    return [k for k in keys if k in used and len(k) > 1] + [k for k in keys if k in used and len(k) == 1]


def of_game(spec):
    """Everything a game is made of, by name: its modules, its .cfg files, and the pictures and sounds it names."""
    here, found, names = folder(spec), {}, set()
    for path, source in sources(spec).items():
        found[base(path)] = host.read(path)
        names |= strings(source)
    for f in [base(stem(spec)) + ext for ext in (".cfg", ".play.cfg")] + sorted(names):
        if "." in f and ".." not in f and not f.startswith("/") and host.exists(f"{here}/{f}"):
            found[f] = host.read(f"{here}/{f}")
    return found
