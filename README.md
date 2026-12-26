# Temporal Game Studio

Make games by writing TLA⁺. The game state, the game loop and the drawing are
all one spec. [Manyan](https://github.com/soasme/manyan) runs it,
[raylib](https://www.raylib.com) shows it, and because it is a spec, the same
file can be model checked. One command builds it into a program, or into an
HTML5 page that works on phones too.

**[Play the examples in your browser](https://temporalgamestudio.julin.ai/)**, change their
specs while they run, and check them there. Or
**[write your own](https://temporalgamestudio.julin.ai/new/)** and share it as a
link, with nothing to install.

| | | |
|:-:|:-:|:-:|
| [![Pong](docs/img/Pong.gif)](https://temporalgamestudio.julin.ai/pong/) | [![Snake](docs/img/Snake.gif)](https://temporalgamestudio.julin.ai/snake/) | [![Breakout](docs/img/Breakout.gif)](https://temporalgamestudio.julin.ai/breakout/) |
| [Play Pong](https://temporalgamestudio.julin.ai/pong/) ([spec](examples/Pong.tla)) | [Play Snake](https://temporalgamestudio.julin.ai/snake/) ([spec](examples/Snake.tla)) | [Play Breakout](https://temporalgamestudio.julin.ai/breakout/) ([spec](examples/Breakout.tla)) |
| [![Tetris](docs/img/Tetris.gif)](https://temporalgamestudio.julin.ai/tetris/) | [![Life](docs/img/Life.gif)](https://temporalgamestudio.julin.ai/life/) | [![Sokoban](docs/img/Sokoban.gif)](https://temporalgamestudio.julin.ai/sokoban/) |
| [Play Tetris](https://temporalgamestudio.julin.ai/tetris/) ([spec](examples/Tetris.tla)) | [Play Life](https://temporalgamestudio.julin.ai/life/) ([spec](examples/Life.tla)) | [Play Sokoban](https://temporalgamestudio.julin.ai/sokoban/) ([spec](examples/Sokoban.tla)), solved here by the model checker |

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

You need a C compiler, `make`, `curl` and `tar`, on Linux (x86-64) or macOS.
The first build fetches and compiles what the studio is made of, which takes a
few minutes.

```sh
git clone https://github.com/soasme/TemporalGameStudio
cd TemporalGameStudio
make                  # builds bin/tstudio, one executable
make install          # copies it to /usr/local/bin

tstudio run examples/Tetris.tla
```

| Command | |
|---|---|
| `tstudio new mygame` | start a game: a spec, a small model to check and a big one to play |
| `tstudio run Game.tla` | play. `--watch` reloads the spec as you edit, keeping the state; `--record FILE` saves the play; `--seed N` fixes the dice |
| `tstudio check Game.tla` | check every possible play. `--replay` shows a counterexample as a game |
| `tstudio build Game.tla` | make a program that is the game |
| `tstudio build --html Game.tla` | make one HTML5 page that is the game |
| `tstudio replay Game.tla FILE` | watch a counterexample or a recording |
| `tstudio sim Game.tla` | random play with no window, for CI |

While playing: F1 shows the state, F2 pauses, F3 steps, F4 rewinds, F5 restarts.
Invariants are checked on every tick, and the game stops on the state that
breaks one.

## Give it to someone

```sh
tstudio build Game.tla          # ./game, about 20 MB
tstudio build --html Game.tla   # Game.html, about 5.5 MB
```

Neither needs a compiler or anything else, there or here. The program is
`tstudio` itself with your game inside, so it runs on the system you built it
on. The page holds everything it needs, so it opens from a disk, and works on
any web site, itch.io included.

On a phone, the page shows a button for each key that the spec names: arrows
under the left thumb and the rest under the right, beside the picture when the
phone is on its side. Swipes on the picture are arrows too, and a tap is the
first other key. If the game uses the pointer, a finger is the mouse instead.

The pictures and sounds that the spec names go in as well (`Sprite("cat.png",
...)`, `Play("purr.wav")`), from the spec's folder.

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
`"mouse_left"`, `"mouse_right"` and `"mouse_middle"`. A gamepad plays the arrows,
`"space"` (its lower button), `"x"`, `"z"` and `"c"` (right, left and upper) and
`"enter"` (start).

**Frames.** A frame is a command, a sequence of frames (drawn in order), or a
set of frames (in any order). So `{Rect(b[1], b[2], 30, 10, "gold") : b \in bricks}`
is already a frame. [`Studio.tla`](src/Studio.tla) has
the shorthands: `Clear`, `Rect`, `Box`, `Pill`, `Circle`, `Ring`, `Line`,
`Triangle`, `Text`, `Label`, `Sprite`, `Camera`, `Beep` and `Play`. Each is a
tuple named after a raylib function:

```tla
Rect(x, y, w, h, color) == <<"DrawRectangle", x, y, w, h, color>>
```

and each name has a rule in [`rules.py`](src/studio/rules.py),
which is where to add more of raylib, with a line for the function itself in
[`raylib.c`](src/raylib.c):

```python
"DrawRectangle": "iiiic",   # four integers and a colour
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

1. [`model.py`](src/studio/model.py) builds a small root module
   with Manyan's [IR](https://github.com/soasme/manyan/blob/main/docs/frontend.md).
   It extends your game and replaces `Held`, `Tapped` and `Mouse` with
   operators that read the real input. Your spec is not changed or translated.
2. Every tick, Manyan lists the successors of the current state, and
   [`game.py`](src/studio/game.py) rolls the dice for one.
   A tick and its drawing take about a millisecond in the examples.
3. Manyan evaluates `Draw`, and `rules.py` makes the raylib calls.

So the game you play and the game you check run on one evaluator.

The files are ordinary TLA⁺, so TLC reads them too, with `src/` as its
`TLA-Library`.

The studio is written in Python and runs on
[Small Python](https://github.com/soasme/small-python), whose `spyc` compiles
it, Manyan, raylib and three small C modules into the one executable. There is
no other Python in it, or needed for it.

## What is next

The [roadmap](ROADMAP.md): a pleasure to use, then the checker as a tool for
designing games, then more to make games of.

## Development

```sh
make test        # add xvfb-run -a on Linux with no display
make site        # builds the web site into site/
make deploy      # publishes it as the gh-pages branch
make film        # films the examples again, with ffmpeg
```

| | |
|---|---|
| `src/studio/` | the studio, in Python |
| `src/*.c` | what it calls: files (`host`), Manyan (`engine`), raylib (`raylib`) |
| `src/Studio.tla` | the library that games extend |
| `web/` | the page that `build --html` fills in, and the web site |
| `tools/` | what the Makefile runs, on Small Python too |

In the browser, Manyan and raylib run as WebAssembly, so the games on the site
are the files in `examples/`, not copies in JavaScript.
