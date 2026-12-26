"""Read the parts of a TLC .cfg file that playing needs."""
import os
import re

from .values import StudioError

SECTIONS = {"CONSTANT": "constants", "CONSTANTS": "constants", "INVARIANT": "invariants",
            "INVARIANTS": "invariants", "INIT": "init", "NEXT": "next",
            **dict.fromkeys(["SPECIFICATION", "PROPERTY", "PROPERTIES", "CONSTRAINT", "CONSTRAINTS",
                             "ACTION_CONSTRAINT", "ACTION_CONSTRAINTS", "SYMMETRY", "VIEW", "ALIAS",
                             "CHECK_DEADLOCK", "POSTCONDITION"], "ignored")}
TOKEN = re.compile(r'\s+|\\\*[^\n]*|\(\*.*?\*\)|(<-|[={},]|-?\d+|"(?:\\.|[^"\\\n])*"|\w+)', re.S)


class ModelValue(str):
    """A constant that is equal only to itself."""


def tokens(text, path):
    i, out = 0, []
    while i < len(text):
        m = TOKEN.match(text, i)
        if not m:
            raise StudioError(f"{path}:{text.count(chr(10), 0, i) + 1}: unexpected {text[i]!r}")
        if m[1]:
            out.append(m[1])
        i = m.end()
    return out


def read(path):
    """{'constants': {name: value}, 'replace': {name: operator}, 'invariants', 'init', 'next'}"""
    cfg = {"constants": {}, "replace": {}, "invariants": [], "init": [], "next": [], "ignored": []}
    if os.path.exists(path):
        with open(path, encoding="utf-8") as f:
            toks = tokens(f.read(), path)
        section = None
        while toks:
            t = toks.pop(0)
            if t in SECTIONS:
                section = SECTIONS[t]
            elif section == "constants":
                op = toks.pop(0) if toks else ""
                if op not in ("=", "<-") or not toks:
                    raise StudioError(f"{path}: expected  {t} = value  or  {t} <- Operator")
                if op == "=":
                    cfg["constants"][t] = literal(toks, path)
                else:
                    cfg["replace"][t] = toks.pop(0)
            elif section:
                cfg[section].append(t)
            else:
                raise StudioError(f"{path}: expected a section such as CONSTANTS, found {t}")
    cfg["init"] = cfg["init"] or ["Init"]
    cfg["next"] = cfg["next"] or ["Next"]
    return cfg


def literal(toks, path):
    """A number, string, Boolean, model value, or a (frozen)set of them."""
    t = toks.pop(0)
    if t == "{":
        out = []
        while toks and toks[0] != "}":
            out.append(literal(toks, path))
            if toks and toks[0] == ",":
                toks.pop(0)
        if not toks:
            raise StudioError(f"{path}: a set is never closed")
        toks.pop(0)
        return frozenset(out)
    if t in ("TRUE", "FALSE"):
        return t == "TRUE"
    if re.fullmatch(r"-?\d+", t):
        return int(t)
    if t[0] == '"':
        return re.sub(r"\\(.)", r"\1", t[1:-1])
    if re.fullmatch(r"\w+", t):
        return ModelValue(t)
    raise StudioError(f"{path}: expected a value, found {t}")


def for_play(spec):
    """Game.play.cfg if there is one, else Game.cfg.

    The model you check is usually smaller than the game you play, so the two
    may give the constants different values. Invariants are shared.
    """
    base = os.path.splitext(spec)[0]
    small = read(base + ".cfg")
    if not os.path.exists(base + ".play.cfg"):
        return small
    cfg = read(base + ".play.cfg")
    cfg["invariants"] = cfg["invariants"] or small["invariants"]
    return cfg
