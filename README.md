# Temporal Game Studio

Make games by writing TLA⁺. The game state, the game loop and the drawing are
all one spec. [Manyan](https://github.com/soasme/manyan) runs it,
[raylib](https://www.raylib.com) shows it, and because it is a spec, the same
file can be model checked.

**[Play the examples in your browser](https://soasme.github.io/TemporalGameStudio/)**, change their specs while they
run, and check them there.

| | | |
|:-:|:-:|:-:|
| [![Pong](docs/img/Pong.gif)](https://soasme.github.io/TemporalGameStudio/pong/) | [![Snake](docs/img/Snake.gif)](https://soasme.github.io/TemporalGameStudio/snake/) | [![Breakout](docs/img/Breakout.gif)](https://soasme.github.io/TemporalGameStudio/breakout/) |
| [Play Pong](https://soasme.github.io/TemporalGameStudio/pong/) ([spec](examples/Pong.tla)) | [Play Snake](https://soasme.github.io/TemporalGameStudio/snake/) ([spec](examples/Snake.tla)) | [Play Breakout](https://soasme.github.io/TemporalGameStudio/breakout/) ([spec](examples/Breakout.tla)) |
| [![Tetris](docs/img/Tetris.gif)](https://soasme.github.io/TemporalGameStudio/tetris/) | [![Life](docs/img/Life.gif)](https://soasme.github.io/TemporalGameStudio/life/) | [![Sokoban](docs/img/Sokoban.gif)](https://soasme.github.io/TemporalGameStudio/sokoban/) |
| [Play Tetris](https://soasme.github.io/TemporalGameStudio/tetris/) ([spec](examples/Tetris.tla)) | [Play Life](https://soasme.github.io/TemporalGameStudio/life/) ([spec](examples/Life.tla)) | [Play Sokoban](https://soasme.github.io/TemporalGameStudio/sokoban/) ([spec](examples/Sokoban.tla)), solved here by the model checker |

## The idea

```tla
---- MODULE Hello ----
EXTENDS Studio
VARIABLE x

Init == x = 300
Next == \E keys \in Held({"left", "right"}) :
          x' = Clamp(x + (IF "right" \in keys THEN 4 ELSE 0)
                       - (IF "left"  \in keys THEN 4 ELSE 0), 0, 600)

Draw == << Clear("raywhite"), Rect(x, 220, 40, 40, "maroon") >>
====
```

**The player is an existential quantifier.** `Held(K)` is `SUBSET K`, so to a
model checker `\E keys \in Held(K)` means *any player whatever*, and it tries
them all. When you play, the studio makes that set a singleton: the keys you
are holding down.

**Whatever is left undecided is the dice.** `food' \in FreeCells` places the
food at random when you play, and everywhere when you check.

**Drawing is a value.** `Draw` is a function of the state, and gives a sequence
of commands that a table of rules turns into raylib calls.

## Start

Needs Python 3.10 or later. No JVM.

```sh
git clone https://github.com/soasme/TemporalGameStudio
cd TemporalGameStudio
pip install -e .

tstudio run examples/Tetris.tla
```

| Command | |
|---|---|
| `tstudio new mygame` | start a game: a spec, a small model to check and a big one to play |
| `tstudio run Game.tla` | play. `--watch` reloads the spec as you edit, keeping the state; `--record FILE` saves the play; `--seed N` fixes the dice |
| `tstudio check Game.tla` | check every possible play. `--replay` shows a counterexample as a game |
| `tstudio replay Game.tla FILE` | watch a counterexample or a recording |
| `tstudio sim Game.tla` | random play with no window, for CI |

While playing: F1 shows the state, F2 pauses, F3 steps, F4 rewinds, F5 restarts.
Invariants are checked on every tick, and the game stops on the state that
breaks one.

## Let the checker play

Claim that a puzzle cannot be solved, and the counterexample is the solution:

```sh
cd examples
tstudio check --cfg Sokoban.solve.cfg --replay Sokoban.tla   # the shortest solution
tstudio check --cfg Snake.win.cfg --replay Snake.tla         # a perfect game of Snake on 4x4
```

## Writing a game

A game is a module that `EXTENDS Studio` and defines:

| Operator | |
|---|---|
| `Init`, `Next` | as in any spec. One step of `Next` is one tick. If no step is possible, nothing changes |
| `Draw` | a frame, from the current state |
| `Window` | optional: a record with any of `title`, `width`, `height`, `fps`, and `tps`, the ticks per second (by default `fps`) |
| `Sound` | optional: a frame of sound commands. It is an action, so it can compare `x` with `x'` |

**Input.** Each is a set to quantify over.

| | |
|---|---|
| `Held(K)` | which of the keys `K` are down |
| `Tapped(K)` | which of them were pressed since the last tick |
| `Mouse(w, h)` | the pointer, as `<<x, y>>` with `x` in `0..w-1` and `y` in `0..h-1` |

Keys are `"a"` to `"z"`, `"0"` to `"9"`, `"left"`, `"right"`, `"up"`, `"down"`,
`"space"`, `"enter"`, `"tab"`, `"backspace"`, `"shift"`, `"ctrl"`, `"alt"`,
`"mouse_left"`, `"mouse_right"` and `"mouse_middle"`.

**Frames.** A frame is a command, a sequence of frames (drawn in order), or a
set of frames (in any order). So `{Rect(b[1], b[2], 30, 10, "gold") : b \in bricks}`
is already a frame. [`Studio.tla`](src/temporal_game_studio/tla/Studio.tla) has
the shorthands: `Clear`, `Rect`, `Box`, `Pill`, `Circle`, `Ring`, `Line`,
`Triangle`, `Text`, `Label`, `Sprite`, `Camera`, `Beep` and `Play`. Each is a
tuple named after a raylib function:

```tla
Rect(x, y, w, h, color) == <<"DrawRectangle", x, y, w, h, color>>
```

and each name has a rule in [`rules.py`](src/temporal_game_studio/rules.py),
which is where to add more of raylib:

```python
"DrawRectangle": ("draw_rectangle", "iiiic"),   # four integers and a colour
```

**Two sizes.** A 640×360 Pong has far too many states to check. Make the sizes
constants, and give them small values in `Game.cfg`, for `check`, and real ones
in `Game.play.cfg`, for `run`. What you prove holds for the small world, and
the invariants are watched in the big one.

**Three tips.**

- If two parts of `Next` are both possible, the dice choose between them, so
  give them guards that exclude each other.
- There are only integers, so keep slow things in small units, such as tenths
  of a pixel.
- For a set that shrinks during play, begin with `{<<x, y>> : x \in A, y \in B}`,
  not `A \X B`. TLC keeps the latter as a formula, and `s' = s \ {x \in s : P(x)}`
  then costs twice as much at every step.

## How it works

1. [`model.py`](src/temporal_game_studio/model.py) builds a small root module
   with Manyan's [IR](https://github.com/soasme/manyan/blob/main/docs/frontend.md).
   It extends your game and replaces `Held`, `Tapped` and `Mouse` with
   operators that read the real input. Your spec is not changed or translated.
2. Every tick, Manyan lists the successors of the current state, and
   [`game.py`](src/temporal_game_studio/game.py) rolls the dice for one.
   A tick and its drawing take about half a millisecond in the examples.
3. Manyan evaluates `Draw`, and `rules.py` makes the raylib calls.

So the game you play and the game you check run on one evaluator.

The files are ordinary TLA⁺, so TLC reads them too, with
`src/temporal_game_studio/tla` as its `TLA-Library`.

## Development

```sh
pip install -e . pytest pillow
pytest                      # add xvfb-run -a on Linux with no display
python scripts/film.py      # films the examples again
```

### The web site

In the browser, Manyan and raylib both run as WebAssembly, so the games there
are the files in `examples/`, not copies in JavaScript. `web/` has the pages,
and `web/games.json` lists the games. The built site lives on the `gh-pages`
branch:

```sh
(cd web && npm ci) && python scripts/site.py   # writes site/
python -m http.server -d site                  # to look at it
```

Pictures (`Sprite`) and sound files (`Play`) work only on the desktop so far.
