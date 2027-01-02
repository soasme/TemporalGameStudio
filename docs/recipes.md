# Small pieces

For how a game feels, and for whole mechanics, there are [280 recipes to play](https://temporalgamestudio.julin.ai/recipes/).
Here are the plain pieces that games are put together from. Each is the inside of a game: paste it between `EXTENDS Studio` and `====`, in the
[playground](https://temporalgamestudio.julin.ai/new/) or in a file of your own, and play it. Then take the part you need.
The tests of the studio play every one of them.

## Moving

### Speed up and slow down

A speed is one more variable, and what it changes by is the feel of the thing. Count in tenths of a pixel, as there are
only whole numbers.

```tla
VARIABLES x, v
Init == x = 3000 /\ v = 0
Next == \E keys \in KeysDown({"left", "right"}) :
    LET push == (IF "right" \in keys THEN 6 ELSE 0) - (IF "left" \in keys THEN 6 ELSE 0)
        \* Without a push, friction: a little nearer to standing still.
        next == IF push # 0 THEN Clamp(v + push, -70, 70) ELSE v - 3 * Sign(v)
    IN  /\ v' = IF push = 0 /\ Abs(v) < 3 THEN 0 ELSE next
        /\ x' = Clamp(x + v, 0, 6000)
Draw == <<ClearBackground(RAYWHITE), DrawCircle(x \div 10 + 20, 240, 20, BLUE)>>
```

### In eight ways, as fast across as along

```tla
VARIABLE at
Init == at = <<3200, 2400>>
Next == \E keys \in KeysDown({"left", "right", "up", "down"}) :
    LET dx   == (IF "right" \in keys THEN 1 ELSE 0) - (IF "left" \in keys THEN 1 ELSE 0)
        dy   == (IF "down" \in keys THEN 1 ELSE 0) - (IF "up" \in keys THEN 1 ELSE 0)
        step == IF dx # 0 /\ dy # 0 THEN 28 ELSE 40       \* 40 divided by the root of 2
    IN  at' = <<Wrap(at[1] + step * dx, 0, 6400), Wrap(at[2] + step * dy, 0, 4800)>>    \* out at one side, in at the other
Draw == <<ClearBackground(BLACK), DrawCircle(at[1] \div 10, at[2] \div 10, 12, SKYBLUE)>>
```

### A cell at a time

Turn-based games, and many that are not, are easier on a board. `Smooth` hides the jumps.

```tla
VARIABLE at
Way  == [left |-> <<-1, 0>>, right |-> <<1, 0>>, up |-> <<0, -1>>, down |-> <<0, 1>>]
Init == at = <<5, 5>>
Next == \E taps \in KeysPressed(DOMAIN Way) : \E k \in taps :
    at' = <<Clamp(at[1] + Way[k][1], 0, 9), Clamp(at[2] + Way[k][2], 0, 9)>>
Draw == <<ClearBackground(DARKGREEN), Smooth("me", 90, DrawRectangle(at[1] * 48, at[2] * 48, 46, 46, GOLD))>>
```

### Follow the mouse

```tla
VARIABLE at
Init == at = <<320, 240>>
Next == \E m \in MousePosition(640, 480) :
    at' = <<at[1] + (m[1] - at[1]) \div 8, at[2] + (m[2] - at[2]) \div 8>>    \* an eighth of the way, each tick
Draw == <<ClearBackground(RAYWHITE), DrawCircleV(at, 16, MAROON)>>
```

## Time

### A cooldown

A timer is a number that goes down.

```tla
VARIABLES wait, shots
Init == wait = 0 /\ shots = 0
Next == \E keys \in KeysDown({"space"}) :
    IF "space" \in keys /\ wait = 0
    THEN shots' = shots + 1 /\ wait' = 20
    ELSE wait' = Max(0, wait - 1) /\ UNCHANGED shots
Draw == <<ClearBackground(BLACK), DrawText(shots, 20, 20, 40, WHITE), DrawRectangle(20, 80, 10 * wait, 10, RED)>>
```

### Something now and then

Let the dice say when, but not too rarely: a clock forces it. A checker looks at every way that it can come.

```tla
VARIABLES clock, drops
Init == clock = 0 /\ drops = <<>>
Next ==
    \/ clock < 90 /\ clock' = clock + 1 /\ UNCHANGED drops
    \/ clock > 30 /\ clock' = 0 /\ \E x \in {40 * i : i \in 1..15} : drops' = Append(drops, x)
Draw == <<ClearBackground(DARKBLUE), [i \in DOMAIN drops |-> DrawCircle(drops[i], 460 - (i % 12) * 30, 12, SKYBLUE)]>>
```

### Seldom

`\/` gives each way that is possible the same chance. For a chance of one in fifty, roll:

```tla
VARIABLES n, lucky
Init == n = 0 /\ lucky = 0
Next == \E roll \in 1..50 :
    n' = n + 1 /\ lucky' = IF roll = 1 THEN lucky + 1 ELSE lucky
Draw == <<ClearBackground(RAYWHITE), DrawText(<<lucky, "of", n>>, 20, 20, 30, DARKGRAY)>>
```

## Many things

### Shots

A set holds as many as there are, and a set of steps moves them all. What is left out of it is gone.

```tla
VARIABLES ship, shots
Init == ship = 320 /\ shots = {}
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"space"}) :
    /\ ship' = Clamp(ship + (IF "right" \in keys THEN 6 ELSE 0) - (IF "left" \in keys THEN 6 ELSE 0), 20, 620)
    /\ shots' = {<<s[1], s[2] - 10>> : s \in {s \in shots : s[2] > 0}}
                \cup (IF "space" \in taps THEN {<<ship, 420>>} ELSE {})
Draw == <<ClearBackground(BLACK), {DrawRectangle(s[1] - 2, s[2], 4, 12, YELLOW) : s \in shots},
          DrawTriangle(<<ship, 420>>, <<ship - 16, 455>>, <<ship + 16, 455>>, SKYBLUE)>>
```

### Enemies that walk to and fro

Each is a record in a sequence, and `[i \in DOMAIN foes |-> ...]` says what becomes of each.

```tla
VARIABLE foes
Init == foes = [i \in 1..4 |-> [x |-> 100 * i, dx |-> IF i % 2 = 0 THEN 2 ELSE -3]]
Next == foes' = [i \in DOMAIN foes |->
    LET f == foes[i]  x == f.x + f.dx
    IN  IF x \in 0..600 THEN [f EXCEPT !.x = x] ELSE [f EXCEPT !.dx = -@]]
Draw == <<ClearBackground(RAYWHITE), [i \in DOMAIN foes |-> DrawRectangle(foes[i].x, 60 * i, 40, 40, MAROON)]>>
```

### Enemies that find their way

How far is each cell from you? Work that out once a move, and they need only step down.

```tla
VARIABLES me, foe
Map   == <<"..........", ".####.###.", ".#..#...#.", ".#.##.#.#.", "......#...">>
Open  == {<<x, y>> \in (1..10) \X (1..5) : SubSeq(Map[y], x, x) = "."}
Near(c) == {<<c[1] - 1, c[2]>>, <<c[1] + 1, c[2]>>, <<c[1], c[2] - 1>>, <<c[1], c[2] + 1>>} \cap Open
RECURSIVE Spread(_, _, _)
\* The cells that are first come to in n steps, and all further ones, as a function to how far they are.
Spread(edge, seen, n) ==
    IF edge = {} THEN <<>>
    ELSE LET next == (UNION {Near(c) : c \in edge}) \ seen
         IN  [c \in edge |-> n] @@ Spread(next, seen \cup next, n + 1)
Far(from) == Spread({from}, {from}, 0)
Init == me = <<1, 1>> /\ foe = <<10, 5>>
Next == \E taps \in KeysPressed({"left", "right", "up", "down"}) : \E k \in taps :
    LET to == CASE k = "left" -> <<me[1] - 1, me[2]>> [] k = "right" -> <<me[1] + 1, me[2]>>
                [] k = "up" -> <<me[1], me[2] - 1>> [] OTHER -> <<me[1], me[2] + 1>>
        far == Far(to)
    IN  /\ to \in Open /\ me' = to
        /\ foe' \in IF foe = to THEN {foe} ELSE {c \in Near(foe) : far[c] < far[foe]}
Draw == <<ClearBackground(DARKBROWN), {DrawRectangle(c[1] * 48, c[2] * 48, 47, 47, BEIGE) : c \in Open},
          Smooth("foe", 120, DrawCircle(foe[1] * 48 + 24, foe[2] * 48 + 24, 18, RED)),
          Smooth("me", 120, DrawCircle(me[1] * 48 + 24, me[2] * 48 + 24, 18, BLUE))>>
```

### A shuffled deck

There is no need to shuffle. Draw a card that is still there, and the dice decide which.

```tla
VARIABLES deck, hand
Init == deck = 1..52 /\ hand = <<>>
Next == \E taps \in KeysPressed({"space"}) :
    /\ "space" \in taps /\ Len(hand) < 5
    /\ \E c \in deck : hand' = Append(hand, c) /\ deck' = deck \ {c}
Draw == <<ClearBackground(DARKGREEN), DrawText("space: draw a card", 20, 20, 20, WHITE),
          [i \in DOMAIN hand |-> <<DrawRectangle(90 * i, 100, 80, 110, WHITE), DrawText(hand[i], 90 * i + 10, 110, 30, BLACK)>>]>>
```

## Around the game

### A title, the game, and the end

A scene is a value of a variable. Give each its own part of `Next` and of `Draw`.

```tla
VARIABLES scene, score, left
Init == scene = "title" /\ score = 0 /\ left = 0
Space(taps) == "space" \in taps
Next == \E taps \in KeysPressed({"space"}) :
    CASE scene = "title" -> Space(taps) /\ scene' = "play" /\ score' = 0 /\ left' = 180
      [] scene = "play"  -> /\ score' = score + (IF Space(taps) THEN 1 ELSE 0)
                            /\ left' = left - 1
                            /\ scene' = IF left = 1 THEN "end" ELSE "play"
      [] OTHER           -> Space(taps) /\ scene' = "title" /\ UNCHANGED <<score, left>>
Draw == <<
    ClearBackground(DARKPURPLE),
    CASE scene = "title" -> DrawTextCentered("press space to begin", 320, 220, 30, WHITE)
      [] scene = "play"  -> <<DrawTextCentered("space! space!", 320, 200, 30, GOLD), DrawRectangle(0, 470, left * 4, 10, LIME)>>
      [] OTHER           -> DrawTextCentered("you pressed it " \o ToString(score) \o " times", 320, 220, 30, WHITE) >>
```

### A menu

```tla
VARIABLES at, chosen
Items == <<"new game", "options", "quit">>
Init == at = 1 /\ chosen = ""
Next == \E taps \in KeysPressed({"up", "down", "enter"}) :
    /\ at' = Wrap(at + (IF "down" \in taps THEN 1 ELSE 0) - (IF "up" \in taps THEN 1 ELSE 0), 1, Len(Items) + 1)
    /\ chosen' = IF "enter" \in taps THEN Items[at] ELSE chosen
Draw == <<ClearBackground(BLACK), [i \in DOMAIN Items |-> DrawText(Items[i], 240, 160 + 40 * i, 30, IF i = at THEN GOLD ELSE GRAY)],
          DrawText(chosen, 20, 440, 20, LIME)>>
```

### A best score that is kept

```tla
VARIABLES score, best
Kept == {"best"}
Init == score = 0 /\ best = 0
Next == \E taps \in KeysPressed({"space", "enter"}) :
    /\ score' = IF "enter" \in taps THEN 0 ELSE IF "space" \in taps THEN score + 1 ELSE score
    /\ best' = Max(best, score')
Draw == <<ClearBackground(RAYWHITE), DrawText(<<"score", score, "best", best>>, 20, 20, 30, DARKBLUE)>>
```

### A button to click

```tla
VARIABLE n
Button == Rectangle(220, 200, 200, 60)
Init == n = 0
Next == \E taps \in KeysPressed({"mouse_left"}), at \in MousePosition(640, 480) :
    n' = IF "mouse_left" \in taps /\ CheckCollisionPointRec(at, Button) THEN n + 1 ELSE n
Draw == <<ClearBackground(RAYWHITE), DrawRectangleRounded(Button, 40, 8, SKYBLUE), DrawTextCentered(n, 320, 215, 30, WHITE)>>
```

## Seeing

### A walker drawn in the spec

Two pictures, one for each step, and a scale below 0 when he looks to the left.

```tla
VARIABLES x, side
Init == x = 300 /\ side = 1
Next == \E keys \in KeysDown({"left", "right"}) :
    LET go == (IF "right" \in keys THEN 1 ELSE 0) - (IF "left" \in keys THEN 1 ELSE 0)
    IN  x' = x + 3 * go /\ side' = IF go = 0 THEN side ELSE go
Body  == << "..rrr..", ".rrrrr.", "..sks..", "..sss..", ".rbbrr.", "s.bbb.s" >>
Legs  == << <<"..b.b..", ".kk.kk.">>, <<"...bb..", "...kkk.">> >>
Paint == [r |-> RED, s |-> BEIGE, k |-> DARKBROWN, b |-> DARKBLUE]
Draw  == <<ClearBackground(SKYBLUE), DrawPixels(Body \o Legs[1 + ((x \div 12) % 2)], x, 200, 8 * side, Paint)>>
```

### A camera that follows, in a world larger than the window

```tla
VARIABLE x
World == 3000
Init == x = 100
Next == \E keys \in KeysDown({"left", "right"}) :
    x' = Clamp(x + (IF "right" \in keys THEN 8 ELSE 0) - (IF "left" \in keys THEN 8 ELSE 0), 0, World)
Left == Clamp(x - 320, 0, World - 640)      \* of what is seen
Draw == <<
    ClearBackground(SKYBLUE),
    \* What is far away goes by more slowly.
    Mode2D(Camera2D(<<0, 0>>, <<Left \div 3, 0>>, 0, 100), {DrawTriangle(<<i * 300, 200>>, <<i * 300 - 200, 400>>, <<i * 300 + 200, 400>>, DARKBLUE) : i \in 0..6}),
    Mode2D(Camera2D(<<0, 0>>, <<Left, 0>>, 0, 100), <<DrawRectangle(0, 400, World, 80, DARKGREEN),
        {DrawRectangle(i * 200, 340, 20, 60, BROWN) : i \in 0..15}, DrawCircle(x, 380, 20, RED)>>),
    DrawText(x, 10, 10, 20, WHITE) >>
```

### Only what is near can be seen

```tla
VARIABLE at
Init == at = <<10, 7>>
Next == \E taps \in KeysPressed({"left", "right", "up", "down"}) : \E k \in taps :
    at' = CASE k = "left" -> <<Max(0, at[1] - 1), at[2]>> [] k = "right" -> <<Min(19, at[1] + 1), at[2]>>
            [] k = "up" -> <<at[1], Max(0, at[2] - 1)>> [] OTHER -> <<at[1], Min(14, at[2] + 1)>>
Light(c) == Max(0, 230 - 45 * Max(Abs(c[1] - at[1]), Abs(c[2] - at[2])))
Draw == <<ClearBackground(BLACK),
          {LET l == Light(c) IN DrawRectangle(c[1] * 32, c[2] * 32, 31, 31, <<l, (l * 8) \div 10, l \div 2>>) : c \in {c \in (0..19) \X (0..14) : Light(c) > 0}},
          DrawCircle(at[1] * 32 + 16, at[2] * 32 + 16, 10, RED)>>
```

### A 3D camera that goes round

There is no sine in whole numbers, but there is `Turn3D`: turn the world instead.

```tla
VARIABLE angle
Init == angle = 0
Next == \E keys \in KeysDown({"left", "right"}) :
    angle' = (angle + (IF "right" \in keys THEN 2 ELSE 0) - (IF "left" \in keys THEN 2 ELSE 0)) % 360
Eye == Camera3D(<<0, 400, 700>>, <<0, 50, 0>>, <<0, 1, 0>>, 45, CAMERA_PERSPECTIVE)
Draw == <<ClearBackground(RAYWHITE), Mode3D(Eye, Turn3D(<<0, 0, 0>>, <<0, 1, 0>>, angle,
          <<DrawGrid(10, 100), DrawCube(<<-120, 50, 0>>, 100, 100, 100, RED), DrawCylinder(<<120, 0, 0>>, 0, 60, 150, 20, LIME)>>))>>
```

### A fall in 3D, with a shadow

A shadow says where a thing will land. Without one, nobody can jump in 3D.

```tla
VARIABLES x, y, v
Init == x = 0 /\ y = 0 /\ v = 0
Next == \E keys \in KeysDown({"left", "right", "space"}) :
    /\ x' = Clamp(x + (IF "right" \in keys THEN 10 ELSE 0) - (IF "left" \in keys THEN 10 ELSE 0), -300, 300)
    /\ v' = IF y > 0 THEN v - 2 ELSE IF "space" \in keys THEN 30 ELSE 0
    /\ y' = Max(0, y + v')
Eye == Camera3D(<<0, 350, 800>>, <<0, 100, 0>>, <<0, 1, 0>>, 45, CAMERA_PERSPECTIVE)
Draw == <<ClearBackground(SKYBLUE), Mode3D(Eye, <<DrawPlane(<<0, 0, 0>>, <<800, 400>>, LIME),
          DrawCylinder(<<x, 0, 0>>, 30, 30, 2, 20, DARKGREEN), DrawSphere(<<x, y + 40, 0>>, 40, ORANGE)>>)>>
```

## Feel

### A hit that is felt

Draw the thing white for a moment, shake, and let it burst. Only the moment is state.

```tla
VARIABLES hp, flash
Init == hp = 5 /\ flash = 0
Next == \E taps \in KeysPressed({"space"}) :
    IF "space" \in taps /\ hp > 0 THEN hp' = hp - 1 /\ flash' = 6 ELSE flash' = Max(0, flash - 1) /\ UNCHANGED hp
Draw == <<ClearBackground(DARKGRAY),
          IF hp > 0 THEN DrawRectangle(270, 190, 100, 100, IF flash > 0 THEN WHITE ELSE MAROON) ELSE <<>>,
          DrawRectangle(270, 170, 20 * hp, 8, LIME)>>
Effects == IF hp' < hp THEN <<Shake(4 + 2 * (5 - hp'), 200), Burst(<<320, 240>>, IF hp' = 0 THEN 80 ELSE 12, MAROON, 300, 500)>> ELSE <<>>
Sound == IF hp' < hp THEN PlayToneEx("noise", 1200, 200, IF hp' = 0 THEN 500 ELSE 120, 70) ELSE <<>>
```

### Jumps that forgive

Good platformers let you jump a moment after the edge, and remember a press from a moment before you land. Two timers.

```tla
VARIABLES y, v, late, early      \* late: since he stood. early: since the press
Init == y = 0 /\ v = 0 /\ late = 9 /\ early = 9
Next == \E taps \in KeysPressed({"space"}) :
    LET press == IF "space" \in taps THEN 0 ELSE Min(9, early + 1)
        stood == IF y = 0 THEN 0 ELSE Min(9, late + 1)
        jumps == press < 6 /\ stood < 6
        up    == IF jumps THEN 14 ELSE v - 1
    IN  /\ y' = Max(0, y + up)
        /\ v' = IF y' = 0 THEN 0 ELSE up
        /\ late' = IF jumps THEN 9 ELSE stood
        /\ early' = IF jumps THEN 9 ELSE press
Draw == <<ClearBackground(RAYWHITE), DrawRectangle(0, 400, 640, 80, BEIGE), DrawRectangle(300, 360 - y, 40, 40, DARKBLUE)>>
```
