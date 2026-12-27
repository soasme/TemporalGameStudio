# Three dimensions

The same rules, with one number more, and a camera that has to be told where to stand.

## Where will I land?
A round shadow under him, and jumping in space becomes possible.

The eye cannot tell how far up a thing is. Draw a dark disc straight below it, on whatever is there, and make it smaller the higher he goes.

Also: blob shadow, drop shadow, depth, 3D platformer.

```tla
With == 1
VARIABLES p, y, v
Init == p = <<0, 0>> /\ y = 0 /\ v = 0
Stones == {<<-200, -100, 60>>, <<0, -220, 120>>, <<200, -60, 180>>, <<60, 120, 40>>}
Ground(q) == LET s == {t \in Stones : Abs(q[1] - t[1]) < 60 /\ Abs(q[2] - t[2]) < 60} IN IF s = {} THEN 0 ELSE (CHOOSE t \in s : TRUE)[3]
Next == \E keys \in KeysDown({"left", "right", "up", "down", "space"}) :
    LET q == <<Clamp(p[1] + 5 * Axis(keys, "left", "right"), -330, 330), Clamp(p[2] + 5 * Axis(keys, "up", "down"), -280, 220)>>
        to == IF Ground(q) > y + 20 THEN p ELSE q  g == Ground(to)  up == IF y <= g THEN (IF "space" \in keys THEN 20 ELSE 0) ELSE v - 1
    IN  p' = to /\ y' = Max(g, y + up) /\ v' = IF y + up <= g THEN 0 ELSE up
Eye == Camera3D(<<0, 480, 640>>, <<0, 40, -20>>, <<0, 1, 0>>, 45, CAMERA_PERSPECTIVE)
Draw == <<ClearBackground(SKYBLUE), Mode3D(Eye, <<DrawPlane(<<0, 0, 0>>, <<800, 640>>, LIME), {<<DrawCube(<<s[1], s[3] \div 2, s[2]>>, 120, s[3], 120, BEIGE), DrawCubeWires(<<s[1], s[3] \div 2, s[2]>>, 120, s[3], 120, BROWN)>> : s \in Stones},
          IF With = 1 THEN DrawCylinder(<<p[1], Ground(p) + 1, p[2]>>, 34 - Min(20, (y - Ground(p)) \div 14), 34 - Min(20, (y - Ground(p)) \div 14), 2, 20, <<20, 60, 30>>) ELSE <<>>, DrawSphere(<<p[1], y + 30, p[2]>>, 30, ORANGE)>>), Say("arrows and space: to the top of the highest")>>
```

## Round the thing, and nearer
The camera hangs on a string, and you swing it.

Two angles and a length. Keep it from going below the ground and over the top, and let it follow a little late.

Also: orbit camera, third person, zoom.

```tla
VARIABLES turn, tilt, far
Init == turn = 30 /\ tilt = 30 /\ far = 700
Next == \E keys \in KeysDown({"left", "right", "up", "down", "z", "x"}) :
    turn' = (turn + 2 * Axis(keys, "left", "right")) % 360 /\ tilt' = Clamp(tilt + Axis(keys, "down", "up"), 5, 80) /\ far' = Clamp(far + 10 * Axis(keys, "z", "x"), 300, 1200)
Eye == LET flat == (far * Cos(tilt)) \div 1000 IN Camera3D(<<(flat * Sin(turn)) \div 1000, 60 + (far * Sin(tilt)) \div 1000, (flat * Cos(turn)) \div 1000>>, <<0, 60, 0>>, <<0, 1, 0>>, 45, CAMERA_PERSPECTIVE)
Draw == <<ClearBackground(<<200, 220, 240>>), Mode3D(Eye, <<DrawGrid(12, 60), DrawCube(<<0, 70, 0>>, 160, 140, 120, BEIGE), DrawCubeWires(<<0, 70, 0>>, 160, 140, 120, BROWN), DrawCylinder(<<0, 140, 0>>, 0, 120, 90, 4, RED), DrawCube(<<0, 35, 62>>, 36, 70, 4, BROWN), DrawCylinder(<<170, 0, 40>>, 12, 12, 60, 8, BROWN), DrawSphere(<<170, 100, 40>>, 54, DARKGREEN)>>), Say("arrows swing, z and x go nearer and away")>>
```

## Through his own eyes
You are there, and it is all around you.

Turn the way he looks, and step along it. The camera looks at a point a little before him. Slide along walls, or every corner is a trap.

Also: first person, mouse look, maze, dungeon crawler.

```tla
Map == <<"########", "#......#", "#.##.#.#", "#.#..#.#", "#.#.##.#", "#......#", "########">>
Walls == CellsWith(Map, {"#"})
VARIABLES at, turn
Init == at = <<250, 250>> /\ turn = 180
Free(p) == {<<1 + ((p[1] + d[1]) \div 200), 1 + ((p[2] + d[2]) \div 200)>> : d \in {-40, 40} \X {-40, 40}} \cap Walls = {}
Next == \E keys \in KeysDown({"left", "right", "up", "down"}) :
    LET go == 7 * Axis(keys, "down", "up")  dx == (go * Sin(turn)) \div 1000  dy == -((go * Cos(turn)) \div 1000)
        a == IF Free(<<at[1] + dx, at[2]>>) THEN <<at[1] + dx, at[2]>> ELSE at  b == IF Free(<<a[1], a[2] + dy>>) THEN <<a[1], a[2] + dy>> ELSE a
    IN  at' = b /\ turn' = (turn + 3 * Axis(keys, "left", "right")) % 360
Eye == Camera3D(<<at[1], 100, at[2]>>, <<at[1] + Sin(turn), 100, at[2] - Cos(turn)>>, <<0, 1, 0>>, 70, CAMERA_PERSPECTIVE)
Draw == <<ClearBackground(<<120, 170, 220>>), Mode3D(Eye, <<DrawPlane(<<800, 0, 700>>, <<1600, 1400>>, <<110, 150, 100>>), {<<DrawCube(<<w[1] * 200 - 100, 100, w[2] * 200 - 100>>, 200, 200, 200, IF (w[1] + w[2]) % 2 = 0 THEN BEIGE ELSE <<196, 164, 120>>), DrawCubeWires(<<w[1] * 200 - 100, 100, w[2] * 200 - 100>>, 200, 200, 200, BROWN)>> : w \in Walls}, DrawSphere(<<1100, 80, 1100>>, 40, GOLD)>>), Say("find the ball of gold")>>
AlwaysInsideTheHouse == Free(at)
Small == turn % 90 = 0
```

## Three lanes, and very fast
The world comes at you, and you only step aside.

He does not move forward at all. Lanes are whole numbers, and the way there takes a tenth of a second, so that it is quick and yet can be seen.

Also: 3D runner, lanes, road.

```tla
Every == 45
VARIABLES lane, x, t, seed, hurt
Init == lane = 0 /\ x = 0 /\ t = 0 /\ seed = 1 /\ hurt = 0
Things_ == {[z |-> i, lane |-> (Scatter(i * 7 + 3) % 3) - 1] : i \in (t \div Every)..((t \div Every) + 6)}
Next == \E taps \in KeysPressed({"left", "right"}) :
    /\ lane' = Clamp(lane + Axis(taps, "left", "right"), -1, 1) /\ x' = Approach(x, 150 * lane, 20) /\ t' = (t + 1) % 90000 /\ UNCHANGED seed
    /\ hurt' = IF t % Every = 0 /\ t > 0 /\ \E o \in Things_ : o.z = t \div Every /\ Abs(150 * o.lane - x) < 80 THEN 25 ELSE Max(0, hurt - 1)
Eye == Camera3D(<<x \div 2, 260, 520>>, <<x \div 2, 60, -200>>, <<0, 1, 0>>, 55, CAMERA_PERSPECTIVE)
Draw == <<ClearBackground(IF hurt > 0 THEN <<250, 180, 160>> ELSE <<170, 210, 240>>), Mode3D(Eye, <<DrawPlane(<<0, 0, -900>>, <<470, 3000>>, <<90, 96, 120>>), {DrawCube(<<s * 80, 1, 400 - 300 * i + ((t * 12) % 300)>>, 10, 2, 120, WHITE) : s \in {-1, 1}, i \in 0..8},
          {IF o.z = 0 THEN <<>> ELSE DrawCube(<<150 * o.lane, 50, 12 * (t - o.z * Every)>>, 110, 100, 60, RED) : o \in Things_}, DrawCube(<<x, 45, 0>>, 70, 60, 110, GOLD), DrawCube(<<x, 85, 10>>, 54, 30, 60, SKYBLUE)>>), Say("left and right")>>
Effects == IF hurt' = 25 THEN Shake(12, 250) ELSE <<>>
```

## A landscape
A grid of heights, and the light comes from one side.

Each square is two triangles between four heights. Colour it by its height, and darker where it falls away from the sun. Fourteen by fourteen is enough to see hills.

Also: heightmap, terrain mesh, 3D ground.

```tla
VARIABLES turn, t
Init == turn = 20 /\ t = 0
Next == \E keys \in KeysDown({"left", "right"}) : turn' = (turn + 2 * Axis(keys, "left", "right")) % 360 /\ t' = (t + 1) % 360
High(x, y) == Max(0, 40 + ((60 * Sin(x * 40)) \div 1000) + ((50 * Cos((y * 34) + (x * 12))) \div 1000))
Color(h, d) == LET l == Clamp(d, -40, 40) IN IF h <= 4 THEN <<60, 130, 210>> ELSE IF h < 90 THEN <<90 + l, 170 + l, 90 + l>> ELSE <<190 + l, 190 + l, 190 + l>>
Eye == Camera3D(<<0, 460, 760>>, <<0, 20, 0>>, <<0, 1, 0>>, 45, CAMERA_PERSPECTIVE)
Draw == <<ClearBackground(<<210, 226, 240>>), Mode3D(Eye, Turn3D(<<0, 0, 0>>, <<0, 1, 0>>, turn, {LET a == <<c[1] * 50 - 400, High(c[1], c[2]), c[2] * 50 - 400>>  b == <<a[1] + 50, High(c[1] + 1, c[2]), a[3]>>  d == <<a[1], High(c[1], c[2] + 1), a[3] + 50>>  e == <<a[1] + 50, High(c[1] + 1, c[2] + 1), a[3] + 50>> IN
          <<DrawTriangle3D(a, d, b, Color(a[2], b[2] - a[2])), DrawTriangle3D(b, d, e, Color(a[2], e[2] - d[2]))>> : c \in Cells(14, 14)})), Say("left and right turn it")>>
```

## A marble on a tray
You tilt the world, and it rolls by itself.

The keys lean the tray, the lean is the acceleration, and what you see is the reason for what happens. Turn the drawing by the same angle as the rule.

Also: tilt, marble, ball, labyrinth.

```tla
VARIABLES p, v, lean
Init == p = <<-200, 0>> /\ v = <<0, 0>> /\ lean = <<0, 0>>
Hole == <<180, 60>>
Next == \E keys \in KeysDown({"left", "right", "up", "down"}) :
    LET l == <<Approach(lean[1], 14 * Axis(keys, "left", "right"), 1), Approach(lean[2], 14 * Axis(keys, "up", "down"), 1)>>
        One_(i) == LET w == Clamp(v[i] + l[i], -240, 240)  q == p[i] + w \div 20  most == <<260, 170>>[i] IN IF Abs(q) > most THEN <<Sign(q) * most, -(w \div 3)>> ELSE <<q, w - Sign(w)>>
    IN  IF Distance(p, Hole) < 22 THEN p' = <<-200, 0>> /\ v' = <<0, 0>> /\ lean' = l ELSE lean' = l /\ p' = <<One_(1)[1], One_(2)[1]>> /\ v' = <<One_(1)[2], One_(2)[2]>>
Eye == Camera3D(<<0, 520, 420>>, <<0, 0, 0>>, <<0, 1, 0>>, 45, CAMERA_PERSPECTIVE)
Draw == <<ClearBackground(<<60, 64, 110>>), Mode3D(Eye, Turn3D(<<0, 0, 0>>, <<0, 0, 1>>, -lean[1], Turn3D(<<0, 0, 0>>, <<1, 0, 0>>, lean[2], <<DrawCube(<<0, -10, 0>>, 580, 20, 400, BEIGE), {DrawCube(<<s * 296, 10, 0>>, 14, 50, 420, BROWN) : s \in {-1, 1}}, {DrawCube(<<0, 10, s * 204>>, 600, 50, 14, BROWN) : s \in {-1, 1}}, DrawCylinder(<<Hole[1], 1, Hole[2]>>, 30, 30, 1, 20, BLACK), DrawSphere(<<p[1], 22, p[2]>>, 22, RED)>>))), Say("tilt it with the arrows, and get it into the hole")>>
AlwaysOnTheTray == Abs(p[1]) <= 260 /\ Abs(p[2]) <= 170
```

## Suns and moons
Wheels upon wheels, and the sky is a clock.

Each goes round something that goes round something. One tick makes all of them older, so they can never come apart.

Also: solar system, orbits, hierarchy.

```tla
VARIABLES t, fast
Init == t = 0 /\ fast = 1
Next == \E taps \in KeysPressed({"space"}) : t' = (t + fast) % 7200 /\ fast' = IF "space" \in taps THEN (fast % 4) + 1 ELSE fast
On(c, a, r) == <<c[1] + (r * Sin(a)) \div 1000, 0, c[3] + (r * Cos(a)) \div 1000>>
Sun == <<0, 0, 0>>
Earth == On(Sun, t % 360, 230)
Eye == Camera3D(<<0, 380, 620>>, Sun, <<0, 1, 0>>, 45, CAMERA_PERSPECTIVE)
Draw == <<Space, SmoothMode3D("sky", 40, Eye, <<DrawSphere(Sun, 60, GOLD), DrawSphere(On(Sun, (t * 2) % 360, 120), 14, ORANGE), DrawSphere(Earth, 26, SKYBLUE), DrawSphere(On(Earth, (t * 5) % 360, 56), 9, LIGHTGRAY), DrawSphere(On(Sun, (t \div 2) % 360, 350), 36, BEIGE), {DrawCube(On(On(Sun, (t \div 2) % 360, 350), 15 * i, 60), 5, 2, 5, WHITE) : i \in 0..23}>>), Say("space: faster")>>
```

## A tower of slabs
Drop it when it is over the last one, and what hangs over is cut off.

One button, one number to be right about, and a height to be proud of. The whole game is a subtraction.

Also: stacking, one button, slicing.

```tla
Window == [title |-> "A tower of slabs", width |-> 360, height |-> 640, tps |-> 60]
VARIABLES tower, x, dx, over
Init == tower = <<[x |-> 0, w |-> 200]>> /\ x = -260 /\ dx = 4 /\ over = 0
Next == \E taps \in KeysPressed({"space"}) :
    LET top == tower[Len(tower)]  left == Max(x - top.w \div 2, top.x - top.w \div 2)  right == Min(x + top.w \div 2, top.x + top.w \div 2) IN
    IF over > 0 THEN over' = over - 1 /\ UNCHANGED <<x, dx>> /\ tower' = IF over = 1 THEN <<[x |-> 0, w |-> 200]>> ELSE tower
    ELSE IF taps = {} THEN x' = x + dx /\ dx' = (IF Abs(x + dx) > 260 THEN -dx ELSE dx) /\ UNCHANGED <<tower, over>>
    ELSE IF right - left < 6 THEN over' = 60 /\ UNCHANGED <<tower, x, dx>>
    ELSE tower' = Append(tower, [x |-> (left + right) \div 2, w |-> IF Abs(x - top.x) < 6 THEN top.w ELSE right - left]) /\ x' = -260 /\ dx' = 4 + Min(6, Len(tower) \div 4) /\ UNCHANGED over
Color(i) == <<120 + (60 * Sin(i * 24)) \div 1000, 150 + (60 * Cos(i * 17)) \div 1000, 200>>
Up == 40 * Len(tower)
Eye == Camera3D(<<420, Up + 420, 620>>, <<0, Up - 60, 0>>, <<0, 1, 0>>, 45, CAMERA_PERSPECTIVE)
Draw == <<ClearBackground(<<240, 214, 200>>), SmoothMode3D("eye", 200, Eye, <<[i \in DOMAIN tower |-> IF i < Len(tower) - 14 THEN <<>> ELSE DrawCube(<<tower[i].x, 40 * i - 20, 0>>, tower[i].w, 40, 200, Color(i))], IF over = 0 THEN DrawCube(<<x, Up + 20, 0>>, tower[Len(tower)].w, 40, 200, WHITE) ELSE <<>>>>), DrawTextCentered(Len(tower) - 1, 180, 60, 60, WHITE), Say("space")>>
Sound == IF Len(tower') > Len(tower) THEN PlayTone(MidiNote(60 + Min(30, Len(tower))), 120) ELSE <<>>
AlwaysNoWider == \A i \in 1..(Len(tower) - 1) : tower[i + 1].w <= tower[i].w
Small == Len(tower) < 3
```

## Down the tunnel
Rings that come out of the dark, and a hole in each.

Only the distance is state. Everything else, the bends and the holes, is worked out from it, so the tunnel has no end and takes no room.

Also: tube, tunnel, runner.

```tla
VARIABLES t, a, hits
Init == t = 0 /\ a = 0 /\ hits = 0
Gap(i) == (Scatter(i * 3) * 36) % 360
Next == \E keys \in KeysDown({"left", "right"}) :
    LET i == t \div 60  far == Abs(((a - Gap(i) + 540) % 360) - 180) IN
    a' = (a + 4 * Axis(keys, "right", "left")) % 360 /\ t' = (t + 1) % 60000 /\ hits' = IF t % 60 = 0 /\ t > 60 /\ far > 50 THEN (hits + 1) % 100 ELSE hits
Eye == Camera3D(<<0, 0, 300>>, <<0, 0, 0>>, <<0, 1, 0>>, 70, CAMERA_PERSPECTIVE)
Draw == <<ClearBackground(<<14, 14, 30>>), Mode3D(Eye, <<{LET z == 14 * (t - 60 * i) IN {IF Abs(((30 * k - Gap(i) + 540) % 360) - 180) < 45 THEN <<>> ELSE Turn3D(<<0, 0, 0>>, <<0, 0, 1>>, 30 * k, DrawCube(<<150, 0, z>>, 40, 74, 30, IF i % 2 = 0 THEN SKYBLUE ELSE VIOLET)) : k \in 0..11} : i \in ((t \div 60) + 1)..((t \div 60) + 5)}, Turn3D(<<0, 0, 0>>, <<0, 0, 1>>, a, DrawSphere(<<140, 0, 0>>, 16, GOLD))>>), DrawText(<<"hits", hits>>, 12, 40, 20, RED), Say("go round to where the ring is open")>>
Effects == IF hits' # hits THEN Shake(10, 200) ELSE <<>>
```

## Domino day
One falls, and it touches the next.

Each has an angle. It starts to fall when the one before has reached it. No physics at all, and everyone watches to the end.

Also: dominoes, chain, falling.

```tla
N == 24
VARIABLE fall
Init == fall = [i \in 1..N |-> 0]
Next == \E taps \in KeysPressed({"space"}) :
    fall' = IF "space" \in taps THEN (IF fall[1] = 0 THEN [fall EXCEPT ![1] = 1] ELSE [i \in 1..N |-> 0]) ELSE [i \in 1..N |-> IF fall[i] > 0 \/ (i > 1 /\ fall[i - 1] > 28) THEN Min(IF i = N THEN 90 ELSE 68, fall[i] + 2 + fall[i] \div 12) ELSE 0]
Place(i) == <<(260 * Sin(14 * i - 175)) \div 1000, 0, (200 * Cos(14 * i - 175)) \div 1000>>
Eye == Camera3D(<<0, 420, 560>>, <<0, 0, 20>>, <<0, 1, 0>>, 45, CAMERA_PERSPECTIVE)
Draw == <<ClearBackground(<<250, 232, 210>>), Mode3D(Eye, <<DrawPlane(<<0, 0, 0>>, <<760, 620>>, <<196, 160, 130>>), [i \in 1..N |-> Turn3D(Place(i), <<0, 1, 0>>, 14 * i - 85, Turn3D(Place(i), <<1, 0, 0>>, fall[i], DrawCube(<<Place(i)[1], 40, Place(i)[3]>>, 44, 80, 12, <<RED, GOLD, LIME, SKYBLUE>>[1 + (i % 4)])))]>>), Say("space pushes the first, and puts them up again")>>
Sound == IF \E i \in 2..N : fall[i] = 0 /\ fall'[i] > 0 THEN PlayToneEx("square", 900, 500, 25, 25) ELSE <<>>
```

## Flat people in a deep world
Pictures that stand up, in a room that is really there.

Everything has a place in space, and is drawn flat on the screen: what is farther comes first, higher and smaller. No model has to be made.

Also: 2.5D, billboards, depth sorting, beat them up.

```tla
VARIABLE me
Init == me = <<320, 60>>
Next == \E keys \in KeysDown({"left", "right", "up", "down"}) : me' = <<Clamp(me[1] + 4 * Axis(keys, "left", "right"), 40, 600), Clamp(me[2] + 2 * Axis(keys, "down", "up"), 0, 150)>>      \* across, and into the depth
Scale(z) == 100 - (z * 45) \div 150
Spot(p) == <<320 + ((p[1] - 320) * Scale(p[2])) \div 100, 330 - p[2]>>
Trees == {<<120, 40>>, <<260, 110>>, <<430, 80>>, <<540, 20>>, <<360, 140>>}
Draw == <<Meadow, DrawRectangle(0, 175, 640, 185, <<150, 200, 130>>), LET Row(z) == <<{LET s == Spot(q) IN DrawThing("tree", s[1], s[2] - (62 * Scale(z)) \div 100, (12 * Scale(z)) \div 100) : q \in {q \in Trees : q[2] = z}}, IF me[2] = z THEN LET s == Spot(me)  w == (60 * Scale(z)) \div 100 IN <<DrawEllipse(s[1], s[2], w \div 2, 6, <<60, 110, 70>>), DrawRectangleRounded(Rectangle(s[1] - w \div 4, s[2] - w, w \div 2, w), 40, 6, ORANGE), DrawCircle(s[1], s[2] - w, w \div 4, BEIGE)>> ELSE <<>>>> IN [i \in 1..151 |-> IF (151 - i) = me[2] \/ \E q \in Trees : q[2] = 151 - i THEN Row(151 - i) ELSE <<>>], Say("up goes into the depth. walk behind the trees")>>
```
