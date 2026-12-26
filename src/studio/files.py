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
    return host.read(path).decode()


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


def keys_in(texts, keys):
    """Which of the keys the modules name, words before letters.

    A key is named by a string, or by a field, as in [left |-> <<-1, 0>>, ...] whose DOMAIN is the keys;
    not a letter by a field, as x and y are fields of much else.
    """
    used = set()
    for t in texts:
        used |= strings(t)
        fields = [part.split("[")[-1].split(",")[-1].strip() for part in t.split("|->")[:-1]]
        used |= {f for f in fields if len(f) > 1}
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
