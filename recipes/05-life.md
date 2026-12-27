# Life in things

Plain shapes that move well are better than fine ones that do not.

## Squash and stretch
A box that is flat when it lands and long when it leaps is alive.

Change the drawing and never the body. Keep the area: what is wider is lower. And do it from the feet, or he sinks into the floor.

Also: deformation, jelly, landing.

```tla
With == 1
VARIABLES y, v, flat      \* flat: from -12, long, to 24, flat
Init == y = 0 /\ v = 0 /\ flat = 0
Next == \E taps \in KeysPressed({"space"}) :
    LET up == IF y = 0 THEN (IF "space" \in taps THEN 16 ELSE 0) ELSE v - 1  land == y > 0 /\ y + up <= 0
    IN  /\ y' = Max(0, y + up) /\ v' = (IF y + up <= 0 THEN 0 ELSE up)
        /\ flat' = IF land THEN 24 ELSE IF up = 16 THEN -12 ELSE Approach(flat, 0, 2)
Draw == LET w == 60 + 2 * With * flat  h == (60 * 60) \div w IN
    <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawRectangleRounded(Rectangle(320 - w \div 2, 300 - y - h, w, h), 40, 8, ORANGE), DrawCircle(330, 300 - y - (h * 2) \div 3, 5, WHITE), DrawCircle(346, 300 - y - (h * 2) \div 3, 5, WHITE), Say("space")>>
```

## What hangs behind
Hair, capes and tails arrive a little later.

A chain of points, each going a third of the way to the one before it. Four lines of rule, and a cloth with a will of its own.

Also: follow-through, secondary motion, scarf, tail, chain.

```tla
VARIABLES x, tail
Init == x = 320 /\ tail = [i \in 1..7 |-> <<3200, 2600>>]      \* tenths
Next == \E keys \in KeysDown({"left", "right"}) :
    LET to == Wrap(x + 6 * Axis(keys, "left", "right"), 0, 640)
        jump == Abs(to - x) > 100
        Ahead(i) == IF i = 1 THEN <<10 * to, 2700>> ELSE tail[i - 1]
    IN  x' = to /\ tail' = [i \in 1..7 |-> IF jump THEN <<10 * to, 2700>> ELSE <<tail[i][1] + ((Ahead(i)[1] - tail[i][1]) * 2) \div 5, tail[i][2] + (Ahead(i)[2] + 45 - tail[i][2]) \div 3>>]
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), [i \in 1..7 |-> DrawCircle(tail[i][1] \div 10, tail[i][2] \div 10, 11 - i, RED)], DrawHero(x, 300, 1, IF (x \div 14) % 2 = 0 THEN "run1" ELSE "run2"), Say("run, and stop")>>
```

## Arrive softly
Things come quickly and settle slowly.

A straight line from here to there looks like a number that changes. Ease out for what arrives, ease in for what leaves, and go a little too far for joy.

Also: easing, tween, ease out, curves.

```tla
VARIABLE t
Init == t = 0
Next == t' = (t + 1) % 150
Row(n, name, x) == <<DrawText(name, 20, 34 + 74 * n, 20, GRAY), DrawRectangle(150, 60 + 74 * n, 420, 2, <<80, 84, 130>>), DrawThing("gem", 150 + x, 60 + 74 * n, 5)>>
Draw == LET s == Min(t, 60) IN <<Room, Row(0, "straight", 7 * s), Row(1, "EaseOut", EaseOut(0, 420, t, 60)), Row(2, "EaseIn", EaseIn(0, 420, t, 60)), Row(3, "EaseBack", EaseBack(0, 420, t, 60))>>
```

## Lean into it
The body shows where the speed goes.

Turn it a few degrees into the push, and let it come back by itself. Too much is a comedy, which may be what you need.

Also: tilt, banking, acceleration lean.

```tla
With == 1
VARIABLES x, v, lean
Init == x = 3200 /\ v = 0 /\ lean = 0
Next == \E keys \in KeysDown({"left", "right"}) :
    LET go == Axis(keys, "left", "right")
    IN  v' = Approach(v, 70 * go, 4) /\ x' = Wrap(x + v, 0, 6400) /\ lean' = Approach(lean, 14 * go - v \div 12, 1)
Draw == <<Field, DrawRectanglePro(Rectangle(x \div 10, 300, 70, 90), <<35, 90>>, With * lean, RED), DrawRectanglePro(Rectangle(x \div 10, 300, 50, 26), <<25, 82>>, With * lean, SKYBLUE), DrawCircle(x \div 10 - 22, 300, 12, BLACK), DrawCircle(x \div 10 + 22, 300, 12, BLACK), Say("drive, and brake")>>
```

## Hold the picture that says it
One pose, kept for a moment, is worth ten that go by.

Draw the moment of the blow first and hold it longest. What is between may be left out. Try it with everything black: is it still clear?

Also: smear, held pose, key frame, silhouette.

```tla
VARIABLES t, dark
Init == t = 0 /\ dark = FALSE
Next == \E taps \in KeysPressed({"space", "x"}) :
    t' = (IF "space" \in taps /\ t = 0 THEN 1 ELSE IF t = 0 \/ t = 40 THEN 0 ELSE t + 1) /\ dark' = (IF "x" \in taps THEN ~dark ELSE dark)
Pose == IF t = 0 THEN 1 ELSE IF t < 8 THEN 2 ELSE IF t < 28 THEN 3 ELSE 1      \* stand, wind up, strike
C(c) == IF dark THEN BLACK ELSE c
Draw == <<ClearBackground(IF dark THEN RAYWHITE ELSE <<44, 46, 74>>), DrawRectangle(0, 300, 640, 60, C(BROWN)),
          CASE Pose = 1 -> <<DrawRectangle(290, 200, 40, 100, C(LIME)), DrawRectangle(330, 230, 8, 60, C(LIGHTGRAY))>>
            [] Pose = 2 -> <<DrawRectanglePro(Rectangle(290, 300, 40, 90), <<20, 90>>, -20, C(LIME)), DrawRectanglePro(Rectangle(250, 230, 100, 8), <<100, 4>>, 40, C(LIGHTGRAY))>>
            [] OTHER -> <<DrawRectanglePro(Rectangle(360, 300, 40, 90), <<20, 90>>, 30, C(LIME)), DrawRectanglePro(Rectangle(390, 240, 150, 12), <<0, 6>>, 10, C(WHITE)), IF t < 12 THEN DrawRing(<<390, 240>>, 110, 150, -100, 10, 20, <<255, 255, 255, 90>>) ELSE <<>>>>,
          Say("space strikes, x makes it black")>>
```

## Alive when nothing happens
He breathes, he looks about, he gets bored.

A slow breath always. After some seconds without a key, something more. The first key ends it at once.

Also: idle animation, breathing, fidget.

```tla
VARIABLES idle, x
Init == idle = 0 /\ x = 320
Next == \E keys \in KeysDown({"left", "right"}) :
    x' = Clamp(x + 4 * Axis(keys, "left", "right"), 20, 620) /\ idle' = IF keys # {} THEN 0 ELSE IF idle = 720 THEN 121 ELSE idle + 1
Draw == LET breath == (Sin(idle * 5) * 2) \div 1000  looks == IF idle \in 240..300 THEN -1 ELSE 1  hops == IF idle \in 480..520 THEN ((idle - 480) * (520 - idle)) \div 20 ELSE 0 IN
    <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(x, 300 - hops + breath, looks, IF idle = 0 THEN (IF (x \div 12) % 2 = 0 THEN "run1" ELSE "run2") ELSE IF hops > 0 THEN "jump" ELSE "stand"),
      IF idle > 600 THEN DrawText("z z", x + 20, 240 - (idle % 30) \div 3, 20, WHITE) ELSE <<>>, Say("do nothing for a while")>>
```

## Eyes that see you
What looks at you matters.

Put the pupil a little towards the nearest thing of interest, and not all the way. It is one line, and people will say that he is clever.

Also: look at, googly eyes, gaze.

```tla
VARIABLE at
Init == at = <<320, 300>>
Next == \E m \in MousePosition(640, 360) : at' = m
Eye(x, y, r) == <<DrawCircle(x, y, r, WHITE), DrawCircleV(StepTo(<<x, y>>, at, r \div 2), r \div 2, BLACK)>>
Draw == <<Night, {DrawEllipse(110 + 140 * i, 330, 62, 100 + 20 * (i % 2), <<LIME, ORANGE, VIOLET, SKYBLUE>>[i + 1]) : i \in 0..3}, {<<Eye(88 + 140 * i, 270 - 20 * (i % 2), 18), Eye(132 + 140 * i, 270 - 20 * (i % 2), 18)>> : i \in 0..3}, DrawThing("coin", at[1], at[2], 3), Say("move the coin")>>
```

## Dust at the feet
The ground answers a landing, a start and a turn.

A few puffs, more of them the harder the fall was, and gone in a third of a second. On snow they are white, and in water they are a splash.

Also: landing dust, footsteps, particles.

```tla
VARIABLES x, y, v, side
Init == x = 320 /\ y = 0 /\ v = 0 /\ side = 1
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"space"}) :
    LET go == Axis(keys, "left", "right")  up == IF y = 0 THEN (IF "space" \in taps THEN 15 ELSE 0) ELSE v - 1
    IN  x' = Clamp(x + 5 * go, 20, 620) /\ side' = (IF go = 0 THEN side ELSE go) /\ y' = Max(0, y + up) /\ v' = IF y + up <= 0 THEN 0 ELSE up
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(x, 300 - y, side, IF y > 0 THEN "jump" ELSE IF (x \div 14) % 2 = 0 THEN "run1" ELSE "run2"), Say("jump, land, and turn")>>
Effects == IF y > 0 /\ y' = 0 THEN Burst(<<x, 298>>, 4 + Abs(v), BEIGE, 130, 320) ELSE IF y = 0 /\ (y' > 0 \/ side' # side) THEN Burst(<<x, 298>>, 5, BEIGE, 80, 260) ELSE <<>>
```

## The grass bends
The still parts of the world move a little, and make way.

Let grass sway by a slow sine, each blade a little later than the last, and lean away from whoever walks through it. Pale and slow, so that nobody takes it for a danger.

Also: interactive foliage, vegetation.

```tla
VARIABLES x, t
Init == x = 100 /\ t = 0
Next == \E keys \in KeysDown({"left", "right"}) : x' = Clamp(x + 4 * Axis(keys, "left", "right"), 10, 630) /\ t' = (t + 1) % 720
Blade(i) == LET at == 8 * i  near == at - x  push == IF Abs(near) < 30 THEN (Sign(near) * (30 - Abs(near))) \div 2 ELSE 0
                sway == (Sin(2 * t + 25 * i) * 4) \div 1000 IN DrawTriangle(<<at - 3, 302>>, <<at + 3, 302>>, <<at + sway + push, 270 + Abs(push) \div 2 - Scatter(i) \div 12>>, <<70, 170, 90>>)
Draw == <<Meadow, DrawHero(x, 302, 1, IF (x \div 12) % 2 = 0 THEN "run1" ELSE "run2"), {Blade(i) : i \in 0..80}, DrawRectangle(0, 300, 640, 60, <<96, 170, 100>>), Say("walk through the grass")>>
```

## Legs that go with the ground
The feet do not slide, however fast he is.

Choose the picture of the walk by the distance that was gone, and not by the time. Slow or quick, a foot that is down stays where it is.

Also: walk cycle, foot sliding, stride.

```tla
With == 1
VARIABLES x, t
Init == x = 100 /\ t = 0
Next == \E keys \in KeysDown({"left", "right", "x"}) : t' = (t + 1) % 240 /\ x' = Wrap(x + Axis(keys, "left", "right") * (IF "x" \in keys THEN 6 ELSE 1), 0, 640)
Draw == LET step == IF With = 1 THEN x \div 12 ELSE t \div 6 IN
    <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), {DrawRectangle(24 * i, 308, 12, 4, <<90, 60, 50>>) : i \in 0..26}, DrawHero(x, 300, 1, IF step % 2 = 0 THEN "run1" ELSE "run2"), Say("walk slowly, then hold x and run")>>
```

## It wobbles
Push it, and it swings past where it was, and comes to rest.

A spring is two lines: the speed is pulled towards the middle, and loses a tenth in every tick. Use it for signs, for jelly, for menus.

Also: spring, damped oscillation, jiggle.

```tla
Stiff == 12    \* percent
Loss  == 8     \* percent
VARIABLES at, v
Init == at = 0 /\ v = 0
Next == \E taps \in KeysPressed({"space"}) :
    LET now == ((v - (at * Stiff) \div 100) * (100 - Loss)) \div 100 + (IF "space" \in taps THEN 400 ELSE 0)
    IN  v' = now /\ at' = Clamp(at + now, -3000, 3000)
Draw == <<Room, DrawRectangle(316, 190, 8, 170, BROWN), DrawRectanglePro(Rectangle(320, 200, 220, 80), <<110, 80>>, at \div 100, BEIGE), DrawRectanglePro(Rectangle(320, 200, 160, 8), <<80, 44>>, at \div 100, BROWN), Say("space knocks on the sign")>>
```

## Letters that come one by one
Text is spoken, not shown.

Show one letter more every other tick, stop at a full stop, and let a key show all of it at once. Who reads quickly must never wait.

Also: typewriter text, text crawl, dialogue.

```tla
Text == "The bridge is out. You will have to go through the old mine..."
VARIABLES n, wait
Init == n = 0 /\ wait = 0
Next == \E taps \in KeysPressed({"space"}) :
    IF "space" \in taps THEN n' = (IF n < Len(Text) THEN Len(Text) ELSE 0) /\ wait' = 0
    ELSE IF wait > 0 THEN wait' = wait - 1 /\ UNCHANGED n
    ELSE n' = Min(n + 1, Len(Text)) /\ wait' = IF n < Len(Text) /\ SubSeq(Text, n + 1, n + 1) = "." THEN 20 ELSE 2
Draw == <<Night, DrawHero(70, 262, 1, IF wait = 1 THEN "jump" ELSE "stand"), DrawRectangleRounded(Rectangle(20, 266, 600, 80), 20, 6, WHITE), DrawText(SubSeq(Text, 1, Min(n, 38)), 40, 280, 20, BLACK), DrawText(SubSeq(Text, 39, n), 40, 308, 20, BLACK), Say("space shows all of it")>>
Sound == IF n' = n + 1 /\ n' % 2 = 0 THEN PlayToneEx("square", 300 + 2 * Scatter(n), 300, 30, 15) ELSE <<>>
```

## One after the other
A row of things that pops up together is a table. One by one, it is a treat.

Start each a few ticks after the last, and let each go a little too far. The whole must be over in half a second.

Also: stagger, cascade, list animation.

```tla
With == 1
VARIABLE t
Init == t = 0
Next == \E taps \in KeysPressed({"space"}) : t' = IF "space" \in taps THEN 0 ELSE Min(t + 1, 120)
Draw == <<Room, {LET s == Clamp(t - With * 5 * i, 0, 20)  size == IF s = 0 THEN 0 ELSE EaseBack(0, 70, s, 20) IN
          <<DrawRectangleRounded(Rectangle(80 + 80 * (i % 7) - size \div 2, 130 + 90 * (i \div 7) - size \div 2, size, size), 30, 6, <<90, 96, 150>>), IF s > 8 THEN DrawThing(<<"coin", "gem", "key", "star", "heart", "potion", "bomb">>[1 + (i % 7)], 80 + 80 * (i % 7), 130 + 90 * (i \div 7), 4) ELSE <<>>>> : i \in 0..13}, Say("space shows them again")>>
```

## Water
A line that goes up and down, and whatever is on it.

Two sines of different length are enough for a sea. Take the height for the boat at its two ends, and its tilt comes for nothing.

Also: waves, sine, ocean, floating.

```tla
VARIABLES t, x
Init == t = 0 /\ x = 200
Next == \E keys \in KeysDown({"left", "right"}) : t' = (t + 1) % 720 /\ x' = Clamp(x + 3 * Axis(keys, "left", "right"), 60, 580)
Sea(a) == 220 + (Sin(a + 2 * t) * 14) \div 1000 + (Sin(2 * a - 3 * t) * 6) \div 1000
Draw == LET tilt == Sea(x + 30) - Sea(x - 30) IN
    <<ClearBackground(<<250, 200, 150>>), DrawCircle(480, 200, 50, <<255, 236, 170>>), DrawRectanglePro(Rectangle(x, Sea(x), 6, 80), <<3, 90>>, tilt, BROWN), DrawRectanglePro(Rectangle(x, Sea(x), 54, 46), <<0, 86>>, tilt, WHITE), DrawRectanglePro(Rectangle(x, Sea(x), 90, 22), <<45, 12>>, tilt, MAROON),
      {DrawRectangle(8 * i, Sea(8 * i), 8, 200, <<40, 110, 170, 220>>) : i \in 0..79}, Say("sail")>>
```

## Fire
A few circles that rise and shrink, and nobody asks further.

Each spark has an age that goes round. Its place is worked out from it, so the state is a single number.

Also: flame, particles, campfire.

```tla
VARIABLE t
Init == t = 0
Next == t' = (t + 1) % 400
Spark(i) == LET age == (t + 10 * i) % 40 IN <<320 + (Sin(age * 14 + 90 * i) * (6 + age \div 2)) \div 1000, 290 - (age * 7) \div 2, Max(1, 26 - (age * 5) \div 8), age>>
Draw == <<Night, {DrawCircleGradient(320, 250, 170 + (Sin(9 * t) * 12) \div 1000, <<255, 150, 60, 90>>, <<255, 150, 60, 0>>)}, DrawRectangle(0, 300, 640, 60, <<40, 36, 60>>), DrawLineEx(<<280, 300>>, <<360, 284>>, 12, BROWN), DrawLineEx(<<280, 284>>, <<360, 300>>, 12, DARKBROWN),
          [i \in 1..40 |-> LET s == Spark(i) IN DrawCircle(s[1], s[2], s[3], IF s[4] < 10 THEN <<255, 236, 150, 200>> ELSE IF s[4] < 22 THEN <<255, 160, 60, 180>> ELSE <<210, 70, 50, 120>>)], DrawHero(220, 302, 1, "stand"), DrawHero(430, 302, -1, "stand"), Say("no key does anything here")>>
```

## Rain and snow
Weather is a hundred lines that nobody looks at.

Each drop is a number and the time. Nearer ones are larger and faster. What it does to a scene for one line of rule is hard to beat.

Also: weather, precipitation.

```tla
Drops == 60
VARIABLES t, snow
Init == t = 0 /\ snow = FALSE
Next == \E taps \in KeysPressed({"space"}) : t' = (t + 1) % 7200 /\ snow' = IF "space" \in taps THEN ~snow ELSE snow
Draw == <<Night, DrawSolids({Rectangle(0, 300, 640, 60)}), IF snow THEN DrawRectangle(0, 298, 640, 8, WHITE) ELSE <<>>, DrawThing("tree", 140, 262, 8), DrawHero(400, 300, -1, "stand"),
          {LET near == 1 + (i % 3)  x == (Scatter(i) * 7 + 31 * i) % 640 IN
           IF snow THEN DrawCircle((x + (Sin(t * 2 + 40 * i) * 20) \div 1000 + 640) % 640, (Scatter(i + 9) * 4 + t * near) % 310, near, WHITE)
           ELSE LET y == (Scatter(i + 9) * 4 + t * 7 * near) % 310 IN DrawLine(x, y, x - 2, y + 8 * near, <<170, 200, 255, 60 * near>>) : i \in 1..Drops}, Say("space: rain or snow")>>
```

## From day to night
The light goes round, and everything with it.

Mix two colours by how high the sun is, and lay a dark glass over the rest. Lamps are what is drawn above the glass.

Also: day and night cycle, lighting, dusk.

```tla
VARIABLE t      \* degrees of the day
Init == t = 40
Next == \E keys \in KeysDown({"left", "right"}) : t' = (t + 1 + 4 * Axis(keys, "left", "right") + 360) % 360
Draw == LET high == Sin(t)  light == Clamp(50 + high \div 12, 0, 100) IN
    <<ClearBackground(<<Lerp(20, 168, light), Lerp(24, 220, light), Lerp(60, 240, light)>>), DrawCircle(320 - (Cos(t) * 280) \div 1000, 260 - (high * 200) \div 1000, 26, <<255, 230, 140>>), DrawCircle(320 + (Cos(t) * 280) \div 1000, 260 + (high * 200) \div 1000, 20, <<230, 236, 255>>),
      DrawSolids({Rectangle(0, 300, 640, 60)}), DrawThing("tree", 180, 262, 8), DrawHero(330, 300, 1, "stand"), DrawRectangle(0, 0, 640, 360, <<10, 12, 50, ((100 - light) * 3) \div 2>>), IF light < 45 THEN <<DrawCircleGradient(460, 268, 80, <<255, 210, 110, 130>>, <<255, 210, 110, 0>>), DrawThing("torch", 460, 278, 6)>> ELSE DrawThing("torch", 460, 278, 6), Say("left and right hurry the day")>>
```

## From one scene to the next
Close the picture, change it in the dark, and open it again.

The change happens in the one tick in which nothing can be seen. A circle that closes on the hero says who the story is about.

Also: transition, iris wipe, fade.

```tla
VARIABLES place, t      \* t: 0 is open, 30 is dark
Init == place = 1 /\ t = 0
Next == \E taps \in KeysPressed({"space"}) :
    /\ t' = (IF t = 0 THEN One("space" \in taps) ELSE (t + 1) % 60) /\ place' = IF t = 30 THEN 3 - place ELSE place
Draw == LET open == IF t = 0 THEN 700 ELSE EaseIn(420, 0, IF t < 30 THEN t ELSE 60 - t, 30) IN
    <<IF place = 1 THEN Meadow ELSE Night, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawThing(IF place = 1 THEN "tree" ELSE "skull", 160, 262, 8), DrawHero(400, 300, -1, "stand"), IF t > 0 THEN DrawRing(<<400, 280>>, Max(0, open), 900, 0, 360, 60, BLACK) ELSE <<>>, Say("space goes elsewhere")>>
```

## Turn a card
It gets narrow, and when it is wide again it is another.

The width is the cosine of the turn. Change the picture when there is none to see.

Also: card flip, 3D flip, memory.

```tla
VARIABLES up, t, who
Init == up = {} /\ t = 0 /\ who = 1
Next == \E taps \in KeysPressed({"mouse_left"}), m \in MousePosition(640, 360) :
    LET at == {i \in 1..5 : CheckCollisionPointRec(m, Rectangle(30 + 118 * (i - 1), 110, 104, 150))}
    IN  IF t > 0 THEN t' = t - 1 /\ up' = (IF t = 10 THEN (up \ {who}) \cup ({who} \ up) ELSE up) /\ UNCHANGED who
        ELSE IF "mouse_left" \in taps /\ at # {} THEN t' = 20 /\ who' = (CHOOSE i \in at : TRUE) /\ UNCHANGED up ELSE UNCHANGED <<up, t, who>>
Draw == <<Room, [i \in 1..5 |-> LET w == IF i = who THEN Max(6, (104 * Abs(Cos(9 * (20 - t)))) \div 1000) ELSE 104  r == Rectangle(82 + 118 * (i - 1) - w \div 2, 110, w, 150) IN
          <<DrawRectangleRounded(r, 16, 6, IF i \in up THEN RAYWHITE ELSE MAROON), IF i \in up /\ w > 60 THEN DrawThing(<<"heart", "sword", "gem", "skull", "star">>[i], 82 + 118 * (i - 1), 185, 6) ELSE <<>>>>], Say("click a card")>>
```
