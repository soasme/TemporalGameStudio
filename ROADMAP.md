# Roadmap

Other engines are better at drawing a lot of things quickly, and will stay so.
What none of them can do is answer questions about a game: can it be won, can
it be broken, is this level fair, what is the shortest way through? The aim is
to be the best engine there is for small games that are *right*, and to make
writing one feel light.

That gives the order: make what is here a pleasure to use, then make the
checker a design tool, then grow what games can be made of.

A box is ticked when the thing works on the desktop and in the browser (where both
apply), has a test, and is in the README.

## 1. A pleasure to use

- [x] One executable; games built into a program or an HTML5 page
- [x] Hot reload, rewind, invariants watched while you play
- [x] Touch controls
- [x] **Playground**: write a game in the browser and share it as a link
- [x] **Gamepads**, as the arrows, space and enter
- [x] raylib's API, by its names and arguments, held to `raylib.h` by a test
- [x] Fullscreen, and a window that can be resized
- [x] Error messages that quote the line of the spec and point at the word
- [x] A [tutorial](docs/tutorial.md): from an empty file to a checked game in a quarter of an hour
- [x] A [reference](docs/reference.md), with a picture or an example for every operator
- [x] **[Recipes](https://temporalgamestudio.julin.ai/recipes/)**: 272 tricks and mechanics to play, turn and take apart, and `Kit`, pictures to begin with
- [x] **Tests of games**: `tgstudio test`, with plays, dice that fall as told, snapshots,
      questions to the checker, and coverage
- [ ] Releases with ready-made executables, for Windows as well

## 2. The checker as a design tool

- [x] `tgstudio solve`: say what winning is, and get the shortest way to do it
- [x] **Hints**: ask for the next good move while playing
- [x] `tgstudio explore`: how many states, how deep, which rules are never used,
      where players can get stuck
- [x] Level checks: every level in a set can be won, and in how many moves
- [x] Level making (`tgstudio levels`): search for levels whose shortest solution has a given length
- [x] Traces as tests: a recorded play that must stay possible

## 3. What games can be made of

- [x] `Grid` and `Physics` modules, written in TLA+ and checked. (A timer is a number that
      goes down, and tweening is `Smooth`, so neither needs a module)
- [x] Sprite sheets (`DrawTextureRec`, `DrawTexturePro`)
- [x] Animation
- [x] Tile maps (`DrawTiles`)
- [x] Effects (particles, screen shake, easing between ticks) that are drawn but
      are no part of the state, so that they cost the checker nothing
- [x] Music, volume, and tones with a shape
- [x] Saving between sessions (`Kept`). (A scene is a value of a variable, and needs nothing more)
- [x] A platformer: Cavern
- [x] A dungeon to go down turn by turn: Delve
- [ ] A tower defence

## 4. Speed

- [x] Benchmarks for a tick and a frame (`make bench`)
- [x] Every test in CI, in a browser too
- [ ] Watch the benchmarks in CI
- [ ] Draw only what changed
- [ ] A game with a thousand moving things at 60 frames a second (on a desktop their rules take
      about 10 ms a frame now; the browser has not been measured)

## 5. Prototypes of any kind

- [x] **3D**: cameras, shaded solids, models, billboards, first person
- [x] A game to start from for each kind (`tgstudio new --template`), in the playground too
- [x] Traps and dead ends from the playground, without installing
- [x] What is written in the playground is kept, and phones have a row of TLA+'s signs
- [x] One page that tells an AI assistant how to write a game (`llms.txt`, `tgstudio guide`)
- [ ] Tests and what never happens from the playground
- [x] Share a prototype as a page for players, not only as a link to its spec
- [x] Notes from players: a link that brings back the play that they had
- [x] Turn numbers while you play (sliders, or F8), and keep the ones that feel right
- [x] `tgstudio compare`: a game with other numbers, side by side: can it be won, how soon, how many traps
- [x] Pictures drawn in the spec, as text (`DrawPixels`), so that a sprite needs no other program

## Not planned

Visual editing, and networking for twitch games. Each is a project of its own, and none is helped by a
model checker as much as it would cost here.
