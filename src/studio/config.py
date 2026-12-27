"""Read the parts of a TLC .cfg file that playing needs."""
import host

from .files import stem, text
from .values import StudioError, fmt

SECTIONS = {"CONSTANT": "constants", "CONSTANTS": "constants", "INVARIANT": "invariants",
            "INVARIANTS": "invariants", "INIT": "init", "NEXT": "next", "VIEW": "view", "CONSTRAINT": "constraints", "CONSTRAINTS": "constraints",
            **dict.fromkeys(["SPECIFICATION", "PROPERTY", "PROPERTIES",
                             "ACTION_CONSTRAINT", "ACTION_CONSTRAINTS", "SYMMETRY", "ALIAS",
                             "CHECK_DEADLOCK", "POSTCONDITION"], "ignored")}


class ModelValue(str):
    """A constant that is equal only to itself."""


def tokens(s, path):
    out, i = [], 0
    while i < len(s):
        c, j = s[i], i + 1
        if c.isspace():
            pass
        elif s.startswith("\\*", i):
            j = s.find("\n", i) % (len(s) + 1)
        elif s.startswith("(*", i) and "*)" in s[i:]:
            j = s.index("*)", i) + 2
        elif s.startswith("<-", i):
            out.append("<-")
            j = i + 2
        elif c in "={},":
            out.append(c)
        elif c == '"' and '"' in s[j:]:
            j = s.index('"', j) + 1
            out.append(s[i:j])
        elif c.isalnum() or c in "_-":
            while j < len(s) and (s[j].isalnum() or s[j] == "_"):
                j += 1
            out.append(s[i:j])
        else:
            raise StudioError(f"{path}:{s[:i].count(chr(10)) + 1}: unexpected {c!r}. Values here are numbers, strings, names and sets of them. "
                              "Define anything else in the spec, and name it here:  Level <- Small  or  VIEW Seen")
        i = j
    return out


def read(path):
    """{'constants': {name: value}, 'replace': {name: operator}, 'invariants', 'init', 'next'}"""
    cfg = {"constants": {}, "replace": {}, "invariants": [], "init": [], "next": [], "view": [], "constraints": [], "ignored": []}
    toks = tokens(text(path), path) if host.exists(path) else []
    toks.reverse()
    section = None
    while toks:
        t = toks.pop()
        if t in SECTIONS:
            section = SECTIONS[t]
        elif section == "constants":
            op = toks.pop() if toks else ""
            if op not in ("=", "<-") or not toks:
                raise StudioError(f"{path}: expected  {t} = value  or  {t} <- Operator")
            if op == "=":
                cfg["constants"][t] = literal(toks, path)
            else:
                cfg["replace"][t] = toks.pop()
        elif section:
            cfg[section].append(t)
        else:
            raise StudioError(f"{path}: expected a section such as CONSTANTS, found {t}")
    cfg["init"] = cfg["init"] or ["Init"]
    cfg["next"] = cfg["next"] or ["Next"]
    return cfg


def literal(toks, path):
    """A number, string, Boolean, model value, or a (frozen)set of them."""
    t = toks.pop() if toks else ""
    if t == "{":
        out = []
        while toks and toks[-1] != "}":
            out.append(literal(toks, path))
            if toks and toks[-1] == ",":
                toks.pop()
        if not toks:
            raise StudioError(f"{path}: a set is never closed")
        toks.pop()
        return frozenset(out)
    if t in ("TRUE", "FALSE"):
        return t == "TRUE"
    if t.lstrip("-").isdigit():
        return int(t)
    if t.startswith('"'):
        return t[1:-1]
    if t and t not in "=,}<-":
        return ModelValue(t)
    raise StudioError(f"{path}: expected a value, found {t or 'the end'}")


def played(spec):
    """The file that says the constants to play with."""
    play = stem(spec) + ".play.cfg"
    return play if host.exists(play) else stem(spec) + ".cfg"


def for_play(spec):
    """Game.play.cfg if there is one, else Game.cfg.

    The model you check is usually smaller than the game you play, so the two
    may give the constants different values. Invariants and the view are shared.
    """
    small, play = read(stem(spec) + ".cfg"), played(spec)
    if not play.endswith(".play.cfg"):
        return small
    cfg = read(play)
    cfg["invariants"] = cfg["invariants"] or small["invariants"]
    cfg["view"] = cfg["view"] or small["view"]
    return cfg


def for_browser(cfg):
    """What the browser's root module (web/spec.js) needs to know of a .cfg file."""
    def constant(v):
        if type(v) is frozenset:
            return "{" + ", ".join(sorted([constant(x) for x in v])) + "}"
        return str(v) if isinstance(v, ModelValue) else fmt(v)
    return {"constants": "\n".join([f"{k} = {constant(v)}" for k, v in cfg["constants"].items()]
                                   + [f"{k} <- {v}" for k, v in cfg["replace"].items()]),
            "invariants": cfg["invariants"], "init": cfg["init"][0], "next": cfg["next"][0], "view": (cfg["view"] or [""])[0],
            "constraints": cfg["constraints"]}
