# Temporal Game Studio

## Download

Download `tgstudio` from [the latest release](https://github.com/soasme/TemporalGameStudio/releases/latest): one program, for Linux (x86-64 and arm64, with the glibc of Ubuntu 24.04 or newer) and macOS 11 or newer (Apple silicon and Intel). `VERSION` is the number on that page, and `SHA256SUMS` there has the checksums.

```sh
# macOS, Apple silicon
curl -fsSL https://github.com/soasme/TemporalGameStudio/releases/download/vVERSION/tgstudio-VERSION-macos-arm64.tar.gz | tar xz && sudo install tgstudio-VERSION-macos-arm64/tgstudio /usr/local/bin/
# macOS, Intel
curl -fsSL https://github.com/soasme/TemporalGameStudio/releases/download/vVERSION/tgstudio-VERSION-macos-x86_64.tar.gz | tar xz && sudo install tgstudio-VERSION-macos-x86_64/tgstudio /usr/local/bin/
# Linux, x86-64
curl -fsSL https://github.com/soasme/TemporalGameStudio/releases/download/vVERSION/tgstudio-VERSION-linux-x86_64.tar.gz | tar xz && sudo install tgstudio-VERSION-linux-x86_64/tgstudio /usr/local/bin/
# Linux, arm64
curl -fsSL https://github.com/soasme/TemporalGameStudio/releases/download/vVERSION/tgstudio-VERSION-linux-arm64.tar.gz | tar xz && sudo install tgstudio-VERSION-linux-arm64/tgstudio /usr/local/bin/
```

On macOS, a program that a browser downloaded has to be allowed first: `xattr -d com.apple.quarantine tgstudio`.

There is no build for Windows yet: `tgstudio` is made with [Small Python](https://github.com/soasme/small-python)'s
`spyc`, which [cannot make executables there](https://github.com/soasme/small-python/blob/v0.11.3/docs/build.md),
and the studio's own C is written for POSIX. The browser playground works on Windows.


**Prototype a game by writing its rules.** Say what can happen, and play it at once.
Change a rule while you play, and go on from where you are. Then ask what
playing alone cannot tell you: can it be won, can it be broken, can a player get stuck?

**[Try it in your browser first](https://temporalgamestudio.julin.ai/new/)**, with nothing to install, from any of these:

| | | | | |
|:-:|:-:|:-:|:-:|:-:|
| [![Platformer](docs/img/templates/platformer.png)](https://temporalgamestudio.julin.ai/new/?template=platformer) | [![Shooter](docs/img/templates/shooter.png)](https://temporalgamestudio.julin.ai/new/?template=shooter) | [![Maze in 3D](docs/img/templates/maze.png)](https://temporalgamestudio.julin.ai/new/?template=maze) | [![Ball in 3D](docs/img/templates/space.png)](https://temporalgamestudio.julin.ai/new/?template=space) | [![Endless runner](docs/img/templates/runner.png)](https://temporalgamestudio.julin.ai/new/?template=runner) |
| Platformer | Shooter | Maze in 3D | Ball in 3D | Endless runner |
| [![Puzzle](docs/img/templates/puzzle.png)](https://temporalgamestudio.julin.ai/new/?template=puzzle) | [![Board game](docs/img/templates/board.png)](https://temporalgamestudio.julin.ai/new/?template=board) | [![Card game](docs/img/templates/cards.png)](https://temporalgamestudio.julin.ai/new/?template=cards) | [![Story](docs/img/templates/story.png)](https://temporalgamestudio.julin.ai/new/?template=story) | [![Tower defence](docs/img/templates/defence.png)](https://temporalgamestudio.julin.ai/new/?template=defence) |
| Puzzle | Board game | Card game | Story | Tower defence |

- **A first version is some fifty lines**, in one file: how it begins, what a tick does, how it looks.
  There are no scenes, components or callbacks to learn, and undo, recording, replay and tests come with it.
- **Turn the numbers while you play**: sliders in the browser, F8 on your computer. `tgstudio compare Game.tla Jump=4..7`
  then says, for each, whether the game can be won, how soon, and how often a player gets stuck.
- **Make it feel good.** [280 recipes](https://temporalgamestudio.julin.ai/recipes/), each a small game in the browser: hit stop, coyote time, drift, parry,
  inventories, mazes, hexagons, dice. Many have a switch that takes the trick away again, so that your hands can compare.
- **Ask it questions.** `tgstudio solve` finds the shortest way to win, `explore` every trap that a player can
  fall into, and `test` holds you to both.
- **Let it find your levels.** Say what a level can be, and `tgstudio levels` gives you those that can be won, as hard as you like.
- **Write it with an assistant**, if you like: [llms.txt](https://temporalgamestudio.julin.ai/llms.txt) tells an AI all it needs, and the
  checker tells you both whether it is right.
- **Hand it to anyone**: a link that opens the game on a phone, and that players can send back with what they did in it.
  Or one command makes a program, or an HTML5 page.
- 2D and 3D, sprites from files or drawn in the spec, cameras, sound, music, particles, gamepads and touch.

The rules are written in [TLA⁺](https://lamport.azurewebsites.net/tla/tla.html), which is how engineers describe
systems that have to be right. You need not know it: the [tutorial](docs/tutorial.md) takes a quarter of an hour.
[raylib](https://www.raylib.com) draws, and [Manyan](https://github.com/soasme/manyan) runs and checks the rules.

It is for finding out whether an idea is a game, and for making small games that are right. It is not for a world of a
million triangles. When an idea outgrows it, the spec says exactly what the big version has to do.

## What prototypes can grow into

| | | |
|:-:|:-:|:-:|
| [![Pong](docs/img/Pong.gif)](https://temporalgamestudio.julin.ai/pong/) | [![Snake](docs/img/Snake.gif)](https://temporalgamestudio.julin.ai/snake/) | [![Breakout](docs/img/Breakout.gif)](https://temporalgamestudio.julin.ai/breakout/) |
| [Play Pong](https://temporalgamestudio.julin.ai/pong/) ([spec](examples/Pong.tla)) | [Play Snake](https://temporalgamestudio.julin.ai/snake/) ([spec](examples/Snake.tla)) | [Play Breakout](https://temporalgamestudio.julin.ai/breakout/) ([spec](examples/Breakout.tla)) |
| [![Tetris](docs/img/Tetris.gif)](https://temporalgamestudio.julin.ai/tetris/) | [![Life](docs/img/Life.gif)](https://temporalgamestudio.julin.ai/life/) | [![Sokoban](docs/img/Sokoban.gif)](https://temporalgamestudio.julin.ai/sokoban/) |
| [Play Tetris](https://temporalgamestudio.julin.ai/tetris/) ([spec](examples/Tetris.tla)) | [Play Life](https://temporalgamestudio.julin.ai/life/) ([spec](examples/Life.tla)) | [Play Sokoban](https://temporalgamestudio.julin.ai/sokoban/) ([spec](examples/Sokoban.tla)), solved here by the model checker |
| [![Cavern](docs/img/Cavern.gif)](https://temporalgamestudio.julin.ai/cavern/) | [![Delve](docs/img/Delve.gif)](https://temporalgamestudio.julin.ai/delve/) | [![Tumble](docs/img/Tumble.gif)](https://temporalgamestudio.julin.ai/tumble/) |
| [Play Cavern](https://temporalgamestudio.julin.ai/cavern/) ([spec](examples/Cavern.tla)), a platformer whose every level the checker has finished | [Play Delve](https://temporalgamestudio.julin.ai/delve/) ([spec](examples/Delve.tla)), a dungeon to go down, turn by turn | [Play Tumble](https://temporalgamestudio.julin.ai/tumble/) ([spec](examples/Tumble.tla)), a puzzle in 3D |

[![Salad](docs/img/Salad.gif)](https://temporalgamestudio.julin.ai/salad/)

[Play Salad](https://temporalgamestudio.julin.ai/salad/) ([spec](examples/Salad.tla)), a tower defence. The checker plants a small garden in every way there is:
no leaf need be lost, but no one kind of tower can do it alone.

[![Glide](docs/img/Glide.gif)](https://temporalgamestudio.julin.ai/glide/)

[Play Glide](https://temporalgamestudio.julin.ai/glide/) ([spec](examples/Glide.tla)). Nobody drew its levels: `tgstudio levels` looked at five thousand
random boards, and this one takes the most slides. Its pictures are in the spec, too.

## The idea

```tla
---- MODULE Hello ----
EXTENDS Studio
VARIABLE x

Init == x = 300
Next == \E keys \in KeysDown({"left", "right"}) :
          x' = Clamp(x + (IF "right" \in keys THEN 4 ELSE 0)
                       - (IF "left"  \in keys THEN 4 ELSE 0), 0, 600)

Draw == << ClearBackground(RAYWHITE), DrawRectangle(x, 220, 40, 40, MAROON) >>
====
```

**The player is an existential quantifier.** `KeysDown(K)` is `SUBSET K`, so to a
model checker `\E keys \in KeysDown(K)` means *any player whatever*, and it tries
them all. When you play, the studio makes that set a singleton: the keys you
are holding down.

**Whatever is left undecided is the dice.** `food' \in FreeCells` places the
food at random when you play, and everywhere when you check.

**Drawing is a value.** `Draw` is a function of the state, and gives a sequence
of commands that a table of rules turns into raylib calls.

## Build from source

To build it yourself you need a C compiler, `make`, `curl` and `tar`, on Linux or macOS; on Linux arm64 also the
headers of X11 and OpenGL (`libx11-dev libxrandr-dev libxinerama-dev libxcursor-dev libxi-dev libgl1-mesa-dev`).
The first build fetches and compiles what the studio is made of, which takes a few minutes.

```sh
git clone https://github.com/soasme/TemporalGameStudio
cd TemporalGameStudio
make                  # builds bin/tgstudio, one executable
make install          # copies it to /usr/local/bin

tgstudio run examples/Tetris.tla
```

| Command | |
|---|---|
| `tgstudio new mygame` | start a game. `--template platformer`, or shooter, maze, space, runner, puzzle, board, cards, story, defence or stealth, starts from one of those |
| `tgstudio run Game.tla` | play. `--watch` reloads the spec as you edit, keeping the state; `--record FILE` saves the play; `--seed N` fixes the dice |
| `tgstudio check Game.tla` | check every possible play. `--replay` shows a counterexample as a game |
| `tgstudio test Game.tla` | run the game's [tests](docs/testing.md) |
| `tgstudio solve Game.tla` | find the shortest way to win. `--each` says of every level whether it can be done |
| `tgstudio explore Game.tla` | say how large a game is, where a player can get stuck, and which rules are never used |
| `tgstudio compare Game.tla Jump=1..4` | try other numbers, and say what each game would be like |
| `tgstudio levels Game.tla` | search what `Init` allows for the levels that take longest to win, or `--within 8..12` ticks |
| `tgstudio build Game.tla` | make a program that is the game |
| `tgstudio build --html Game.tla` | make one HTML5 page that is the game |
| `tgstudio replay Game.tla FILE` | watch a counterexample or a recording |
| `tgstudio sim Game.tla` | random play with no window, for CI |

While playing: F1 shows the state, F2 pauses, F3 steps, F4 rewinds, F5 restarts,
F6 gives a hint, F7 mutes, F8 turns a number (`Jump == 6`, on a line of its own) with - and =,
and F11 fills the screen. The window can be any size: the picture is
scaled to fit.
Invariants are checked on every tick, and the game stops on the state that
breaks one.

`Game.tla` can also be said as `Game`, or as the folder that it is in, if there is no other game there.

When something is wrong, the studio says where, whether the spec does not load
or fails in the middle of a game, and with `--watch` goes on when you have fixed it:

```
G.tla, line 7: cannot apply Head to the empty sequence.

  7 |     DrawCircle(k, Head(<<>>), 2, RED)
                        ^^^^^^^^^^
```

## Prototype with an AI agent

Temporal Game Studio includes an [Agent Skill](https://agentskills.io) (`skills/temporal-game-studio`) that prototypes games in TLA⁺, suggests fitting mechanics from the 20 core design patterns and 280 recipes (checking each against its common mistake), and verifies reachability, invariants, and traps with `tgstudio`.

### Install the skill

With the skills CLI:

```sh
npx skills add soasme/TemporalGameStudio
```

In Claude Code, add it as a plugin:

```text
/plugin marketplace add soasme/TemporalGameStudio
/plugin install temporal-game-studio@temporal-game-studio
```

Or install manually for all projects (copy to `.claude/skills/` instead for one project):

```sh
git clone https://github.com/soasme/TemporalGameStudio
mkdir -p ~/.claude/skills
cp -r TemporalGameStudio/skills/temporal-game-studio ~/.claude/skills/
```

### Prompt guide

Copy a prompt and replace the game description or file name:

- **Start a new prototype and prove it is winnable:**
  > /temporal-game-studio Prototype a turn-based puzzle in `mygame/` where you slide a block across ice to hit a goal flag. Keep the rules small, add `Won` and a softlock check, and show me the output of `tgstudio check`, `tgstudio solve`, and `tgstudio explore`.

- **Make an existing game more engaging:**
  > /temporal-game-studio Read `Game.tla` and suggest 1 to 3 mechanics from the catalogue that would make the defeat screen and combat loop stronger. Check each against its common mistake and wait for my choice before editing.

- **Tune feel and difficulty:**
  > /temporal-game-studio Run `tgstudio compare Game.tla Jump=4..7 Speed=1..3` and recommend the setting that gives the shortest win around 12 ticks without introducing traps.

- **Turn a playtest bug into a permanent test:**
  > /temporal-game-studio Players can fall off the moving platform and get stuck below it. Write a failing test in `Game.test` first, fix the rule in `Game.tla`, and show me `tgstudio test` and `tgstudio explore` passing.

- **Browser only (no local install):**
  > Read https://temporalgamestudio.julin.ai/llms.txt. Write a small game for the playground: a lighthouse keeper turns a beam to keep ships off the rocks. Give me the `.tla` spec and `.cfg` file.

See [With an assistant](docs/assistant.md) for more tips on working with an AI and the checker together.

## Give it to someone

```sh
tgstudio build Game.tla          # ./game, about 20 MB
tgstudio build --html Game.tla   # Game.html, about 5.5 MB
```

Neither needs a compiler or anything else, there or here. The program is
`tgstudio` itself with your game inside, so it runs on the system you built it
on. The page holds everything it needs, so it opens from a disk, and works on
any web site, itch.io included.

On a phone, the page shows a button for each key that the spec names: arrows
under the left thumb and the rest under the right, beside the picture when the
phone is on its side. Swipes on the picture are arrows too, and a tap is the
first other key. If the game uses the pointer, a finger is the mouse instead.

The pictures and sounds that the spec names go in as well (`"cat.png"`, `"purr.wav"`), from the spec's folder.

## Let the checker play

Say in the spec what winning is:

```tla
Won == crates = Goals
```

and the checker looks for a shortest play that gets there, among all there are:

```sh
$ tgstudio solve --replay examples/Sokoban.tla
Won in 23 steps, found in 5.0 seconds:
  right right up up left down right down left left left up left up right down down right down right down right up
```

`--replay` shows it as a game. If there is no way to win, it says so, which is
how to know that a level is fair. The checker may pick the dice too, and marks
with a `?` the steps where they must be kind:
`tgstudio solve --cfg examples/Snake.win.cfg examples/Snake.tla` is a perfect game
of Snake on a 4×4 board.

**Traps.** `explore` looks at every state there is, and says from which of them the goal can no longer be
reached. Our little Sokoban is easily lost:

```sh
$ tgstudio explore --cfg examples/Sokoban.push.cfg examples/Sokoban.tla
52,590 states, from 1 start, the furthest 40 ticks away. 2.9 ways on from each. (13.4 s)

Won can be reached in 23 ticks.
But from 42,073 states (80%) there is no way to it any more. The soonest of these traps, after 2 ticks:
    right down
```

It shows the state too, and which `IF` of the rules only ever goes one way. For a platformer a trap is a
pit that nobody can climb out of, and `always can Won` in a [test](docs/testing.md) sees to it that there is none.

**Hints.** With `Won` defined, F6 (or Hint, on the site) says what to press now
to win soonest from where you are, or that you no longer can. It thinks for five
seconds at most, so it is for puzzles, not for a 640×360 Pong. Where states differ
in something that does not matter to winning, such as a count of steps, name what
does in the `.cfg` file, with `VIEW`, as [Sokoban](examples/Sokoban.tla) does.

## Documentation

| | |
|---|---|
| [Prototyping](docs/prototyping.md) | from an idea to an answer, with an example |
| [Tutorial](docs/tutorial.md) | from nothing to a checked game, in a quarter of an hour |
| [Writing a game](docs/guide.md) | input, frames, levels, walls, cameras, sprites, effects |
| [Templates](docs/templates.md) | a game to start from for each kind: how it works, and changes to try |
| [280 recipes](https://temporalgamestudio.julin.ai/recipes/) | from coyote time to a deck of cards, each a small game to play and take apart ([as text](recipes/README.md)) |
| [Small pieces](docs/recipes.md) | timers, enemies, menus, cameras, scores |
| [TLA⁺ for game makers](docs/tla.md) | the language, by what you want to say |
| [Reference](docs/reference.md) | every command and function, nearly all with a picture or an example |
| [Testing](docs/testing.md) | tests of a game, that can ask whether a level can be finished |
| [When it goes wrong](docs/help.md) | messages, slowness, and questions that people ask |
| [Commands](docs/commands.md) | what `tgstudio` can do |

The same pages are [on the site](https://temporalgamestudio.julin.ai/docs/).

## How it works

1. [`model.py`](src/studio/model.py) builds a small root module
   with Manyan's [IR](https://github.com/soasme/manyan/blob/main/docs/frontend.md).
   It extends your game and replaces `KeysDown`, `KeysPressed` and
   `MousePosition` with operators that read the real input. Your spec is not
   changed or translated.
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

## License

[MIT](LICENSE). What is built in has licenses of its own, which the site and `build/` keep beside it:
Manyan and raylib-wasm (MIT), raylib (zlib), and the fonts STIX Two Text and Fira Code (OFL).
