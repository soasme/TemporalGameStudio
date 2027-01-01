# Writing a game

If you have not written one, begin with the [tutorial](tutorial.md). Every command, with a
picture, is in the [reference](reference.md).

## The parts

A game is a module that `EXTENDS Studio` and defines:

| Operator | |
|---|---|
| `Init`, `Next` | as in any spec. One step of `Next` is one tick. If no step is possible, nothing changes |
| `Draw` | a frame, from the current state |
| `Window` | optional: a record with any of `title`, `width`, `height`, `fps`, and `tps`, the ticks per second (by default `fps`) |
| `Sound` | optional: a frame of sound commands. It is an action, so it can compare `x` with `x'` |
| `Music` | optional: a frame of music, from the current state: what is to be heard now |
| `Kept` | optional: the names of the variables to keep from one time to the next, such as `{"best"}` |
| `Effects` | optional: a frame of `Burst`, `Shake` and `Flash`, over a step like `Sound` |

## Input

Each is a set to quantify over, as in `\E keys \in KeysDown({"left", "right"}) : Steer(keys)`.

| | |
|---|---|
| `KeysDown(K)` | which of the keys `K` are down |
| `KeysPressed(K)` | which of them were pressed since the last tick |
| `MousePosition(width, height)` | the pointer, as `<<x, y>>` with `x` in `0..width-1` and `y` in `0..height-1` |

Keys are `"a"` to `"z"`, `"0"` to `"9"`, `"left"`, `"right"`, `"up"`, `"down"`,
`"space"`, `"enter"`, `"tab"`, `"backspace"`, `"shift"`, `"ctrl"`, `"alt"`,
`"mouse_left"`, `"mouse_right"` and `"mouse_middle"`. A gamepad plays the arrows,
`"space"` (its lower button), `"x"`, `"z"` and `"c"` (right, left and upper) and
`"enter"` (start).

## Frames

A frame is a command, a sequence of frames (drawn in order), or a
set of frames (in any order). So `{DrawRectangleRec(b, GOLD) : b \in bricks}` is
already a frame.

## The API is raylib's

[`Studio.tla`](../src/Studio.tla) has raylib's shapes,
text, textures, colours, collisions and some of raymath, by its names, with its
arguments in its order, and a test holds it to `raylib.h`. So
[raylib's cheatsheet](https://www.raylib.com/cheatsheet/cheatsheet.html) is the
reference here too. What differs, differs because this is TLA⁺:

- There are only integers. Lengths are whole pixels and angles whole degrees;
  scale, zoom, roundness and `Lerp`'s amount are in percent, so 150 is 1.5.
- A `Vector2` is `<<x, y>>`, and a texture or sound is the name of its file.
- What goes between a `Begin` and an `End` is a frame inside a frame:
  `Mode2D(camera, frame)` and `ScissorMode(x, y, width, height, frame)`.
- `DrawTextCentered`, `PlayTone` and `PlayTune` are ours.
- Music is not started and stopped: `Music` says what there is to hear.

If you come from elsewhere:

| | raylib | LÖVE | PICO-8 | Here |
|---|---|---|---|---|
| set up | before the loop | `love.load` | `_init` | `Init` |
| update | in the loop | `love.update` | `_update` | `Next` |
| draw | in the loop | `love.draw` | `_draw` | `Draw` |
| held | `IsKeyDown` | `love.keyboard.isDown` | `btn` | `KeysDown` |
| just pressed | `IsKeyPressed` | `love.keypressed` | `btnp` | `KeysPressed` |
| rectangle | `DrawRectangle` | `love.graphics.rectangle` | `rectfill` | `DrawRectangle` |
| picture | `DrawTextureRec` | `love.graphics.draw` | `spr` | `DrawTextureRec` |
| sound | `PlaySound` | `source:play` | `sfx` | `PlaySound` |

Each command has a rule in [`rules.py`](../src/studio/rules.py), one letter for
each argument, which is where to add more of raylib, with a line for the
function itself in [`raylib.c`](../src/raylib.c):

```python
"DrawRectangle": "iiiic",   # four integers and a colour
```

## Two sizes

A 640×360 Pong has far too many states to check. Make the sizes
constants, and give them small values in `Game.cfg`, for `check`, and real ones
in `Game.play.cfg`, for `run`. What you prove holds for the small world, and
the invariants are watched in the big one.

## Three tips

- If two parts of `Next` are both possible, the dice choose between them, so
  give them guards that exclude each other.
- There are only integers, so keep slow things in small units, such as tenths
  of a pixel.
- For a set that shrinks during play, begin with `{<<x, y>> : x \in A, y \in B}`,
  not `A \X B`. TLC keeps the latter as a formula, and `s' = s \ {x \in s : P(x)}`
  then costs twice as much at every step.

## Seen, but no part of the state

A particle is not worth a state. These are played by the clock on the wall, so
a game has as many states with them as without:

```tla
Draw == <<
    ClearBackground(BLACK),
    Smooth("hero", 80, DrawCircle(x, y, 9, GOLD)),   \* glides there in 80 ms
    Animation(120, <<Walk(1), Walk(2), Walk(3)>>)    \* each for 120 ms, for ever
  >>

Effects ==
    IF lives' < lives THEN Shake(8, 300)
    ELSE IF score' > score THEN Burst(<<x, y>>, 20, GOLD, 180, 500) ELSE <<>>
```

In a browser, `Shake` and `Flash` are left out for people who have asked their
system for less motion.

## Levels

A level is a picture made of text. `EXTENDS Studio, Grid`, and:

```tla
Level == <<
    "##########",
    "#@   *   #",
    "#  ####  #",
    "##########" >>

Walls == CellsWith(Level, {"#"})
Init  == \E c \in CellsWith(Level, {"@"}) : man = c

Walk(keys) ==
    \E k \in keys :
        LET to == <<man[1] + Toward[k][1], man[2] + Toward[k][2]>>
        IN  to \notin Walls /\ man' = to

Draw == {DrawRectangleRec(CellRec(c, 32), GRAY) : c \in Walls}
```

**Pictures without files.** A picture can be written in the spec, a letter for each dot, and drawn as large as you like:

```tla
Ghost == << ".ggg.", "gwgwg", "ggggg", "ggggg", "g.g.g" >>
Draw  == DrawPixels(Ghost, x, y, 6, [g |-> VIOLET, w |-> WHITE])
```

A letter that has no colour is see-through. A scale of -6 looks the other way. Other colours are another enemy.

With a sheet of tiles, `DrawTiles("tiles.png", 8, 16, Level, [c \in {"#", "."} |-> IF c = "#" THEN 3 ELSE 0])` draws it whole. `Reachable`
gives what can be walked to, which makes a good invariant: *the door can be reached*.

For a game with many levels, let `Init` allow each of them as a start in the `.cfg` for checking, and
`tgstudio solve --each` says of every level whether it can be done, and in how many steps. See
[Cavern](../examples/Cavern.tla).

## Moving among walls

`EXTENDS Studio, Physics`, and `Move(rec, velocity, solids)` takes a rectangle as far as it can go among other
rectangles, sliding along them. It cannot go through a wall, however fast: the
checker has tried [every small case](../tests/PhysicsTest.tla). A jump is a few lines:

```tla
Tick(keys) ==
    LET fall == IF OnFloor(man, Solids) THEN IF "up" \in keys THEN -9 ELSE 0 ELSE Min(v + 1, 9)
        dx   == IF "right" \in keys THEN 3 ELSE IF "left" \in keys THEN -3 ELSE 0
        to   == Move(man, <<dx, fall>>, Solids)
    IN  man' = to /\ v' = IF to.y = man.y + fall THEN fall ELSE 0
```

Give it the solids that are near, not the whole level: `CellsUnder(rec, size)` has the cells to look in.

## A camera

`Mode2D(Camera2D(offset, target, rotation, zoom), frame)` draws a frame of the world with `target` at the place
`offset` of the window. To follow somebody, without leaving the world:

```tla
View(frame) == Mode2D(Camera2D(<<0, 0>>, <<Clamp(man.x - 320, 0, WorldW - 640), 0>>, 0, 100), frame)
Draw == << ClearBackground(SKYBLUE), View(World), DrawText(score, 10, 10, 20, WHITE) >>
```

What is outside `View` stays where it is, such as the score.

## In 3D

The state of a 3D game need not know of three dimensions. Keep it flat, on a board, and let `Draw` build the world:
`x` goes right, `y` goes up, and `z` comes towards you. Lengths are in hundredths, so a cube of 100 is raylib's cube of 1.

```tla
At(c, up) == <<c[1] * 100, up, c[2] * 100>>
Eye       == Camera3D(<<300, 700, 900>>, <<300, 0, 200>>, <<0, 1, 0>>, 45, CAMERA_PERSPECTIVE)
World     == << DrawPlane(<<300, 0, 200>>, <<800, 600>>, DARKGREEN),
                {DrawCube(At(c, 50), 100, 100, 100, BEIGE) : c \in Walls},
                Smooth("me", 120, DrawSphere(At(man, 40), 40, RED)) >>
Draw      == << ClearBackground(SKYBLUE), Mode3D(Eye, World), DrawText("what is after it lies on top", 10, 10, 20, WHITE) >>
```

- Solids are shaded, so that their sides can be told apart. There are cubes, spheres, cylinders (and cones: a top of 0), planes and triangles.
- `SmoothMode3D` lets the camera glide after somebody. For the view from someone's own eyes, put the camera into his cell and let it look one cell
  ahead: see the [maze](templates.md#a-maze-in-3d-from-your-own-eyes).
- `Turn3D(origin, axis, degrees, frame)` turns a frame. A `DrawBillboard` is a flat picture that faces you, which is the quickest way to put
  characters in. `DrawModel("ship.glb", ...)` shows a model that you made elsewhere.

## Pictures and sounds

Put the files beside the spec, and name them: `DrawTexture("cat.png", x, y, WHITE)`, `PlaySound("purr.wav")`.
A sheet of pictures of one size is one file: `SheetRec(index, columns, width, height)` is the part to draw, and

```tla
Run == Animation(100, [i \in 1..4 |-> DrawTextureRec("cat.png", SheetRec(i - 1, 4, 16, 16), <<x, y>>, WHITE)])
```

is a cat that runs. For a cat that looks the other way, give the part a negative width.

Sounds can do without files. `PlayTone(440, 80)` is a beep, and `PlayToneEx("noise", 800, 100, 200, 50)` a crash: a kind
of wave, that slides from one frequency to another, for so many milliseconds, at half the volume.

## Music

`Sound` is about a step, and `Music` about a state: it says what is to be heard while the game is in it.

```tla
Music == IF phase = "menu" THEN PlayMusicStream("theme.ogg")
         ELSE <<PlayMusicStream("cave.ogg"), SetMusicVolume("cave.ogg", IF paused THEN 20 ELSE 80)>>
```

It goes round and round for as long as it is there, and fades when it is not. A tune needs no file:
`PlayTune(<<MidiNote(60), 0, MidiNote(64)>>, 150, "triangle", 40)`. F7 mutes everything.

## What is kept

`Kept == {"best"}` keeps the variable `best` when the game is closed, or begins again. A new game starts in
a state of `Init`, but with `best` as it was. If the invariants say that this cannot be, as after a change of the
rules, it starts as `Init` says. The state of a game to go on with later can be kept in the same way: name all the variables.

To the checker, a best score makes a new state of each old one. Leave it out of the `VIEW`, as
[Snake](../examples/Snake.tla) does.

A program keeps it in the user's data folder, and a page in the browser, by the name of the game.

## When it is slow

A tick and its picture should take a few milliseconds. When they do not:

- Look for something worked out again for each of many things. Give it a name in a `LET`, or, if it
  never changes, make it an operator without arguments: such are worked out once.
- A table is quicker than a search: `Near == [c \in Cells(9, 9) |-> Beside(c) \ Walls]`, and then `Near[c]`.
- To check sooner, make the world smaller, count in larger steps, and leave out of the state what
  does not matter (`VIEW` in the `.cfg`). `Smooth` hides that a step is large: Cavern moves in steps of
  8 pixels, 20 times a second, and nobody sees it.

In the browser it is the tick that is slow, not the picture: a tick takes several times as long there
as on the desktop, and longer still on a phone, while a frame of a thousand commands is drawn in a
millisecond or two. So lower `tps` in `Window` before you leave out something to draw.

## When something is wrong

The studio shows the line. While you play, F1 shows the state, F4 goes back in time, and F3 goes on a tick at a
time. To see more, put it on the screen: `DrawText(anything, 10, 10, 10, RED)` writes any value.
