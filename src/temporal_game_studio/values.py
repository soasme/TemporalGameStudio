"""TLA+ values, as manyan writes them in JSON.

    integer, boolean, string    int, bool, str
    sequence / tuple            list
    record                      dict
    set                         {"#set": [...]}
    any other function          {"#map": [[key, value], ...]}
    anything else               {"#tla": text}, such as a model value
"""


class StudioError(Exception):
    """Something to tell the person at the keyboard, without a Python traceback."""


def items(v):
    """The values of a sequence, in order, or None if v is not one.

    `[i \\in 1..3 |-> e]` is a sequence too, though it is written as a #map.
    """
    if type(v) is list:
        return v
    if type(v) is dict and "#map" in v:
        d = {k: x for k, x in v["#map"] if type(k) is int}
        if len(d) == len(v["#map"]) and d.keys() == set(range(1, len(d) + 1)):
            return [d[i] for i in range(1, len(d) + 1)]
    return None


def fmt(v):
    """A value as TLA+ text."""
    if type(v) is bool:
        return "TRUE" if v else "FALSE"
    if type(v) is str:
        return '"' + v.replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n") + '"'
    seq = items(v)
    if seq is not None:
        return "<<" + ", ".join(map(fmt, seq)) + ">>"
    if type(v) is dict:
        if "#set" in v:
            return "{" + ", ".join(map(fmt, v["#set"])) + "}"
        if "#map" in v:
            return "(" + " @@ ".join(f"{fmt(k)} :> {fmt(x)}" for k, x in v["#map"]) + ")"
        if "#tla" in v:
            return v["#tla"]
        return "[" + ", ".join(f"{k} |-> {fmt(x)}" for k, x in v.items()) + "]"
    return str(v)


def show(state):
    """A state the way TLC prints one."""
    return "\n".join(f"/\\ {k} = {fmt(v)}" for k, v in state.items())


def flatten(frame):
    """The commands in a frame: a command, a sequence of frames, or a set of frames."""
    seq = items(frame)
    if seq is not None:
        if seq and type(seq[0]) is str:
            yield seq
        else:
            for x in seq:
                yield from flatten(x)
    elif type(frame) is dict and "#set" in frame:
        for x in frame["#set"]:
            yield from flatten(x)
    else:
        raise StudioError(f"not a frame: {fmt(frame)}")
