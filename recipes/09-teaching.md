# Teaching

The level is the manual, and nobody reads the other one.

## One way out
Put him where the only thing to do is what you want to teach.

No text: a wall, a gap, and a button that makes him jump. Nobody can go on without having learnt it, and nobody has been told anything.

Also: funnel, first screen, tutorial level, readability.

```tla
Rocks == {Rectangle(0, 300, 640, 60), Rectangle(300, 250, 50, 50), Rectangle(-10, 0, 10, 400)}
VARIABLES man, v, tried
Init == man = Man(60, 266) /\ v = 0 /\ tried = 0
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"space"}) :
    LET up == IF "space" \in taps /\ OnFloor(man, Rocks) THEN -14 ELSE v + 1  to == Move(man, <<4 * Axis(keys, "left", "right"), up>>, Rocks)
    IN  man' = (IF to.x > 610 THEN Man(60, 266) ELSE to) /\ v' = (IF to.y = man.y + up THEN up ELSE 0) /\ tried' = IF to.x = 276 THEN tried + 1 ELSE 0
Draw == <<Meadow, DrawSolids(Rocks), DrawThing("flag", 590, 250, 10), DrawMan(man, 1, v), IF tried > 120 THEN <<DrawRectangleRounded(Rectangle(210, 170, 90, 34), 40, 6, WHITE), DrawTextCentered("space", 255, 177, 20, BLACK)>> ELSE <<>>, Say("get to the flag")>>
```

## First without danger
Every idea is shown, then tried where it can hurt, then turned round.

The same platform three times: over grass, over spikes, and moving. By the third nobody thinks about the first any more, and that is learning.

Also: safe practice, introduce a hazard, kishotenketsu.

```tla
Safe  == Rectangle(0, 330, 1300, 60)
VARIABLES man, v, t
Lift == Rectangle(1080 + (Sin(t) * 70) \div 1000, 230, 90, 14)
Rocks == {Rectangle(0, 270, 160, 200), Safe, Rectangle(240, 230, 90, 14), Rectangle(420, 270, 200, 200), Rectangle(720, 230, 90, 14), Rectangle(900, 270, 100, 200), Lift, Rectangle(1230, 270, 300, 200)}
Init == man = Man(60, 236) /\ v = 0 /\ t = 0
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"space"}) :
    LET up == IF "space" \in taps /\ OnFloor(man, Rocks) THEN -14 ELSE Min(12, v + 1)  to == Move(man, <<4 * Axis(keys, "left", "right"), up>>, Rocks)
        burnt == to.y > 290 /\ to.x \in 600..1240
    IN  t' = (t + 1) % 360 /\ man' = (IF burnt THEN Man(560, 200) ELSE IF to.x > 1480 THEN Man(60, 236) ELSE to) /\ v' = IF burnt \/ to.y # man.y + up THEN 0 ELSE up
Draw == <<Meadow, Mode2D(Camera2D(<<320, 0>>, <<Max(320, man.x), 0>>, 0, 100), <<DrawSolids(Rocks \ {Safe}), DrawRectangle(0, 330, 600, 40, LIME), {DrawTriangle(<<620 + 20 * i, 360>>, <<640 + 20 * i, 360>>, <<630 + 20 * i, 326>>, LIGHTGRAY) : i \in 0..30}, DrawMan(man, 1, v)>>), Say("go on to the right")>>
```

## Watch somebody else
See it work before you need it.

Let an animal do it, in the way of the hero, over and over. Nobody has ever failed to understand a slime that is thrown up by a mushroom.

Also: show do not tell, demonstration, ghost.

```tla
Rocks == {Rectangle(0, 300, 640, 60), Rectangle(440, 160, 200, 140)}
VARIABLES man, v, t
Bed == 340..400
Init == man = Man(60, 266) /\ v = 0 /\ t = 0
Next == \E keys \in KeysDown({"left", "right"}) :
    LET on == man.y = 266 /\ man.x + 12 \in Bed  up == IF on THEN -20 ELSE v + 1  to == Move(man, <<4 * Axis(keys, "left", "right"), up>>, Rocks)
    IN  t' = (t + 1) % 200 /\ man' = [to EXCEPT !.x = Clamp(@, 0, 616)] /\ v' = IF to.y = man.y + up THEN up ELSE 0
Slime == IF t < 110 THEN <<150 + 2 * t, 288>> ELSE LET a == t - 110 IN <<370 + Min(2 * a, 160), Min(288 - 14 * a + (a * a) \div 4, IF a > 35 THEN 148 ELSE 999)>>
Draw == <<Meadow, DrawSolids(Rocks), DrawEllipse(370, 300, 40, 14, RED), {DrawCircle(350 + 20 * i, 296, 4, WHITE) : i \in 0..2}, DrawThing("slime", Slime[1], Slime[2], 3), DrawThing("flag", 600, 110, 10), DrawMan(man, 1, v), Say("how does one get up there?")>>
```

## Follow the coins
A row of things that shine is an arrow that nobody resents.

Lay them along the line of the jump that you have in mind. Put one where he does not dare to go, and he will.

Also: breadcrumbs, coins as guides, path.

```tla
Rocks == {Rectangle(0, 300, 200, 60), Rectangle(330, 240, 90, 120), Rectangle(520, 170, 120, 190)}
Coins == <<<<150, 280>>, <<200, 236>>, <<245, 206>>, <<290, 200>>, <<340, 210>>, <<400, 180>>, <<440, 140>>, <<485, 120>>, <<530, 130>>, <<590, 150>>>>
VARIABLES man, v, left
Init == man = Man(30, 266) /\ v = 0 /\ left = DOMAIN Coins
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"space"}) :
    LET up == IF "space" \in taps /\ OnFloor(man, Rocks) THEN -15 ELSE Min(12, v + 1)  to == Move(man, <<4 * Axis(keys, "left", "right"), up>>, Rocks)
    IN  /\ man' = (IF to.y > 360 \/ to.x > 612 THEN Man(30, 266) ELSE [to EXCEPT !.x = Max(0, @)]) /\ v' = (IF to.y = man.y + up THEN up ELSE 0)
        /\ left' = IF to.x > 612 THEN DOMAIN Coins ELSE {i \in left : Distance(<<man.x + 12, man.y + 17>>, Coins[i]) > 30}
Draw == <<Meadow, DrawSolids(Rocks), {DrawThing("coin", Coins[i][1], Coins[i][2], 3) : i \in left}, DrawMan(man, 1, v), Say("take them all")>>
```

## A tower to steer by
One tall thing in each place, and nobody is lost.

It must be seen from most of the area and look like nothing else. Then a map is a pleasure and not a need.

Also: landmark, weenie, orientation, 3D navigation.

```tla
VARIABLES at, way
Tower == <<0, -900>>
Init == at = <<0, 600>> /\ way = 90
Next == \E keys \in KeysDown({"left", "right", "up", "down"}) :
    way' = (way + 2 * Axis(keys, "left", "right") + 360) % 360 /\ at' = LET to == Polar(at, way + 180, 10 * Axis(keys, "down", "up")) IN <<Clamp(to[1], -1500, 1500), Clamp(to[2], -800, 1500)>>
Eye == Camera3D(<<at[1], 80, at[2]>>, <<Polar(at, way + 180, 100)[1], 86, Polar(at, way + 180, 100)[2]>>, <<0, 1, 0>>, 60, CAMERA_PERSPECTIVE)
Draw == <<ClearBackground(<<168, 200, 230>>), Mode3D(Eye, <<DrawPlane(<<0, 0, 0>>, <<6000, 6000>>, <<110, 160, 110>>),
          {DrawCube(<<(i * 577) % 3000, 90, 0 - ((i * 911) % 2200) + 1200>>, 160, 180, 160, <<150, 140, 130>>) : i \in 1..14}, {DrawCube(<<0 - ((i * 677) % 3000), 90, 1200 - ((i * 811) % 2200)>>, 160, 180, 160, <<140, 130, 120>>) : i \in 1..14},
          DrawCylinder(<<Tower[1], 0, Tower[2]>>, 60, 90, 700, 12, RAYWHITE), DrawCylinder(<<Tower[1], 700, Tower[2]>>, 0, 110, 200, 12, RED)>>), Say("walk about, and find the way back to the tower")>>
```

## What looks alike is alike
If it broke once, it breaks wherever it is.

One look for whatever can be broken, climbed or feared, and never that look for anything else. One lie, and nobody trusts the scenery again.

Also: visual language, consistency, affordance.

```tla
Things_ == << "crate", "chest", "crate", "skull", "crate", "skull" >>
Breaks == {"crate"}
Hurts  == {"skull"}
VARIABLES x, gone, hurt
Place(i) == 70 + 90 * i
Init == x = 60 /\ gone = {} /\ hurt = 0
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"space"}) :
    LET near == {i \in DOMAIN Things_ \ gone : Abs(Place(i) - x) < 46}
    IN  /\ x' = Clamp(x + 4 * Axis(keys, "left", "right"), 20, 620) /\ gone' = (IF "space" \in taps THEN gone \cup {i \in near : Things_[i] \in Breaks} ELSE gone)
        /\ hurt' = IF \E i \in near : Things_[i] \in Hurts /\ Abs(Place(i) - x) < 24 THEN 20 ELSE Max(0, hurt - 1)
Draw == <<Room, DrawSolids({Rectangle(0, 300, 640, 60)}), {DrawThing(Things_[i], Place(i), 278, 5) : i \in DOMAIN Things_ \ gone}, DrawHero(x, 300, 1, IF hurt > 0 THEN "hurt" ELSE "stand"), Say("space breaks what can be broken")>>
```

## Help that waits
A hint comes when you have failed three times, or stood still for long.

Then a nudge, and later a plain word. Count failures and silence, and start again at each success. And a switch to be rid of it for good.

Also: delayed hint, adaptive tutorial, stuck.

```tla
VARIABLES code, tries, still, open
Right == <<2, 3, 1>>
Init == code = <<>> /\ tries = 0 /\ still = 0 /\ open = 0
Next == \E taps \in KeysPressed({"1", "2", "3"}) :
    LET n == IF "1" \in taps THEN 1 ELSE IF "2" \in taps THEN 2 ELSE 3  now == IF taps = {} THEN code ELSE Append(code, n)  full == Len(now) = 3
    IN  /\ code' = (IF full THEN <<>> ELSE now) /\ still' = (IF taps # {} THEN 0 ELSE Min(still + 1, 999)) /\ open' = (IF full /\ now = Right THEN 120 ELSE Max(0, open - 1))
        /\ tries' = IF full THEN (IF now = Right THEN 0 ELSE tries + 1) ELSE tries
Draw == <<Room, IF open > 0 THEN DrawThing("opened", 320, 160, 12) ELSE DrawThing("chest", 320, 160, 12), [i \in DOMAIN code |-> DrawText(code[i], 260 + 40 * i, 240, 40, GOLD)],
          IF tries >= 5 \/ still > 900 THEN DrawTextCentered("two, three, one", 320, 300, 20, LIME) ELSE IF tries >= 3 \/ still > 500 THEN DrawTextCentered("it begins with a two", 320, 300, 20, GRAY) ELSE <<>>, Say("three numbers: 1, 2 or 3")>>
```

## A door you cannot open yet
See the lock first, then find the key, and come back.

Show the obstacle early, and lay the way home past it. An old wall that becomes a new door is worth ten new rooms.

Also: gating, metroidvania, lock and key, foreshadowing.

```tla
Rocks == {Rectangle(0, 300, 1400, 60)}
VARIABLES x, has, open
Init == x = 100 /\ has = FALSE /\ open = FALSE
Next == \E keys \in KeysDown({"left", "right"}) :
    LET to == Clamp(x + 6 * Axis(keys, "left", "right"), 20, 1380)  blocked == ~has /\ to < 60
    IN  x' = (IF blocked THEN x ELSE to) /\ has' = (has \/ x > 1250) /\ open' = (open \/ (has /\ x < 80))
Draw == <<Room, Mode2D(Camera2D(<<320, 0>>, <<Clamp(x, 320, 1080), 0>>, 0, 100), <<DrawSolids(Rocks), IF open THEN DrawShape("door", 50, 250, 10, <<255, 236, 160>>) ELSE DrawThing("door", 50, 250, 10), IF has THEN <<>> ELSE DrawThing("key", 1290, 270, 4), DrawHero(x, 300, 1, IF (x \div 14) % 2 = 0 THEN "run1" ELSE "run2")>>),
          IF has THEN DrawThing("key", 610, 56, 4) ELSE <<>>, Say(IF open THEN "home again" ELSE IF has THEN "where was that door?" ELSE IF x < 110 THEN "it is locked" ELSE "go on")>>
```

## The way back is short
After a long way round, a door opens to where you began.

A ladder let down, a bolt that is only on the far side. The map folds, and it feels like coming home. Let the beginning be seen before the door is.

Also: shortcut, unlock from behind, loop.

```tla
Window == [title |-> "The way back is short", width |-> 640, height |-> 360, tps |-> 12]
Map == <<"................", ".##############.", ".#............#.", ".#.##########.#.", ".#.#........#.#.", ".#.#.######.#.#.", ".#.#......#...#.", ".#.######.#####.", ".#........#.....">>
Open == CellsWith(Map, {"."})
Bolt == <<2, 8>>
VARIABLES me, free
Init == me = <<1, 8>> /\ free = FALSE
Next == \E keys \in KeysDown(DOMAIN Toward) :
    LET In == IF free THEN Open \cup {Bolt} ELSE Open  go == <<me[1] + Axis(keys, "left", "right"), me[2]>>  by == <<me[1], me[2] + Axis(keys, "up", "down")>>
    IN  me' = (IF go \in In /\ go # me THEN go ELSE IF by \in In THEN by ELSE me) /\ free' = (free \/ me = <<3, 8>>)
Inside == {c \in Open : c[1] \in 3..14 /\ c[2] \in 3..9}
Draw == <<ClearBackground(<<28, 30, 52>>), {DrawRectangleRec(CellRec(c, 40), IF c \in Inside THEN <<90, 80, 60>> ELSE <<60, 64, 104>>) : c \in Open}, IF free THEN DrawRectangleRec(CellRec(Bolt, 40), GOLD) ELSE DrawThing("door", 60, 300, 4), Smooth("me", 83, DrawHero(me[1] * 40 - 20, me[2] * 40 - 2, 1, "stand")), DrawText(IF free THEN "the bolt is open" ELSE "the door is bolted from the other side", 180, 330, 20, WHITE)>>
```

## A place to try things
A room where nothing can go wrong.

Give every move a use there, and no foes. Make it the first room, or the one that he comes home to, and never lock him in.

Also: playground, sandbox, hub, practice.

```tla
Rocks == {Rectangle(0, 320, 640, 40), Rectangle(80, 240, 80, 12), Rectangle(200, 170, 80, 12), Rectangle(460, 120, 30, 200), Rectangle(580, 60, 30, 200)}
VARIABLES man, v, two, balls
Init == man = Man(300, 286) /\ v = 0 /\ two = TRUE /\ balls = [i \in 1..3 |-> [x |-> 330 + 40 * i, y |-> 300, dx |-> 0, dy |-> 0]]
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"space"}) :
    LET go == Axis(keys, "left", "right")  stand == OnFloor(man, Rocks)  wall == go # 0 /\ Overlaps([man EXCEPT !.x = @ + go], Rocks)
        jump == "space" \in taps /\ (stand \/ wall \/ two)  up == IF jump THEN -13 ELSE IF wall /\ v > 0 THEN 2 ELSE Min(12, v + 1)  to == Move(man, <<4 * go, up>>, Rocks)
    IN  /\ man' = [to EXCEPT !.x = Clamp(@, 0, 616), !.y = Max(@, -60)] /\ v' = (IF to.y = man.y + up THEN up ELSE 0) /\ two' = (stand \/ wall \/ (two /\ ~jump))
        /\ balls' = [i \in DOMAIN balls |-> LET b == balls[i]  hit == Abs(b.x - man.x - 12) < 22 /\ Abs(b.y - man.y - 17) < 26 IN
              IF hit THEN [b EXCEPT !.dx = 4 * go + Sign(b.x - man.x - 12) * 3, !.dy = -9, !.y = @ - 9] ELSE [b EXCEPT !.x = Clamp(@ + b.dx, 10, 440), !.dx = IF @ + b.x \in 10..440 THEN @ ELSE -@, !.y = Min(310, @ + b.dy), !.dy = IF b.y + @ >= 310 THEN (IF @ > 3 THEN -(@ * 2) \div 3 ELSE 0) ELSE @ + 1]]
Draw == <<Room, DrawSolids(Rocks), [i \in DOMAIN balls |-> DrawCircle(balls[i].x, balls[i].y, 10, <<RED, GOLD, SKYBLUE>>[i])], DrawMan(man, 1, v), Say("jump, jump again, climb the walls, kick the balls")>>
```

## It says so when you can
A prompt that is there only as long as it is needed.

Show the key beside the thing that it is for. When it has been done twice, never show it again.

Also: contextual tutorial, first use, prompt.

```tla
VARIABLES x, done, t
Init == x = 100 /\ done = 0 /\ t = 0
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"space"}) :
    LET at == x \in 380..460 /\ t = 0 /\ "space" \in taps IN x' = Clamp(x + 4 * Axis(keys, "left", "right"), 20, 620) /\ done' = (IF at THEN done + 1 ELSE done) /\ t' = IF at THEN 60 ELSE Max(0, t - 1)
Draw == <<Room, DrawSolids({Rectangle(0, 300, 640, 60)}), IF t > 0 THEN DrawThing("opened", 420, 279, 6) ELSE DrawThing("chest", 420, 276, 6), IF t > 0 THEN DrawThing("coin", 420, 240 - (60 - t), 4) ELSE <<>>,
          IF done < 2 /\ x \in 380..460 /\ t = 0 THEN <<DrawRectangleRounded(Rectangle(380, 190, 80, 30), 40, 6, WHITE), DrawTextCentered("space", 420, 195, 20, BLACK)>> ELSE <<>>, DrawHero(x, 300, 1, "stand"), Say("opened " \o ToString(done) \o " times")>>
```
