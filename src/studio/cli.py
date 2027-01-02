"""tgstudio: make games by writing TLA+."""
import sys

import engine
import host
import library


from . import config, harness, tune
from .branches import Probes, clipped
from .effects import Stage
from .errors import explain
from .files import absolute, base, folder, keys_in, of_game, sources, stem, text
from .game import KEYS, Dice, Game, RandomPlayer
from .model import errors
from .rules import EFFECTS, Nothing, Screen, for_browser
from .values import StudioError, fmt, json, show

VERSION = "0.3.0"
print_ = print   # which a test can listen to

TEMPLATE = r'''------------------------------ MODULE {name} ------------------------------
EXTENDS Studio

CONSTANTS W, H          \* set in {name}.play.cfg (to play) and {name}.cfg (to check)

VARIABLES x, y

Size   == 32
Window == [title |-> "{name}", width |-> W, height |-> H]
Arrows == {{"left", "right", "up", "down"}}

Init ==
    /\ x = (W - Size) \div 2
    /\ y = (H - Size) \div 2

Axis(keys, neg, pos) ==
    (IF pos \in keys THEN 4 ELSE 0) - (IF neg \in keys THEN 4 ELSE 0)

Tick(keys) ==
    /\ x' = Clamp(x + Axis(keys, "left", "right"), 0, W - Size)
    /\ y' = Clamp(y + Axis(keys, "up", "down"), 0, H - Size)

Next == \E keys \in KeysDown(Arrows) : Tick(keys)

Draw == <<
    ClearBackground(RAYWHITE),
    DrawRectangle(x, y, Size, Size, MAROON),
    DrawText("arrow keys to move", 10, 10, 20, GRAY)
  >>

InBounds == x \in 0..(W - Size) /\ y \in 0..(H - Size)
=============================================================================
'''


def templates():
    """{name: what it is}, from the first comment of each template."""
    return {k.lower(): " ".join(files[f"{k}.tla"].partition("(*")[2].partition(".")[0].replace("*)", "").split()) for k, files in library.TEMPLATES.items()}


def started(template, name):
    """The files of a template, under a name of its own."""
    old = next((k for k in library.TEMPLATES if k.lower() == template.lower()), None)
    if not old:
        raise StudioError(f"there is no template {template}. The templates are:\n" + "\n".join([f"  {k:12}{what}" for k, what in templates().items()]))
    files = library.TEMPLATES[old]

    def renamed(text):
        for f in files:   # a test may name any cfg beside it, such as Board.bug.cfg
            text = text.replace(f, f.replace(old, name, 1))
        return text
    return {renamed(f): renamed(source.replace(f"MODULE {old} ", f"MODULE {name} ").replace(f'"{old}"', f'"{name}"'))
            for f, source in files.items()}


def new(a):
    """start a new game: a small one that works, from a template for each kind of game"""
    folder_ = a["path"].rstrip("/")
    if not folder_:
        raise StudioError("what is the game to be called? Say  tgstudio new mygame")
    word = "".join([c for c in base(absolute(folder_)) if c.isalnum() or c == "_"])
    name = word[:1].upper() + word[1:]
    if not name[:1].isalpha():
        raise StudioError("the game's name must start with a letter")
    if a["template"]:
        files = started(a["template"], name)
    else:
        files = {f"{name}.tla": TEMPLATE.format(name=name),
                 f"{name}.cfg": "\\* A small world for the model checker: tgstudio check\n"
                                "CONSTANTS\n    W = 64\n    H = 48\nINIT Init\nNEXT Next\nINVARIANT InBounds\n",
                 f"{name}.test": "\\* tgstudio test\ntest it moves\n    hold right 10\n    expect x = (W - Size) \\div 2 + 40\n\n"
                                 "test it stops at the edge\n    hold left+up 500\n    expect <<x, y>> = <<0, 0>>\n\n"
                                 "test it can get to every corner of a small world\n    config " + name + ".cfg\n    can x = W - Size /\\ y = H - Size\n\n"
                                 "test a monkey\n    play 300\n",
                 f"{name}.play.cfg": "\\* The world you play in: tgstudio run\nCONSTANTS\n    W = 640\n    H = 360\n"}
    for f in files:
        if host.exists(f"{folder_}/{f}"):
            raise StudioError(f"{folder_}/{f} already exists")
    host.mkdir(folder_)
    for f, source in files.items():
        host.write(f"{folder_}/{f}", source)
    print(f"created {folder_}/{name}.tla\n")
    spec = quoted(f"{folder_}/{name}.tla")
    print(f"  tgstudio run --watch {spec}\n  tgstudio check {spec}\n  tgstudio test {spec}\n  tgstudio build {spec}")


def quoted(path):
    """A path as a shell wants it."""
    return path if all(c.isalnum() or c in "/._-+~" for c in path) else "'" + path.replace("'", "'\\''") + "'"


def the_game(path):
    """The .tla file that is meant: by its name, with or without the .tla, or by a folder that has only one."""
    if host.exists(path):
        if path.endswith((".cfg", ".test")) and host.exists(stem(path) + ".tla"):
            raise StudioError(f"{path} is not a game. Its game is {stem(path)}.tla")
        if not path.endswith(".tla"):
            raise StudioError(f"{path} is not a game: a game is a .tla file")
        return path
    if path and host.exists(path + ".tla"):
        return path + ".tla"
    try:
        inside = sorted([f for f in host.listdir(path or "/nowhere/") if f.endswith(".tla")])
    except OSError:
        raise StudioError(f"no such file: {path or '(a name of no letters)'}") from None
    if len(inside) == 1:
        return f"{path.rstrip('/')}/{inside[0]}"
    raise StudioError(f"{path} is a folder, " + (f"with these games: {', '.join(inside)}. Say which" if inside else "and has no .tla file in it"))


def checked(a):
    """The .cfg file to check with: the one that is asked for, or Game.cfg, or what is played with if there is no other.
    It need not exist: then it is as if it were empty."""
    if a["cfg"]:
        if not host.exists(a["cfg"]):
            raise StudioError(f"no such file: {a['cfg']}")
        return a["cfg"]
    cfg = stem(a["game"]) + ".cfg"
    return cfg if host.exists(cfg) else config.played(a["game"])


def kept(store):
    """What a game kept the last time, or {}."""
    try:
        return engine.parse(text(store)) if store and host.exists(store) else {}
    except (StudioError, OSError, ValueError):
        return {}


def run(a):
    """play a game"""
    from .window import Window
    store = store_of(stem(base(a["game"])))
    game = Game(a["game"], a["cfg"], a["seed"], kept(store))
    if a["tps"]:
        game.tps = game.window["tps"] = a["tps"]
    states = [] if a["record"] else None
    Window(game, store).play(watch=a["watch"], record=states, tuning=True)
    if a["record"]:
        save(a["record"], a["game"], a["cfg"], states)
        print(f"recorded {len(states)} states; watch them with  tgstudio replay {quoted(a['game'])} {quoted(a['record'])}")


def sim(a):
    """play randomly without a window, checking the invariants"""
    # Draw is evaluated too, so its mistakes show up.
    seed, ticks, runs = a["seed"] or 0, a["ticks"] or 1000, a["runs"] or 10
    game, player, screen = Game(a["game"], a["cfg"], seed), RandomPlayer(seed), Screen(Nothing(), folder(a["game"]))
    for n in range(runs):
        stage = Stage(game.window["width"], game.window["height"])
        if n:
            game.start()
        for i in range(ticks + 1):
            for cmd in stage.resolve(game.draw(), i * 20):
                try:
                    screen.run(cmd)
                except StudioError as err:
                    raise StudioError(explain(str(err), None, sources(game.model.spec))[0]) from None
            screen.music(game.music())
            if game.violated:
                print(f"Violated at tick {i} of run {n + 1}: {', '.join(game.violated)}\n{show(game.state)}")
                return 1
            if i < ticks and game.tick(**player()):
                for cmd in game.sound():
                    if cmd[0] in EFFECTS:
                        stage.add(cmd, i * 20)
                    else:
                        screen.run(cmd)
    print(f"ok: {runs} run(s) of {ticks} ticks, invariants: {', '.join(game.model.cfg['invariants']) or 'none'}")


def check(a):
    """check every possible play"""
    cfg = checked(a)
    if not host.exists(cfg):
        print(f"There is no {cfg} to name an invariant, so this only looks for a state in which the rules fail.")
    complete = whole(cfg)
    status, states, _ = engine.check(a["game"], complete, a["workers"] or host.cpus())
    if complete != cfg:
        host.remove(complete)
        host.remove(folder(complete))
    if status >= 150:   # it did not load: say why as the other commands do
        try:
            Game(a["game"], cfg if host.exists(cfg) else None)
        except StudioError as err:
            print_(f"\n{err}")
    if states:
        trace = stem(cfg) + ".trace"
        save(trace, a["game"], cfg, states)
        print(f"\nsaved these {len(states)} states; watch them with  tgstudio replay {quoted(a['game'])} {quoted(trace)}")
        if a["replay"]:
            show_trace(a["game"], cfg, states, a["tps"])
    return status


def test(a):
    """run the tests of a game, or of all in a folder"""
    return 1 if harness.run(a["game"], a["only"], a["seconds"] or 60, a["workers"] or host.cpus(), a["update"], coverage=a["coverage"]) else 0


def whole(cfg):
    """The .cfg file, or a copy that names Init and Next where it leaves them out, as it may."""
    source = text(cfg) if host.exists(cfg) else ""
    if "INIT" in config.tokens(source, cfg) or "SPECIFICATION" in config.tokens(source, cfg):
        return cfg
    copy = f"{host.tempdir()}/{base(cfg)}"
    host.write(copy, source + "\nINIT Init\nNEXT Next\n")
    return copy


def solve(a):
    """find the shortest play that makes the spec's Won true"""
    cfg = None if a["play"] and not a["cfg"] else checked(a)
    game = Game(a["game"], cfg if cfg and host.exists(cfg) else None)
    if a["each"]:
        return solve_each(game, a["seconds"] or 0, a["workers"] or host.cpus())
    print("looking for a win...")
    clock = host.clock()
    states = game.solve(seconds=a["seconds"] or 0, workers=a["workers"] or host.cpus())
    if not states:
        print("There is no way to win.")
        return 1
    moves = game.moves(states)
    print(f"Won in {len(states) - 1} steps, found in {host.clock() - clock:.1f} seconds"
          + (" (? is where the dice must be kind)" if any("?" in m for m in moves) else "") + ":\n  " + " ".join(moves))
    path = (stem(cfg or a["game"]) + ".win").replace(".win.win", ".win") + ".trace"
    save(path, a["game"], cfg, states)
    print(f"watch it with  tgstudio replay {quoted(a['game'])} {quoted(path)}")
    if a["replay"]:
        show_trace(a["game"], cfg, states, a["tps"])


def explore(a):
    """say what is in a game: how large it is, where a player can get stuck, and what never happens"""
    cfg, seconds = checked(a), a["seconds"] or 0
    game = Game(a["game"], cfg if host.exists(cfg) else None)
    goal = a["goal"] or ("Won" if game.model.defines("Won") else "FALSE")
    clock = host.clock()
    print("looking at every state...")
    s = game.survey(goal, seconds, a["workers"] or host.cpus())
    if s is None:
        print(f"There are too many states to see in {seconds} seconds. Make the world in {cfg} smaller.")
        return 1

    def way(states):
        moves = game.moves(states)
        print("    " + (" ".join(moves[:80]) + (" ..." if len(moves) > 80 else "") or "at the start") + "\n"
              + "\n".join(["    " + line for line in show(states[-1]).split("\n")]))
    cut = "" if not game.model.cfg["constraints"] else f" (or the {' and '.join(game.model.cfg['constraints'])} of {base(cfg)} leaves them out)"
    print(f"{s.states:,} states, from {s.starts} {'start' if s.starts == 1 else 'starts'}, the furthest {s.deepest} ticks away. "
          f"{s.steps / max(s.states, 1):.1f} ways on from each. ({host.clock() - clock:.1f} s)")
    if goal != "FALSE":
        if not s.goals:
            print(f"\n{goal} can never be reached.")
        else:
            print(f"\n{goal} can be reached in {s.soonest} ticks.")
            if s.traps:
                print(f"But from {s.traps:,} states ({max(100 * s.traps // s.states, 1)}%) there is no way to it any more{cut}. "
                      f"The soonest of these traps, after {len(s.trap) - 1} ticks:")
                way(s.trap)
            else:
                print("And from everywhere there is still a way to it: there are no traps.")
    if s.ends:
        print(f"\nIn {s.ends:,} states nothing can happen any more{cut}. The soonest, after {len(s.end) - 1} ticks:")
        way(s.end)
    print_branches(*branches(a["game"], cfg, seconds or 120))


def branches(spec, cfg, seconds):
    """The IFs of the rules that go one way in every play, and how many are never come to; (None, 0) if time ran out."""
    complete = whole(cfg)
    c = config.read(cfg)
    probes = Probes(sources(spec), [], [c["init"][0], c["next"][0]], say=True)
    try:
        status, report = engine.report(probes.spec(spec), complete, seconds)
        if status in (124, 125):
            return None, 0
        if status:
            raise StudioError(explain(errors(report), None, sources(spec))[0])
        probes.heard(report)
        return probes.one_way()
    finally:
        probes.close()
        if complete != cfg:
            host.remove(complete)
            host.remove(folder(complete))


def print_branches(found, never, whose="any play"):
    if found is None:
        print("\nThere was no time to see which rules are never used.")
    elif found or never:
        print(f"\nWhat never happens in {whose}:")
        for file, line, code, value in found:
            print(f"    {file}, line {line}: IF {clipped(code)}   is never {value}")
        if never:
            print(f"    and {never} more, that are never come to")
    else:
        print(f"\nEvery IF of the rules goes both ways in {whose}.")


def compare(a):
    """try a game with other numbers, such as  Jump=1..4 Gap=2,3  and say what each would be like"""
    spec, seconds, workers = a["game"], a["seconds"] or 60, a["workers"] or host.cpus()
    cfg = a["cfg"] or stem(spec) + ".cfg"
    texts = [text(spec), text(cfg) if host.exists(cfg) else ""]
    known = [(0, n) for n in tune.numbers(texts[0])] + [(1, n) for n in tune.config_numbers(texts[1])]
    ways = []
    for change in a["changes"]:
        name, eq, values = change.partition("=")
        found = [k for k in known if k[1].name == name]
        if not found:
            raise StudioError(f"{base(spec)} and {base(cfg)} have no number {name}. They have: {', '.join([n.name for _, n in known]) or 'none'}")
        if not numbers(values):
            raise StudioError(f"{change}? Say  {name}=1..4  or  {name}=2,3,5")
        ways.append((found[0], numbers(values)))
    game = Game(spec, cfg if host.exists(cfg) else None)
    wins, invariants, show_ = game.model.defines("Won"), game.model.cfg["invariants"], a["show"]
    head = [n.name for (_, n), _ in ways] + ["states", "furthest"] + (["win in", "traps"] if wins else []) + ["ends"] + (["breaks"] if invariants else []) + ([show_] if show_ else [])
    rows, here = [head], host.tempdir()
    for values in product([v for _, v in ways]):
        new = list(texts)
        for (file, n), v in sorted([(w, v) for (w, _), v in zip(ways, values)], key=lambda x: -x[0][1].at):
            new[file] = tune.turned(new[file], n, v)
        for path, source in sources(spec).items():
            host.write(f"{here}/{base(path)}", source)
        host.write(f"{here}/{base(spec)}", new[0])
        host.write(f"{here}/{stem(base(spec))}.cfg", new[1])
        rows.append([str(v) for v in values] + judge(f"{here}/{base(spec)}", wins, invariants, show_, a, seconds, workers))
        show_row(rows, len(rows) - 1)
    for f in host.listdir(here):
        host.remove(f"{here}/{f}")
    host.remove(here)


def guide(a):
    """print all that is to be known to write a game, for an assistant to read"""
    print(library.GUIDE)


def levels(a):
    """search all that Init allows for the levels that take longest to win, or as long as you say"""
    cfg, seconds = checked(a), a["seconds"] or 0
    game = Game(a["game"], cfg if host.exists(cfg) else None)
    if not a["goal"] and not game.model.defines("Won"):
        raise StudioError(f"{game.model.name} does not say what winning is: define  Won == ...")
    low, high = 0, 1 << 30
    if a["within"]:
        ticks = numbers(a["within"])
        if not ticks:
            raise StudioError(f"--within {a['within']}? Say  --within 8..12")
        low, high = min(ticks), max(ticks)
    found = game.levels(a["goal"] or "Won", seconds, a["workers"] or host.cpus(), a["seed"] or 0)
    if found is None:
        print(f"There are too many states to see in {seconds} seconds. Let Init allow fewer levels, or smaller ones.")
        return 1
    won = [x for x in found if x[1] >= 0]
    print_(f"{len(found):,} levels, and {len(won):,} can be won" + (f", in {min([x[1] for x in won])} to {max([x[1] for x in won])} ticks." if won else "."))
    fit = sorted([x for x in won if low <= x[1] <= high], key=lambda x: (-x[1], -x[3] * 1000 // x[2]))
    if a["within"]:
        print_(f"{len(fit):,} of them in {a['within']}.")
    if not fit:
        return 1
    first = found[0][0]
    differ = [k for k in first if any(s[k] != first[k] for s, *_ in found)] or list(first)
    print_("\nLevels == <<")
    best = fit[:a["best"] or 5]
    for i, (state, ticks, states, traps) in enumerate(best):
        print_("    [" + ", ".join([f"{k} |-> {fmt(state[k])}" for k in differ]) + "]" + ("," if i < len(best) - 1 else "")
               + f"   \\* {ticks} ticks, {states:,} states, {100 * traps // states}% traps")
    print_("  >>")


def numbers(values):
    """The numbers that  1..4  or  2,3,5  says; [] if it says none."""
    out = []
    for part in values.split(","):
        a, dots, b = part.partition("..")
        if not tune.whole(a) or (dots and not tune.whole(b)):
            return []
        out += range(int(a), int(b) + 1) if dots else [int(a)]
    return out


def product(lists):
    out = [[]]
    for values in lists:
        out = [way + [v] for way in out for v in values]
    return out


def show_row(rows, i):
    """A row of the table, as wide as the longest of what can come."""
    wide = [max(len(h), 9 if k and h in ("states", "breaks") else 5) for k, h in enumerate(rows[0])]
    if i == 1:
        print_("  ".join([h.rjust(w) for h, w in zip(rows[0], wide)]))
    print_("  ".join([c.rjust(w) for c, w in zip(rows[i], wide)]) + ("  " + rows[i][len(wide)] if len(rows[i]) > len(wide) else ""))


def judge(spec, wins, invariants, expr, a, seconds, workers):
    """The columns of compare for one game."""
    cfg = stem(spec) + ".cfg"
    blank = ["-"] * (3 + 2 * wins + bool(invariants) + bool(expr))
    try:
        game = Game(spec, cfg)
        s = game.survey("Won" if wins else "FALSE", seconds, workers)
        if s is None:
            out = blank[:3 + 2 * wins]
            out[0] = "too many"
        else:
            out = [f"{s.states:,}", str(s.deepest)] + ([str(s.soonest) if s.goals else "never", f"{100 * s.traps // s.states}%"] if wins else []) + [f"{s.ends:,}"]
        if invariants:
            complete = whole(cfg)
            status, report = engine.report(spec, complete, seconds)
            if complete != cfg:
                host.remove(complete)
                host.remove(folder(complete))
            said = report.partition("Invariant ")[2].partition(" is violated")[0] if status == 12 else ""
            out.append(said or ("-" if status == 0 else "?"))
        if expr:
            out.append(average(game, expr, a["runs"] or 20, a["ticks"] or 200, a["seed"] or 1))
        return out
    except StudioError as err:
        return blank + ["does not work: " + str(err).split("\n")[0]]


def average(game, expr, runs, ticks, seed):
    """What the expression is on average after some random plays."""
    total, game.dice, player = 0, Dice(seed), RandomPlayer(seed)
    for _ in range(runs):
        game.start()
        for _ in range(ticks):
            game.tick(**player())
        v = game.model.eval(game.step, expr)
        if type(v) not in (int, bool):
            raise StudioError(f"--show needs a number, or TRUE or FALSE, not {fmt(v)}")
        total += int(v)
    tenths = (10 * total + runs // 2) // runs
    return f"{tenths // 10}.{tenths % 10}"


def solve_each(game, seconds, workers):
    """Can every start be won? Says how, one line for each; the levels of a game are its starts."""
    starts, lost, unknown = game.starts(), 0, 0
    differ = [k for k in starts[0] if any(s[k] != starts[0][k] for s in starts)]
    tellers = [k for k in differ if len({fmt(s[k]) for s in starts}) == len(starts)][:1] or differ   # one is enough
    for state in starts:
        game.jump(state)
        try:
            states = game.solve(seconds, workers, here=True)
        except StudioError as err:
            if "seconds" not in str(err):
                raise
            states = None
        lost += states == []
        unknown += states is None
        print(", ".join([f"{k} = {fmt(state[k])}" for k in tellers] or ["the start"]) + ": "
              + (f"won in {len(states) - 1} steps" if states else "CANNOT BE WON" if states == [] else f"not found in {seconds} seconds"))
    print(f"{len(starts)} starts: {len(starts) - lost - unknown} can be won, {lost} cannot"
          + (f", {unknown} not known" if unknown else ""))
    return 1 if lost or unknown else 0


def replay(a):
    """watch a trace that check or run --record saved"""
    source = text(a["trace"])
    try:
        trace = engine.parse(source)
        if type(trace) is not dict or not trace["states"]:
            raise ValueError
    except (ValueError, KeyError):
        raise StudioError(f"{a['trace']} is not a play: those are what check, solve and run --record save") from None
    # Draw a trace with the constants it was made with.
    cfg = trace.get("cfg") and f"{folder(absolute(a['game']))}/{trace['cfg']}"
    show_trace(a["game"], a["cfg"] or cfg, trace["states"], a["tps"])


def show_trace(spec, cfg, states, tps):
    from .window import Window
    Window(Game(spec, cfg)).replay(states, tps or 8)


def save(path, spec, cfg, states):
    """Write a trace, noting which .cfg it was made with (None: the one for playing), relative to the spec."""
    if cfg:
        here, there = folder(absolute(spec)).split("/"), absolute(cfg).split("/")
        while here and there[0] == here[0]:
            here, there = here[1:], there[1:]
        cfg = "/".join([".."] * len(here) + there)
    host.write(path, json({"cfg": cfg, "states": states}))


# --- building

def build(a):
    """make a program, or with --html one web page, that is the game"""
    spec = a["game"]
    game = Game(spec)   # a game that does not load is not worth building
    name = game.model.name
    out = a["output"] or (name + ".html" if a["html"] else name.lower())
    if host.exists(out) and absolute(out) in (absolute(spec), folder(absolute(spec))):
        raise StudioError(f"{out} is in the way; choose another name with -o")
    if a["html"]:
        host.write(out, page(game))
        print(f"built {out}, a web page with nothing else to it: open it, or put it on any web site")
    else:
        host.pack(out, archive(of_game(absolute(spec)), name))
        print(f"built {out}, a program with nothing else to it")


def archive(files, name):
    """The files in one bytes: a line with a name and a size, then the bytes, and so on."""
    out = f"{name}\n".encode()
    for f, data in files.items():
        out += f"{f} {len(data)}\n".encode() + data
    return out


def unpack(data):
    end = data.index(b"\n")
    name, at, files = data[:end].decode(), end + 1, {}
    while at < len(data):
        end = data.index(b"\n", at)
        f, _, size = data[at:end].decode().rpartition(" ")
        files[f] = data[end + 1:end + 1 + int(size)]
        at = end + 1 + int(size)
    return name, files


def store_of(name):
    """Where a game keeps what Kept names, from one time to the next."""
    return f"{host.data()}/{name}.json" if host.data() else None


def play_packed(data):
    """Play the game that is packed into this program."""
    name, files = unpack(data)
    store = store_of(name)
    here = host.tempdir()
    try:
        for f, content in files.items():
            if "/" in f:
                host.mkdir(folder(f"{here}/{f}"))
            host.write(f"{here}/{f}", content)
        from .window import Window
        Window(Game(f"{here}/{name}.tla", kept=kept(store)), store).play()
    finally:
        for f in files:
            host.remove(f"{here}/{f}")
        for d in sorted({folder(f) for f in files if "/" in f}, reverse=True):
            host.remove(f"{here}/{d}")
        host.remove(here)


def for_page(game, spec, window):
    """What web/play.js and web/player.js need to know of a game."""
    files, assets = dict(library.MODULES), {}
    for f, data in of_game(spec).items():
        if f.endswith((".tla", ".cfg")):
            files[f] = data.decode()
        else:
            assets[f] = base64(data)
    return {"name": game.model.name, "files": files, "assets": assets, "window": window, "keyNames": KEYS,
            "model": config.for_browser(game.model.cfg)}


def page(game):
    import player   # a large module, so only now
    data = for_page(game, game.model.spec, game.window)
    data["screen"] = for_browser()
    # The keys it names become buttons on a touch screen.
    names = keys_in([t for f, t in data["files"].items() if f.endswith(".tla") and f not in library.MODULES], KEYS)
    data["pointer"] = any(k.startswith("mouse") for k in names)
    data["touch"] = [k for k in names if not k.startswith("mouse")]
    title = str(game.window["title"]).replace("&", "&amp;").replace("<", "&lt;")
    return player.PAGE.replace("{{title}}", title, 1).replace("{{game}}", json(data).replace("</", "<\\/"), 1)


def base64(data):
    digits = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
    out = []
    for i in range(0, len(data), 3):
        three = data[i:i + 3]
        n = int.from_bytes(three + bytes(3 - len(three)), "big")
        out.append((digits[n >> 18] + digits[n >> 12 & 63] + digits[n >> 6 & 63] + digits[n & 63])[:len(three) + 1])
    return "".join(out) + "=" * (-len(data) % 3)


# --- the command line

OPTIONS = {   # name -> (kind, help)
    "--cfg": ("FILE", "use this .cfg file"), "--watch": ("", "reload when the spec changes, keeping the state"),
    "--record": ("FILE", "save every state as a trace"), "--seed": ("N", "make the dice repeatable"),
    "--tps": ("N", "ticks per second"), "--ticks": ("N", "ticks in a run (1000)"), "--runs": ("N", "runs (10)"),
    "--workers": ("N", "processes that check (one per core)"),
    "--only": ("TEXT", "the tests with this in their name"), "--update": ("", "write the snapshots anew"),
    "--goal": ("EXPR", "what to reach, instead of Won"),
    "--coverage": ("", "say which IFs of the spec the tests take only one way"),
    "--template": ("NAME", "what to begin from: board, cards, defence, maze, platformer, puzzle, runner, shooter, space, stealth or story"),
    "--within": ("A..B", "only levels whose shortest win takes this many ticks"), "--best": ("N", "how many to show (5)"),
    "--show": ("EXPR", "also this expression, on average at the end of random plays"),
    "--each": ("", "from every start by itself, such as each level"),
    "--replay": ("", "show what is found, as a game"),
    "--seconds": ("N", "give up after this long"), "--play": ("", "use the constants for playing, not checking"), "--html": ("", "one HTML5 page, not a program"),
    "-o": ("FILE", "the file to write"),
}
COMMANDS = {   # name -> (function, arguments, options)
    "new": (new, ["path"], ["--template"]),
    "run": (run, ["game"], ["--watch", "--record", "--seed", "--tps", "--cfg"]),
    "check": (check, ["game"], ["--replay", "--tps", "--workers", "--cfg"]),
    "test": (test, ["game"], ["--only", "--update", "--coverage", "--seconds", "--workers"]),
    "solve": (solve, ["game"], ["--each", "--replay", "--play", "--seconds", "--workers", "--tps", "--cfg"]),
    "explore": (explore, ["game"], ["--goal", "--seconds", "--workers", "--cfg"]),
    "levels": (levels, ["game"], ["--within", "--best", "--seed", "--goal", "--seconds", "--workers", "--cfg"]),
    "compare": (compare, ["game", "changes..."], ["--show", "--runs", "--ticks", "--seed", "--seconds", "--workers", "--cfg"]),
    "guide": (guide, [], []),
    "build": (build, ["game"], ["--html", "-o"]),
    "replay": (replay, ["game", "trace"], ["--tps", "--cfg"]),
    "sim": (sim, ["game"], ["--ticks", "--runs", "--seed", "--cfg"]),
}


def usage(name=None):
    if name is None:
        rows = [f"  {n:8}{f.__doc__}" for n, (f, _, _) in COMMANDS.items()]
        return "usage: tgstudio command ...\n\n" + "\n".join(rows) + "\n\ntgstudio command --help says more. A game is a .tla file."
    f, args, options = COMMANDS[name]
    rows = [f"  {o + ' ' + OPTIONS[o][0]:16}{OPTIONS[o][1]}" for o in options]
    return "\n".join([f"usage: tgstudio {name} [options] {' '.join(args)}", "", f"  {f.__doc__}", "", *rows]).rstrip()


def parse(argv):
    """The function a command line names, and its arguments; or None and a message to print."""
    if not argv or argv[0] in ("-h", "--help", "help"):
        return None, usage()
    if argv[0] == "--version":
        return None, VERSION
    if argv[0] not in COMMANDS:
        raise StudioError(f"there is no command {argv[0]}\n{usage()}")
    f, names, options = COMMANDS[argv[0]]
    a, given, rest = {o.strip("-") if o != "-o" else "output": None for o in options}, [], argv[1:]
    while rest:
        word, rest = rest[0], rest[1:]
        if word in ("-h", "--help"):
            return None, usage(argv[0])
        if not word.startswith("-") or word == "-":
            given.append(word)
            continue
        o, equals, value = word.partition("=")
        if o not in options:
            raise StudioError(f"tgstudio {argv[0]} has no option {o}\n{usage(argv[0])}")
        kind = OPTIONS[o][0]
        if not kind:
            value = True
        elif not equals:
            if not rest:
                raise StudioError(f"{o} needs a value")
            value, rest = rest[0], rest[1:]
        if kind == "N":
            if not value.isdigit():
                raise StudioError(f"{o} needs a number, not {value}")
            value = int(value)
            if not value and o != "--seed":
                raise StudioError(f"{o} needs a number above 0")
        a[o.strip("-") if o != "-o" else "output"] = value
    if names and names[-1].endswith("..."):
        if len(given) < len(names):
            raise StudioError(("which numbers?" if given else "which game?") + "\n" + usage(argv[0]))
        a[names[-1][:-3]], names, given = given[len(names) - 1:], names[:-1], given[:len(names) - 1]
    if len(given) != len(names):
        few = len(given) < len(names)
        raise StudioError((f"which {names[len(given)]}?" if few else f"{given[len(names)]} is one too many") + "\n" + usage(argv[0]))
    a.update(zip(names, given))
    return f, a


def main(argv):
    try:
        packed = host.payload()
        if packed:
            return play_packed(packed)
        f, a = parse(argv)
        if f is None:
            print(a)
            return 0
        if "game" in a and f is not test:   # which can take a folder
            a["game"] = the_game(a["game"])
        return f(a) or 0
    except (StudioError, OSError) as err:
        print(f"tgstudio: {err}", file=sys.stderr)
        return 1
