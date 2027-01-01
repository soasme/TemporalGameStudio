"""docs/llms.txt, all that somebody who writes a game needs to have read, for an assistant: make pictures"""
import reference
from studio.files import text

HEAD = """# Temporal Game Studio, for an assistant

You are to write or change a small game for Temporal Game Studio (https://temporalgamestudio.julin.ai). A game is one TLA+ module: a state (VARIABLES,
Init), what a tick may do (Next), and a picture that is a value of the state (Draw). It is played in the browser or with the command `tgstudio`, and
a model checker plays it as every possible player, against all dice.

## How to go about it

1. Write the rule of the game in one sentence. Put into the state only what the rule needs. Glides, particles, shakes and blinking are not state: use
   Smooth, Animation and Effects.
2. Think in cells and ticks, not in pixels and frames. Set `tps` in Window to what the game needs, often 8 to 30.
3. Give each number that is a matter of feel its own line, `Jump == 6   \\* what it does`. The person turns those while playing.
4. Define `Won` if there is winning, and an invariant for each thing that must always hold. Name the invariants in the .cfg.
5. Keep the world to be checked small: constants in Game.cfg for the checker, and larger ones in Game.play.cfg to play with.
6. Then ask, and read the answers: `tgstudio check`, `tgstudio test`, `tgstudio explore`. With several levels, `tgstudio solve --each` says which can be
   won, and in how many ticks. To choose a number, do not guess: `tgstudio compare Game.tla Sight=1..5` says what the game is like with each.
   Say what they answered. Do not say that a game works if you have not checked it, and if you cannot run anything, say that.
7. If you can run `tgstudio`, begin from the nearest template: `tgstudio new --template NAME PATH`, listed under Commands. It has tests that pass.

The files of a game: `Game.tla` (the module's name is the file's), `Game.cfg` (constants and invariants to check with), and if you like `Game.play.cfg`
(constants to play with), `Game.test`. In the playground, they are three boxes on one page. The least .cfg is empty.

A .cfg knows only numbers, strings, TRUE, FALSE, names, and sets of these. Whatever else, such as a level or a tune, is defined in the module and
named in the .cfg with an arrow. VIEW too takes a name, not an expression:

```
CONSTANTS
  Goal = 5
  Foes = {"bat", "rat"}
  Song <- Short                        \\* the module has: Short == <<1, 2, 0, 3>>
  KeysPressed <- OneAtATime            \\* fewer keys at once, so less to check
INVARIANTS InTheOpen NeverTwo
VIEW Seen                              \\* the module has: Seen == <<x, y, over>>, without the score
```

## Before you invent a trick

There are 272 recipes, each a whole small game: https://temporalgamestudio.julin.ai/recipes/recipes.json lists them with what they are also called
(coyote time, hit stop, fog of war, deck, hexagons, pathfinding), and `/recipes/coyote-time.tla` is the source of one. They use `EXTENDS Kit`, which
has pictures and helpers (DrawHero, DrawThing, Approach, EaseOut, Say) for a first version that is not all boxes.

## Mistakes that are easily made

- Every way through Next must say what becomes of every variable: `x' = ...` or `UNCHANGED x`. Look at each branch of each IF, CASE and \\/.
- A definition comes before what uses it. An operator that uses itself needs `RECURSIVE F(_)` before it.
- Mixed operators need brackets: `1 + (i % 2)`, `(a * 8) \\div 10`, `(UNION S) \\ T`, `(a \\cup b) \\ c`, `(a /\\ b) \\/ (c /\\ d)`. It is an error, not a guess.
  On one line, `/\\` and `\\/` never mix without brackets.
- There are integers only. `\\div` rounds down, also below 0: `(0 - 7) \\div 2` is -4. But `-7 \\div 2` is -3, for it is `-(7 \\div 2)`. Scale, zoom and volume are in percent, angles in degrees, lengths in 3D in hundredths.
- Sequences count from 1, and so do the cells of Grid: the corner is <<1, 1>>.
- A string cannot be taken apart with s[i]. Draw levels as rows of text, and use CellsWith(Level, {"#"}) of Grid.
- `\\E keys \\in KeysDown({...}) : ...` gives a SET of the keys that are held, perhaps empty. The tick must be possible with none, or the world stands
  still when nobody presses anything. KeysPressed is the same for keys that went down just now: use it for a jump, a menu, a step.
- For a game that waits for the player, `\\E taps \\in KeysPressed(K) : \\E k \\in taps : Step(k)` is right: without a key there is no step.
- Two parts of a \\/ that are both possible are dice. If it was not meant, exclude one: `\\/ ~over /\\ Play \\/ over /\\ Again`.
- What the keys give is a set, never a key: `"up" \\in keys`, not `keys = "up"`.
- DrawText takes a text, a number, or several with a space between: `<<"score", score>>`. To join without one: `"x" \\o ToString(n)`.
- Draw, Sound, Effects and Music are values. `IF hit THEN DrawText(...) ELSE <<>>`: nothing is <<>>, never FALSE.
- Sound and Effects are about the tick just taken, and so may use both x and x'. Draw may not use x'.
- What is later in Draw lies on top. Begin with ClearBackground.
- Smooth(id, milliseconds, frame) needs an id of its own for each thing: Smooth(<<"foe", i>>, 80, ...).
- A set of things that can be in the same place loses one of them. Give each a number: <<id, x, y>>.
- To the checker, a clock or a score without an end is a world without an end. Stop it at a goal, or leave it out with a VIEW.
  A clock that only says where things are on their rounds can go round itself: `turn' = (turn + 1) % 40`, where 40 is a multiple of each round.
- A test begins in one initial state, not in all. If Init chooses a level, write `start level = 2`, and a test for each.
- If the player can begin again after losing, `always can Won` holds as soon as the game can be won from the beginning. To find traps within a try,
  look at what `never` and `can` say from a state that you give.
- Do not invent names. All operators are listed below; those of raylib have its names and order of arguments, but by no means all of raylib is there.
"""


def plain(page):
    """Markdown without its links, comments and pictures, and with its headings one lower."""
    out = []
    for line in page.split("\n"):
        if line.startswith(("<!--", "![")):
            continue
        while "](" in line and "[" in line[:line.index("](")]:
            at = line.index("](")
            start, end = line.rindex("[", 0, at), line.index(")", at)
            line = line[:start] + line[start + 1:at] + line[end + 1:]
        out.append("#" + line if line.startswith("#") else line)
    return "\n".join(out).replace("\\|", "|").strip()


def llms():
    out = [HEAD]
    out.append(plain(text("docs/tla.md").partition("## Coming from")[0]))
    out.append("## What the studio adds\n\nEXTENDS Studio brings the integers, sequences, finite sets, and all of this. Grid and Physics are to be named as well.")
    for m in reference.MODULES:
        for heading, _, ops in reference.operators(text(f"src/{m}.tla")):
            out.append(f"### {heading}" + (f" (EXTENDS {m})" if m != "Studio" else "") + "\n\n" + "\n".join([f"- `{signature}`: {said}" for _, signature, said in ops]))
    out.append("Colours: " + ", ".join(reference.colour_names()) + ", or <<r, g, b>> or <<r, g, b, a>> from 0 to 255.")
    out.append("Keys: \"a\" to \"z\", \"0\" to \"9\", \"left\", \"right\", \"up\", \"down\", \"space\", \"enter\", \"tab\", \"backspace\", \"shift\", \"ctrl\", \"alt\", "
               "\"mouse_left\", \"mouse_right\", \"mouse_middle\". On a phone, those that a spec names become buttons, so name few.")
    out.append("`Window == [title |-> \"Name\", width |-> 640, height |-> 480, tps |-> 20]`. `Kept == {\"best\"}` keeps those variables from one time to the next.")
    out.append(plain(text("docs/help.md").partition("## It is slow")[0]))
    out.append(plain(text("docs/commands.md")))
    out.append(plain(text("docs/testing.md")))
    for name, what in (("Runner", "in real time, with dice"), ("Board", "turn by turn, with the mouse, for two")):
        out.append(f"## A whole game, {what}\n\n{name}.tla\n\n```tla\n{text(f'templates/{name}.tla').strip()}\n```\n\n{name}.cfg\n\n```\n{text(f'templates/{name}.cfg').strip()}\n```\n\n"
                   f"{name}.test\n\n```\n{text(f'templates/{name}.test').strip()}\n```")
    return "\n\n".join([x.strip() for x in out]) + "\n"
