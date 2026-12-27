# Camera

The best camera is the one that nobody speaks of.

## Look where he looks
You see more of where you are going than of where you have been.

Put the picture some way ahead of the hero, and change sides slowly. If it changes at once, each turn makes the whole world jump.

Also: look-ahead, lead camera.

```tla
With == 1
Ahead == 130   \* pixels
VARIABLES x, side, off
Init == x = 1200 /\ side = 1 /\ off = 0
Next == \E keys \in KeysDown({"left", "right"}) :
    LET go == Axis(keys, "left", "right")
    IN  x' = Clamp(x + 6 * go, 330, 2900) /\ side' = (IF go = 0 THEN side ELSE go) /\ off' = Approach(off, IF go = 0 THEN off ELSE With * Ahead * go, 4)
Draw == <<Meadow, Mode2D(Camera2D(<<320, 0>>, <<x + off, 0>>, 0, 100), <<DrawSolids({Rectangle(0, 300, 3300, 60)}), {DrawThing(IF i % 3 = 0 THEN "tree" ELSE "bush", 150 * i + Scatter(i), IF i % 3 = 0 THEN 262 ELSE 288, IF i % 3 = 0 THEN 8 ELSE 5) : i \in 0..21}, DrawHero(x, 300, side, IF (x \div 14) % 2 = 0 THEN "run1" ELSE "run2")>>), Say("run, and turn round")>>
```

## A box to be free in
Small steps do not move the world.

The camera stays until the hero comes to the edge of a box, and then goes no further than it must. A quarter of the screen is a good size.

Also: camera window, dead zone.

```tla
With == 1
Half == 90
VARIABLES x, cam
Init == x = 900 /\ cam = 900
Next == \E keys \in KeysDown({"left", "right"}) :
    LET to == Clamp(x + 5 * Axis(keys, "left", "right"), 330, 2900)
    IN  x' = to /\ cam' = Clamp(cam, to - With * Half, to + With * Half)
Draw == <<Meadow, Mode2D(Camera2D(<<320, 0>>, <<cam, 0>>, 0, 100), <<DrawSolids({Rectangle(0, 300, 3300, 60)}), {DrawThing(IF i % 3 = 0 THEN "tree" ELSE "bush", 150 * i + Scatter(i), IF i % 3 = 0 THEN 262 ELSE 288, IF i % 3 = 0 THEN 8 ELSE 5) : i \in 0..21}, DrawHero(x, 300, 1, IF (x \div 14) % 2 = 0 THEN "run1" ELSE "run2")>>), DrawRectangleLines(320 - Half, 180, 2 * Half, 130, <<255, 255, 255, 140>>), Say("step to and fro in the box")>>
AlwaysInTheBox == Abs(x - cam) <= Half
```

## Do not nod at each jump
The height of the picture changes when he lands, and not before.

Follow the feet only while they stand on something. If he falls out of the picture, go with him at once.

Also: platform snapping, vertical camera.

```tla
With == 1
Rocks == {Rectangle(0, 300, 260, 400), Rectangle(300, 230, 120, 400), Rectangle(460, 150, 120, 500), Rectangle(620, 70, 200, 600)}
VARIABLES man, v, cam
Init == man = Man(60, 266) /\ v = 0 /\ cam = 200
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"space"}) :
    LET stand == OnFloor(man, Rocks)
        up    == IF "space" \in taps /\ stand THEN -15 ELSE Min(12, v + 1)
        to    == Move(man, <<4 * Axis(keys, "left", "right"), up>>, Rocks)
        want  == IF stand \/ With = 0 \/ man.y > cam + 130 THEN man.y - 60 ELSE cam
    IN  man' = (IF to.y > 700 THEN Man(60, 266) ELSE [to EXCEPT !.x = Clamp(@, 0, 790)]) /\ v' = (IF to.y = man.y + up THEN up ELSE 0) /\ cam' = IF With = 0 THEN want ELSE cam + (want - cam) \div 8
Draw == <<Meadow, Mode2D(Camera2D(<<320, 180>>, <<Max(320, man.x), cam>>, 0, 100), <<DrawSolids(Rocks), DrawMan(man, 1, v)>>), Say("climb the steps")>>
```

## Glide, but not for ever
The camera goes a part of the way in each tick.

An eighth of what is missing, sixty times a second. With whole numbers, round up, or it will never quite arrive. Here the tick is always as long, so the same number is right on every machine.

Also: smoothing, lerp, damping, follow camera.

```tla
Part == 8      \* one in so many
VARIABLES at, cam
Init == at = <<320, 200>> /\ cam = <<3200, 2000>>
Step(from, to) == from + ((to - from) \div Part) + Sign(to - from) * One(Abs(to - from) >= 5)
Next == \E keys \in KeysDown({"left", "right", "up", "down"}) :
    /\ at' = <<Clamp(at[1] + 6 * Axis(keys, "left", "right"), 0, 1500), Clamp(at[2] + 6 * Axis(keys, "up", "down"), 0, 900)>>
    /\ cam' = <<Step(cam[1], 10 * at[1]), Step(cam[2], 10 * at[2])>>
Draw == <<Field, Mode2D(Camera2D(<<320, 200>>, <<cam[1] \div 10, cam[2] \div 10>>, 0, 100), <<{DrawThing("bush", 40 + ((i * 211) % 1500), 20 + ((i * 97) % 900), 4) : i \in 1..50}, DrawHero(at[1], at[2] + 18, 1, "stand")>>), Say("walk, and stop")>>
```

## Keep the danger in the picture
Everything that can hurt you can be seen.

Look at the middle between the hero and the foe, nearer to the hero, and draw back until both fit. Never so far that he is a dot.

Also: zoom to fit, two targets, boss camera.

```tla
VARIABLES me, foe, t
Init == me = <<300, 300>> /\ foe = <<700, 400>> /\ t = 0
Next == \E keys \in KeysDown({"left", "right", "up", "down"}) :
    me' = <<Clamp(me[1] + 5 * Axis(keys, "left", "right"), 0, 1400), Clamp(me[2] + 5 * Axis(keys, "up", "down"), 0, 800)>> /\ t' = (t + 1) % 720 /\ foe' = Polar(<<700, 400>>, t \div 2, 330)
Draw == LET far == Distance(me, foe)  zoom == Clamp(26000 \div Max(far, 1), 45, 110)  mid == <<(3 * me[1] + 2 * foe[1]) \div 5, (3 * me[2] + 2 * foe[2]) \div 5>> IN
    <<Field, Mode2D(Camera2D(<<320, 190>>, mid, 0, zoom), <<{DrawThing("bush", 40 + ((i * 211) % 1400), 40 + ((i * 97) % 760), 5) : i \in 1..40}, DrawHero(me[1], me[2], 1, "stand"), DrawThing("brute", foe[1], foe[2], 6)>>), Say("go away from him, and come back")>>
```

## Rooms
The picture is a room, and at the door it goes on to the next.

The room is the place divided by the size of a room. Glide from one to the next, and let nothing happen meanwhile.

Also: room transition, screen by screen, flick screen.

```tla
VARIABLES at, t
Init == at = <<320, 200>> /\ t = 0
RoomOf(p) == <<p[1] \div 640, p[2] \div 360>>
Next == \E keys \in KeysDown({"left", "right", "up", "down"}) :
    LET to == <<Clamp(at[1] + 5 * Axis(keys, "left", "right"), 10, 1900), Clamp(at[2] + 5 * Axis(keys, "up", "down"), 30, 1070)>>
    IN  IF t > 0 THEN t' = t - 1 /\ UNCHANGED at ELSE at' = to /\ t' = IF RoomOf(to) # RoomOf(at) THEN 24 ELSE 0
Draw == LET r == RoomOf(at) IN <<ClearBackground(BLACK), Smooth("room", 400, Mode2D(Camera2D(<<0, 0>>, <<640 * r[1], 360 * r[2]>>, 0, 100),
    <<{<<DrawRectangle(640 * i + 4, 360 * j + 4, 632, 352, <<60 + 40 * i, 70 + 30 * j, 110>>), DrawText(<<"room", 3 * j + i + 1>>, 640 * i + 270, 360 * j + 150, 30, WHITE)>> : i \in 0..2, j \in 0..2}, DrawHero(at[1], at[2], 1, "stand")>>))>>
```

## Show the goal first
The camera goes and looks, and comes back to you.

Once, when a place is entered: go there, stay a second, and return. A key ends it, and at the second try it is not shown again.

Also: establishing shot, pan, reveal.

```tla
VARIABLES x, t      \* t: 0 is over
Init == x = 200 /\ t = 1
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"space"}) :
    IF t > 0 THEN t' = (IF "space" \in taps \/ t = 210 THEN 0 ELSE t + 1) /\ UNCHANGED x
    ELSE x' = Clamp(x + 6 * Axis(keys, "left", "right"), 20, 1900) /\ t' = One("space" \in taps)
Cam == LET me == Clamp(x, 320, 1600) IN IF t = 0 THEN me ELSE IF t < 70 THEN EaseBoth(me, 1600, t, 70) ELSE IF t < 140 THEN 1600 ELSE EaseBoth(1600, me, t - 140, 70)
Draw == <<Meadow, Mode2D(Camera2D(<<320, 0>>, <<Cam, 0>>, 0, 100), <<DrawSolids({Rectangle(0, 300, 2000, 60)}), {DrawThing("tree", 170 * i, 262, 8) : i \in 1..9}, DrawThing("flag", 1800, 250, 10), DrawHero(x, 300, 1, IF (x \div 14) % 2 = 0 THEN "run1" ELSE "run2")>>),
          IF t > 0 THEN <<DrawRectangle(0, 0, 640, 40, BLACK), DrawRectangle(0, 320, 640, 40, BLACK), DrawText("space: go on", 500, 330, 20, GRAY)>> ELSE Say("space shows it again")>>
```

## Fast looks wide
The quicker you are, the more you see.

Let the picture draw back with the speed, slowly in and slowly out, and put streaks at its edges. Offer a way to turn it off.

Also: speed zoom, field of view, sense of speed.

```tla
With == 1
VARIABLES x, v
Init == x = 0 /\ v = 0
Next == \E keys \in KeysDown({"right"}) : v' = Approach(v, IF "right" \in keys THEN 200 ELSE 0, 2) /\ x' = (x + v \div 10) % 6400
Draw == <<Meadow, Mode2D(Camera2D(<<220 - (With * v) \div 4, 300>>, <<x, 300>>, 0, 130 - (With * v) \div 4), <<DrawRectangle(x - 900, 300, 2400, 200, <<70, 74, 90>>), {DrawRectangle((((x \div 100) + i) * 100), 330, 50, 6, WHITE) : i \in -9..14}, {DrawThing("tree", ((x \div 200) + i) * 200, 262, 8) : i \in -5..7}, DrawThing("car", x, 296, 6)>>),
          IF With = 1 /\ v > 90 THEN {DrawRectangle((Scatter(i) * 7 + 640 - ((x * (2 + (i % 3))) % 640)) % 640, 60 + 40 * i, v \div 3, 2, <<255, 255, 255, v \div 2>>) : i \in 1..7} ELSE <<>>, Say("hold right")>>
```

## The world has an end
At the edge, the hero goes on and the picture stays.

Keep the middle of the picture half a screen away from every end of the world. Otherwise you show what is behind the scenery.

Also: camera bounds, clamp, level edge.

```tla
With == 1
World == <<1280, 640>>
VARIABLE at
Init == at = <<200, 200>>
Next == \E keys \in KeysDown({"left", "right", "up", "down"}) : at' = <<Clamp(at[1] + 6 * Axis(keys, "left", "right"), 20, World[1] - 20), Clamp(at[2] + 6 * Axis(keys, "up", "down"), 40, World[2])>>
Draw == LET cam == IF With = 0 THEN at ELSE <<Clamp(at[1], 320, World[1] - 320), Clamp(at[2], 180, World[2] - 180)>> IN
    <<ClearBackground(BLACK), Mode2D(Camera2D(<<320, 180>>, cam, 0, 100), <<DrawRectangle(0, 0, World[1], World[2], <<112, 176, 120>>), {DrawThing("bush", 40 + ((i * 906) % 1200), 40 + ((i * 319) % 560), 4) : i \in 1..30}, DrawHero(at[1], at[2], 1, "stand")>>), Say("walk to a corner of the world")>>
```

## Two at one screen
Each has a half, and a camera of their own.

Draw the world twice, each time in a part of the window and through another camera. It is the same frame, given to both.

Also: split screen, multiplayer, couch co-op.

```tla
VARIABLES a, b
Init == a = 200 /\ b = 700
Next == \E keys \in KeysDown({"a", "d", "left", "right"}) : a' = Clamp(a + 5 * Axis(keys, "a", "d"), 20, 1400) /\ b' = Clamp(b + 5 * Axis(keys, "left", "right"), 20, 1400)
World == <<DrawRectangle(-400, 0, 2300, 360, <<168, 220, 240>>), DrawSolids({Rectangle(-400, 300, 2300, 60)}), {DrawThing("tree", 180 * i, 262, 8) : i \in 0..8}, DrawHero(a, 300, 1, "stand"), DrawThing("slime", b, 284, 4)>>
Draw == <<ClearBackground(BLACK), ScissorMode(0, 0, 318, 360, Mode2D(Camera2D(<<159, 0>>, <<a, 0>>, 0, 100), World)), ScissorMode(322, 0, 318, 360, Mode2D(Camera2D(<<481, 0>>, <<b, 0>>, 0, 100), World)), Say("a and d, left and right")>>
```

## Far things go slowly
Hills behind trees behind grass: a flat picture gets deep.

Move each layer by a part of what the camera moves, less the further it is. Three layers are plenty.

Also: parallax, layers, background.

```tla
With == 1
VARIABLE x
Init == x = 0
Next == \E keys \in KeysDown({"left", "right"}) : x' = Clamp(x + 8 * Axis(keys, "left", "right"), 0, 3000)
Layer(part, frame) == Mode2D(Camera2D(<<0, 0>>, <<IF With = 1 THEN (x * part) \div 100 ELSE x, 0>>, 0, 100), frame)
Draw == <<ClearBackground(<<168, 220, 240>>), Layer(10, {DrawEllipse(400 * i, 330, 300, 190, <<140, 206, 196>>) : i \in 0..9}), Layer(30, {DrawEllipse(300 * i, 340, 200, 110, <<110, 180, 160>>) : i \in 0..12}), Layer(60, {DrawThing("tree", 170 * i, 262, 8) : i \in 0..21}),
          Layer(100, <<DrawSolids({Rectangle(-100, 300, 3900, 60)}), {DrawThing("bush", 230 * i, 296, 6) : i \in 0..16}>>), DrawHero(320, 300, 1, IF (x \div 16) % 2 = 0 THEN "run1" ELSE "run2"), Say("run")>>
```

## A map in the corner
The same world once more, very small.

Draw it again through a camera with a small zoom, and mark the hero with something larger than he is, or he cannot be seen.

Also: minimap, radar.

```tla
VARIABLE at
Init == at = <<300, 300>>
Next == \E keys \in KeysDown({"left", "right", "up", "down"}) : at' = <<Clamp(at[1] + 7 * Axis(keys, "left", "right"), 20, 1980), Clamp(at[2] + 7 * Axis(keys, "up", "down"), 40, 1180)>>
World == <<DrawRectangle(0, 0, 2000, 1200, <<112, 176, 120>>), DrawEllipse(1300, 700, 300, 180, SKYBLUE), DrawRectangle(0, 560, 900, 40, BEIGE), {DrawThing("tree", 80 + ((i * 331) % 1900), 60 + ((i * 157) % 1100), 7) : i \in 1..30}>>
Draw == <<ClearBackground(BLACK), Mode2D(Camera2D(<<320, 180>>, at, 0, 100), <<World, DrawHero(at[1], at[2], 1, "stand")>>),
          DrawRectangle(446, 236, 188, 116, <<28, 30, 52>>), ScissorMode(450, 240, 180, 108, Mode2D(Camera2D(<<450, 240>>, <<0, 0>>, 0, 9), <<World, DrawCircleV(at, 50, RED), DrawRectangleLinesEx(Rectangle(at[1] - 320, at[2] - 180, 640, 360), 14, WHITE)>>)), Say("explore")>>
```

## At the edge of the screen the map moves
Put the pointer to the rim, and you go there.

A band along each side, and a speed that grows towards the outside. For whoever looks down on the world and has no hero.

Also: edge scrolling, strategy camera, pan.

```tla
Rim == 60
VARIABLES cam, at
Init == cam = <<400, 300>> /\ at = <<320, 180>>
Push(p, size) == IF p < Rim THEN -((Rim - p) \div 5) ELSE IF p > size - Rim THEN (p - size + Rim) \div 5 ELSE 0
Next == \E m \in MousePosition(640, 360) : at' = m /\ cam' = <<Clamp(cam[1] + Push(m[1], 640), 0, 1360), Clamp(cam[2] + Push(m[2], 360), 0, 840)>>
Draw == <<ClearBackground(BLACK), Mode2D(Camera2D(<<0, 0>>, cam, 0, 100), <<DrawRectangle(0, 0, 2000, 1200, <<112, 176, 120>>), {DrawThing(IF i % 4 = 0 THEN "chest" ELSE "tree", 80 + ((i * 331) % 1900), 60 + ((i * 157) % 1100), 5) : i \in 1..50}>>), DrawRectangleLines(Rim, Rim, 640 - 2 * Rim, 360 - 2 * Rim, <<255, 255, 255, 90>>), DrawCircleLines(at[1], at[2], 8, WHITE), Say("move the mouse to the rim")>>
```
