"""TLA+ values, as the module `engine` gives them.

    integer, boolean, string    int, bool, str
    sequence / tuple            list
    record                      dict
    set                         {"#set": [...]}
    any other function          {"#map": [[key, value], ...]}, and in a state so is a sequence at times: see items
    anything else               {"#tla": text}, such as a model value
"""


class StudioError(Exception):
    """Something to tell the person at the keyboard, without a traceback."""

    def __init__(self, message, place=None):
        super().__init__(message)
        self.place = place   # in a spec: see errors.py


def items(v):
    """The values of a sequence, in order, or None if v is not one.

    `[i \\in 1..3 |-> e]` is a sequence too, though it is written as a #map.
    """
    if type(v) is list:
        return v
    if v == {}:   # a record without fields, which to TLA+ is the empty sequence
        return []
    if type(v) is dict and "#map" in v:
        d = {k: x for k, x in v["#map"] if type(k) is int}
        if len(d) == len(v["#map"]) and all(i in d for i in range(1, len(d) + 1)):
            return [d[i] for i in range(1, len(d) + 1)]
    return None


def quote(s):
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n").replace("\t", "\\t") + '"'


def fmt(v):
    """A value as TLA+ text."""
    if type(v) is bool:
        return "TRUE" if v else "FALSE"
    if type(v) is str:
        return quote(v)
    seq = items(v)
    if seq is not None:
        return "<<" + ", ".join([fmt(x) for x in seq]) + ">>"
    if type(v) is dict:
        if "#set" in v:
            return "{" + ", ".join([fmt(x) for x in v["#set"]]) + "}"
        if "#map" in v:
            return "(" + " @@ ".join([f"{fmt(k)} :> {fmt(x)}" for k, x in v["#map"]]) + ")"
        if "#tla" in v:
            return v["#tla"]
        return "[" + ", ".join([f"{k} |-> {fmt(x)}" for k, x in v.items()]) + "]"
    return str(v)


def same(v):
    """Text that is the same for equal values, whatever the order in which the fields of a record came."""
    seq = items(v)
    if seq is not None:
        return "<<" + ", ".join([same(x) for x in seq]) + ">>"
    if type(v) is dict and "#tla" not in v:
        if "#map" in v or "#set" in v:
            return "{" + ", ".join(sorted([same(x) for x in (v["#map"] if "#map" in v else v["#set"])])) + "}"
        return "[" + ", ".join(sorted([f"{k} |-> {same(x)}" for k, x in v.items()])) + "]"
    return fmt(v)


def show(state):
    """A state the way TLC prints one."""
    return "\n".join([f"/\\ {k} = {fmt(v)}" for k, v in state.items()])


def json(v):
    """A value as JSON, which engine.parse reads back."""
    if v is None:
        return "null"
    if type(v) is bool:
        return "true" if v else "false"
    if isinstance(v, str):
        return quote(v).replace("\r", "\\r")
    if type(v) in (list, tuple):
        return "[" + ",".join([json(x) for x in v]) + "]"
    if type(v) is dict:
        return "{" + ",".join([json(k) + ":" + json(x) for k, x in v.items()]) + "}"
    return str(v)


def command(seq):
    """A command, with the frames inside it, if it is one that holds some, as lists of commands."""
    if seq[0] == "Smooth" and len(seq) == 4 and type(seq[2]) is int:
        return [*seq[:3], flatten(seq[3])]
    if seq[0] == "Animation" and len(seq) == 3 and type(seq[1]) is int and items(seq[2]) is not None:
        return [*seq[:2], [flatten(f) for f in items(seq[2])]]
    if seq[0] in ("Smooth", "Animation"):
        raise StudioError(f"not a frame: {fmt(seq)}")
    return seq


def flatten(frame):
    """The commands in a frame: a command, a sequence of frames, or a set of frames."""
    out = []

    def go(f):
        seq = items(f)
        if seq is not None:
            if seq and type(seq[0]) is str:
                out.append(command(seq))
            else:
                for x in seq:
                    go(x)
        elif type(f) is dict and "#set" in f:
            for x in f["#set"]:
                go(x)
        else:
            raise StudioError(f"not a frame: {fmt(f)}")
    go(frame)
    return out
