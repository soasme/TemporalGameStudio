# Moving

It should be fun to go about in an empty room, before there is a level.

## A jump from its height and its time
Say how high and how long, and let the sums find the gravity.

For a height h and t ticks to the top, gravity is 2h / t² and the first speed 2h / t. Counting in hundredths of a pixel keeps the whole numbers honest. Slide the two numbers: this is how to look for a jump.

Also: jump arc, gravity, jump height, apex.

```tla
High == 100    \* pixels
Up   == 22     \* ticks to the top
Gravity == (200 * High) \div (Up * Up)
VARIABLES y, v
Init == y = 0 /\ v = 0
Next == \E taps \in KeysPressed({"space"}) :
    LET up == IF y = 0 /\ "space" \in taps THEN Gravity * Up ELSE v - Gravity
    IN  y' = Max(0, y + up) /\ v' = IF y + up <= 0 THEN 0 ELSE up
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawLine(200, 300 - High, 440, 300 - High, GOLD), DrawHero(320, 300 - y \div 100, 1, IF y > 0 THEN "jump" ELSE "stand"), Say("space jumps just as high as the line")>>
```

## A tap hops, a hold leaps
How long you hold the button is how high you go.

When the button is let go on the way up, cut the speed to less than a half. One button becomes a whole range of jumps.

Also: variable jump height, short hop.

```tla
With == 1
VARIABLES y, v
Init == y = 0 /\ v = 0
Next == \E keys \in KeysDown({"space"}), taps \in KeysPressed({"space"}) :
    LET up == IF y = 0 THEN (IF "space" \in taps THEN 16 ELSE 0)
              ELSE IF With = 1 /\ v > 4 /\ "space" \notin keys THEN (v * 2) \div 5 ELSE v - 1
    IN  y' = Max(0, y + up) /\ v' = IF y + up <= 0 THEN 0 ELSE up
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), {DrawRectangle(400, 300 - 40 * i, 80, 6, GOLD) : i \in 1..3}, DrawHero(320, 300 - y, 1, IF y > 0 THEN "jump" ELSE "stand"), Say("tap space, then hold it")>>
```

## Down is faster than up
A jump that falls quicker than it rises has weight.

Use up to twice the gravity on the way down, and put a limit on the fall. The same gravity both ways feels like the moon. That may be what you want, but want it.

Also: fall gravity, fast fall.

```tla
With == 1
VARIABLES y, v      \* in tenths
Init == y = 0 /\ v = 0
Next == \E taps \in KeysPressed({"space"}) :
    LET up == IF y = 0 THEN (IF "space" \in taps THEN 130 ELSE 0) ELSE Max(-150, v - (IF v < 0 /\ With = 1 THEN 12 ELSE 6))
    IN  y' = Max(0, y + up) /\ v' = IF y + up <= 0 THEN 0 ELSE up
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(320, 300 - y \div 10, 1, IF y > 0 THEN "jump" ELSE "stand"), Say("feel how it comes down")>>
```

## A breath at the top
Hold the button, and the top of the jump lasts a little longer.

Halve the gravity while the speed is near nothing and the button is held. It is the moment in which you choose where to land.

Also: hang time, apex modifier.

```tla
With == 1
VARIABLES x, y, v      \* in tenths
Init == x = 3200 /\ y = 0 /\ v = 0
Next == \E keys \in KeysDown({"left", "right", "space"}), taps \in KeysPressed({"space"}) :
    LET hangs == With = 1 /\ Abs(v) < 28 /\ "space" \in keys
        up == IF y = 0 THEN (IF "space" \in taps THEN 130 ELSE 0) ELSE Max(-150, v - (IF hangs THEN 2 ELSE 7))
    IN  y' = Max(0, y + up) /\ v' = (IF y + up <= 0 THEN 0 ELSE up) /\ x' = Clamp(x + 40 * Axis(keys, "left", "right"), 200, 6200)
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(x \div 10, 300 - y \div 10, 1, IF y > 0 THEN "jump" ELSE "stand"), Say("hold space, and steer at the top")>>
```

## Quick to start, quicker to stop
He is fast almost at once, and turns even faster.

Three numbers: for speeding up, for slowing down, and for turning round, which is the largest. Four to seven ticks to full speed feels alive. One number for all of it feels like ice.

Also: acceleration, deceleration, friction.

```tla
With == 1
Fast == 50     \* tenths of a pixel a tick
Start == 9
Stop  == 12
Turn  == 20
VARIABLES x, v
Init == x = 3200 /\ v = 0
Next == \E keys \in KeysDown({"left", "right"}) :
    LET go == Axis(keys, "left", "right")
        by == IF With = 0 THEN 2 ELSE IF go = 0 THEN Stop ELSE IF go * v < 0 THEN Turn ELSE Start
    IN  v' = Approach(v, go * Fast, by) /\ x' = Clamp(x + v', 200, 6200)
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(x \div 10, 300, IF v < 0 THEN -1 ELSE 1, IF v = 0 THEN "stand" ELSE IF (x \div 120) % 2 = 0 THEN "run1" ELSE "run2"), DrawBar(270, 330, 100, 8, Abs(v), Fast, GOLD), Say("run, stop, turn")>>
```

## Steer in the air
A jump that was begun badly can still end well.

Give the air most of the push that the ground has, and no friction. With none at all, each jump is a promise. That is a style too, if the levels know of it.

Also: air control, turnaround.

```tla
Air == 70      \* percent of the push that there is on the ground
VARIABLES x, y, v, dx
Init == x = 1000 /\ y = 0 /\ v = 0 /\ dx = 0
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"space"}) :
    LET go == Axis(keys, "left", "right")
        up == IF y = 0 THEN (IF "space" \in taps THEN 14 ELSE 0) ELSE v - 1
        by == IF y = 0 THEN 8 ELSE IF go = 0 THEN 0 ELSE (8 * Air) \div 100
    IN  /\ dx' = Approach(dx, 45 * go, by) /\ x' = Clamp(x + dx', 200, 6200)
        /\ y' = Max(0, y + up) /\ v' = IF y + up <= 0 THEN 0 ELSE up
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(x \div 10, 300 - y, IF dx < 0 THEN -1 ELSE 1, IF y > 0 THEN "jump" ELSE "stand"), Say("jump, and change your mind")>>
```

## Speed that you keep
What you won on the way down, you have on the way up.

Do not cut a speed to the fastest run. Let what is above it go away slowly, so that a good line through a level pays.

Also: momentum, slopes, conserve speed.

```tla
With == 1
Run == 45
Lose == 1      \* of the speed above a run, in each tick
VARIABLES x, v
High(at) == 60 + (Cos((at \div 10) % 360) * 50) \div 1000          \* a valley, and a hill, and a valley
Slope(at) == High(at + 100) - High(at)                              \* over ten pixels
Init == x = 100 /\ v = 0
Next == \E keys \in KeysDown({"left", "right"}) :
    LET go   == Axis(keys, "left", "right")
        push == IF Abs(v) > Run /\ go * v > 0 THEN v - Sign(v) * Lose ELSE Approach(v, go * Run, 4)
        roll == push - Slope(x)
    IN  v' = (IF With = 1 THEN Clamp(roll, -130, 130) ELSE Clamp(roll, -Run, Run)) /\ x' = Wrap(x + v', 0, 7200)
Draw == <<Meadow, {DrawRectangle(10 * i, 300 - High(100 * i), 10, 300, <<96, 190, 110>>) : i \in 0..63}, DrawHero(x \div 10, 302 - High(x), IF v < 0 THEN -1 ELSE 1, IF (x \div 120) % 2 = 0 THEN "run1" ELSE "run2"),
          DrawBar(12, 44, 200, 10, Abs(v), 130, IF Abs(v) > Run THEN GOLD ELSE LIME), Say("run down the hill")>>
```

## Dash
A burst of speed: one straight answer to danger.

A fixed speed for a fixed time, and no falling meanwhile. Then the hands are given back with some of the speed left. One dash until the feet touch the ground again.

Also: air dash, burst.

```tla
Speed == 14
Long  == 10    \* ticks
Rocks == {Rectangle(0, 300, 200, 60), Rectangle(420, 300, 220, 60), Rectangle(200, 350, 220, 10)}
VARIABLES man, v, side, dash, has
Init == man = Man(60, 266) /\ v = 0 /\ side = 1 /\ dash = 0 /\ has = TRUE
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"space", "x"}) :
    LET go    == Axis(keys, "left", "right")
        stand == OnFloor(man, Rocks)
        begin == "x" \in taps /\ has
        now   == IF begin THEN Long ELSE Max(0, dash - 1)
        up    == IF now > 0 THEN 0 ELSE IF "space" \in taps /\ stand THEN -13 ELSE v + 1
        to    == Move(man, <<IF now > 0 THEN side * Speed ELSE 4 * go, up>>, Rocks)
    IN  /\ man' = [to EXCEPT !.x = Clamp(@, 0, 616)] /\ v' = (IF to.y = man.y + up THEN up ELSE 0) /\ side' = (IF go = 0 \/ now > 0 THEN side ELSE go)
        /\ dash' = now /\ has' = ((has \/ stand) /\ ~begin)
Draw == <<Meadow, DrawSolids(Rocks), {DrawHeroShape(man.x + 12 - side * 20 * i, man.y + 34, side, "run1", <<255, 255, 255, (20 * dash) \div i>>) : i \in 1..3}, DrawMan(man, side, v), Say("jump, and x to dash")>>
```

## Leave early
The end of one move can be cut short by the beginning of another.

A stroke has a start, a moment that counts, and a recovery. Let a step or a dash cut the recovery, never the start. It looks the same and feels twice as quick.

Also: cancel, animation cancelling, recovery.

```tla
With == 1
VARIABLES x, t      \* t: ticks of the stroke, 0 is none. 1 to 8 start, to 14 it cuts, to 40 he recovers
Init == x = 200 /\ t = 0
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"space"}) :
    LET go   == Axis(keys, "left", "right")
        free == t = 0 \/ (With = 1 /\ t > 14)
    IN  /\ x' = Clamp(x + (IF free THEN 4 * go ELSE 0), 20, 620)
        /\ t' = IF free /\ "space" \in taps THEN 1 ELSE IF t = 0 \/ t = 40 \/ (free /\ go # 0) THEN 0 ELSE t + 1
Draw == <<Room, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(x, 300, 1, IF t \in 1..14 THEN "run1" ELSE "stand"),
          IF t \in 9..40 THEN DrawThing("sword", x + 34, 284 - Max(0, 12 - t) * 4, 4) ELSE <<>>, DrawBar(x - 30, 320, 60, 8, 40 - t, 40, IF t \in 1..14 THEN RED ELSE LIME), Say("space strikes. then walk on at once")>>
```

## Feet on the hill
Running down a slope is running, and not a row of small falls.

If the hero stood on the ground in the last tick and did not jump, put him on the ground in this one, as far as a step down. Let go at a jump, and at ramps that are meant to throw him.

Also: slopes, ground snapping.

```tla
With == 1
Step == 14     \* pixels down that the feet follow
Ground(x) == 300 - 60 - ((Sin((x * 360) \div 320) * 50) \div 1000)
VARIABLES x, y, v
Init == x = 40 /\ y = Ground(40) /\ v = 0
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"space"}) :
    LET to    == Clamp(x + 5 * Axis(keys, "left", "right"), 10, 630)
        stood == y = Ground(x)
        jump  == stood /\ "space" \in taps
        up    == IF jump THEN -12 ELSE v + 1
        snap  == With = 1 /\ stood /\ ~jump /\ Ground(to) - y <= Step
    IN  /\ x' = to /\ y' = (IF snap THEN Ground(to) ELSE Min(Ground(to), y + up)) /\ v' = IF y' = Ground(to) THEN 0 ELSE up
Draw == <<Meadow, {DrawRectangle(8 * i, Ground(8 * i + 4), 8, 200, <<96, 190, 110>>) : i \in 0..79}, DrawHero(x, y + 2, 1, IF y # Ground(x) THEN "jump" ELSE IF (x \div 12) % 2 = 0 THEN "run1" ELSE "run2"), Say("run downhill, and watch the feet")>>
```

## Every ground has its own feet
Ice, mud and grass feel different before you see that they are.

Give each its own push, friction and top speed, and change all of them by a half at least, or nobody will notice.

Also: surfaces, ice, mud, friction.

```tla
Kinds == << [name |-> "grass", color |-> LIME, push |-> 8, rub |-> 10, fast |-> 45], [name |-> "ice", color |-> SKYBLUE, push |-> 2, rub |-> 0, fast |-> 60],
            [name |-> "mud", color |-> BROWN, push |-> 4, rub |-> 20, fast |-> 15], [name |-> "sand", color |-> BEIGE, push |-> 5, rub |-> 8, fast |-> 30] >>
VARIABLES x, v
Under(at) == Kinds[1 + (at \div 1600)]
Init == x = 800 /\ v = 0
Next == \E keys \in KeysDown({"left", "right"}) :
    LET go == Axis(keys, "left", "right")  k == Under(x)
    IN  v' = Approach(v, go * k.fast, IF go = 0 THEN k.rub ELSE k.push) /\ x' = Clamp(x + v', 200, 6200)
Draw == <<Meadow, [i \in DOMAIN Kinds |-> <<DrawRectangle(160 * i - 160, 300, 160, 60, Kinds[i].color), DrawText(Kinds[i].name, 160 * i - 150, 330, 20, BLACK)>>], DrawHero(x \div 10, 300, IF v < 0 THEN -1 ELSE 1, IF (x \div 120) % 2 = 0 THEN "run1" ELSE "run2"), Say("run across all four")>>
```

## Double jump
One more jump, in the air.

Count the jumps that are left, and fill them up on the ground. Make the second a little lower, and let it set the speed, not add to it, so that it saves a fall. The checker sees to it that there is never a third.

Also: air jump, midair jump.

```tla
Jumps == 2
VARIABLES y, v, left, made
Init == y = 0 /\ v = 0 /\ left = Jumps /\ made = 0
Next == \E taps \in KeysPressed({"space"}) :
    LET jump == "space" \in taps /\ left > 0
        up   == IF jump THEN (IF y = 0 THEN 14 ELSE 12) ELSE v - 1
        land == y + up <= 0
    IN  /\ y' = Max(0, y + up) /\ v' = (IF land THEN 0 ELSE Max(up, -14)) /\ left' = (IF land THEN Jumps ELSE left - One(jump)) /\ made' = IF land THEN 0 ELSE made + One(jump)
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(320, 300 - y, 1, IF y > 0 THEN "jump" ELSE "stand"), [i \in 1..left |-> DrawCircle(300 + 12 * i, 330, 4, GOLD)], Say("space, and space again")>>
Effects == IF v' = 12 /\ y > 0 THEN Burst(<<320, 300 - y>>, 8, WHITE, 120, 300) ELSE <<>>
AlwaysTwoAtMost == made <= Jumps
```

## Slide down a wall, and kick off
Lean against a wall and you fall slowly, and from there you can jump away.

While falling and pushing into a wall, limit the fall. A jump from there goes up and away, and for some ticks the keys do not count, or the hero would stick to the same wall for ever.

Also: wall slide, wall jump.

```tla
Slow == 2      \* pixels a tick, down a wall
Rocks == {Rectangle(0, 340, 640, 20), Rectangle(120, 60, 40, 240), Rectangle(300, 0, 40, 220), Rectangle(480, 60, 40, 240)}
VARIABLES man, v, dx, lock
Init == man = Man(200, 306) /\ v = 0 /\ dx = 0 /\ lock = 0
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"space"}) :
    LET go    == Axis(keys, "left", "right")
        stand == OnFloor(man, Rocks)
        wall  == IF go # 0 /\ ~stand /\ Overlaps([man EXCEPT !.x = @ + go], Rocks) THEN go ELSE 0
        kick  == wall # 0 /\ "space" \in taps
        up    == IF kick THEN -12 ELSE IF "space" \in taps /\ stand THEN -13 ELSE IF wall # 0 THEN Min(Slow, v + 1) ELSE Min(10, v + 1)
        side  == IF kick THEN -5 * wall ELSE IF lock > 0 THEN dx ELSE 4 * go
        to    == Move(man, <<side, up>>, Rocks)
    IN  man' = [to EXCEPT !.x = Clamp(@, 0, 616), !.y = Max(@, -40)] /\ v' = (IF to.y = man.y + up THEN up ELSE 0) /\ dx' = side /\ lock' = IF kick THEN 10 ELSE Max(0, lock - 1)
Draw == <<Room, DrawSolids(Rocks), DrawMan(man, IF dx < 0 THEN -1 ELSE 1, v), Say("lean on a wall, and jump")>>
```

## Glide
Hold the button on the way down, and you sail.

A limit on the fall that is there only while the button is held, and a little more speed ahead.

Also: parachute, paraglider, hover.

```tla
Rocks == {Rectangle(0, 120, 120, 240), Rectangle(520, 300, 120, 60)}
VARIABLES man, v, sails
Init == man = Man(60, 86) /\ v = 0 /\ sails = FALSE
Next == \E keys \in KeysDown({"left", "right", "space"}), taps \in KeysPressed({"space"}) :
    LET stand == OnFloor(man, Rocks)
        sail  == ~stand /\ v > 0 /\ "space" \in keys
        up    == IF stand /\ "space" \in taps THEN -12 ELSE IF sail THEN 2 ELSE v + 1
        to    == Move(man, <<(IF sail THEN 5 ELSE 4) * Axis(keys, "left", "right"), up>>, Rocks)
    IN  man' = (IF to.y > 380 \/ to.x > 610 THEN Man(60, 40) ELSE [to EXCEPT !.x = Max(0, @)]) /\ v' = (IF to.y = man.y + up THEN up ELSE 0) /\ sails' = sail
Draw == <<Meadow, DrawSolids(Rocks), IF sails THEN DrawCircleSector(<<man.x + 12, man.y>>, 34, 180, 360, 16, ORANGE) ELSE <<>>, DrawMan(man, 1, v), Say("sail over to the other side")>>
```

## Ground pound
Turn in the air, wait a blink, and come down like a stone.

The short stop before the fall is what makes it heavy. Then fall at the greatest speed, shake the screen, and throw what stands near.

Also: slam, stomp.

```tla
VARIABLES y, v, wait, box
Init == y = 0 /\ v = 0 /\ wait = 0 /\ box = 0
Next == \E taps \in KeysPressed({"space", "down"}) :
    LET begin == "down" \in taps /\ y > 20 /\ wait = 0 /\ v > -20
        up    == IF wait > 1 \/ begin THEN 0 ELSE IF wait = 1 THEN -22 ELSE IF y = 0 THEN (IF "space" \in taps THEN 16 ELSE 0) ELSE IF v = -22 THEN v ELSE v - 1
        land  == y + up <= 0
    IN  /\ y' = Max(0, y + up) /\ v' = (IF land THEN 0 ELSE up) /\ wait' = (IF begin THEN 12 ELSE Max(0, wait - 1))
        /\ box' = IF land /\ up = -22 THEN 40 ELSE Max(0, box - 1)
Draw == <<Room, DrawSolids({Rectangle(0, 300, 640, 60)}), {DrawThing("crate", 320 + d, 285 - (box * (40 - box)) \div 8, 3) : d \in {-90, -140, 90, 140}}, DrawHero(320, 300 - y, 1, IF wait > 0 THEN "run2" ELSE IF y > 0 THEN "jump" ELSE "stand"), Say("jump, then down")>>
Effects == IF box' = 40 THEN <<Shake(12, 250), Burst(<<320, 300>>, 30, BEIGE, 300, 400)>> ELSE <<>>
Sound == IF box' = 40 THEN PlayToneEx("noise", 300, 60, 250, 90) ELSE <<>>
```

## Swing on a rope
Throw a hook, and let the fall become a swing.

A rope is an angle and a speed of turning. Gravity pulls the angle to the middle, by the sine of it. Let go, and the speed of the swing is the speed of the flight.

Also: grappling hook, pendulum, rope.

```tla
Long == 150    \* pixels of rope
Hook == <<320, 40>>
VARIABLES angle, turn, at, v, hangs      \* angle in tenths of a degree, 900 is straight down
Init == angle = 1500 /\ turn = 0 /\ at = Polar(Hook, 150, Long) /\ v = <<0, 0>> /\ hangs = TRUE
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"space"}) :
    IF hangs
    THEN LET spin == turn + (Cos(angle \div 10) * 13) \div 1000 - 2 * Axis(keys, "left", "right")
             to   == Polar(Hook, (angle + spin) \div 10, Long)
         IN  /\ turn' = (spin * 998) \div 1000 /\ angle' = angle + spin /\ at' = to
             /\ hangs' = ("space" \notin taps) /\ v' = <<-(spin * Long * Sin(angle \div 10)) \div 573000, (spin * Long * Cos(angle \div 10)) \div 573000>>
    ELSE IF at[2] > 380 \/ at[1] \notin -40..680 THEN angle' = 1500 /\ turn' = 0 /\ hangs' = TRUE /\ UNCHANGED <<at, v>>
         ELSE at' = <<at[1] + v[1], at[2] + v[2]>> /\ v' = <<v[1], v[2] + 1>> /\ UNCHANGED <<angle, turn, hangs>>
Draw == <<Room, DrawCircleV(Hook, 6, GOLD), IF hangs THEN DrawLineEx(Hook, at, 3, BEIGE) ELSE <<>>, DrawHero(at[1], at[2] + 34, IF turn > 0 THEN -1 ELSE 1, "jump"), Say("swing with left and right, let go with space")>>
```

## Ladder
At a ladder, up and down take over from gravity.

Two ways of moving, and a rule for each change between them: up takes hold, a jump lets go, and so does the end of the ladder.

Also: climbing, vine.

```tla
Rocks == {Rectangle(0, 320, 640, 40), Rectangle(200, 140, 240, 16)}
Rail  == Rectangle(300, 106, 40, 214)
VARIABLES man, v, climbs
Init == man = Man(100, 286) /\ v = 0 /\ climbs = FALSE
Next == \E keys \in KeysDown({"left", "right", "up", "down"}), taps \in KeysPressed({"space"}) :
    LET go    == Axis(keys, "up", "down")
        there == CheckCollisionRecs([man EXCEPT !.y = @ + 3 * go], Rail)
        now   == there /\ "space" \notin taps /\ (climbs \/ go # 0)
        up    == IF now THEN 3 * go ELSE IF "space" \in taps /\ (climbs \/ OnFloor(man, Rocks)) THEN -12 ELSE v + 1
        to    == Move(man, <<(IF now THEN 1 ELSE 4) * Axis(keys, "left", "right"), up>>, IF now THEN {Rectangle(0, 320, 640, 40)} ELSE Rocks)
    IN  man' = [to EXCEPT !.x = Clamp(@, 0, 616)] /\ climbs' = now /\ v' = IF now \/ to.y # man.y + up THEN 0 ELSE up
Draw == <<Room, DrawSolids(Rocks), DrawRectangle(304, 106, 4, 214, GOLD), DrawRectangle(332, 106, 4, 214, GOLD), {DrawRectangle(304, 112 + 16 * i, 32, 3, GOLD) : i \in 0..12}, DrawMan(man, 1, v), Say("up at the ladder, space to let go")>>
```

## Crouch
Smaller, slower, and through the gap.

Change the body, not only the picture. And before he stands up, ask whether there is room: a hero who grows into the ceiling is stuck. The checker tries every place where he could.

Also: duck, crawl.

```tla
With == 1
Rocks == {Rectangle(0, 300, 640, 60), Rectangle(240, 180, 160, 96)}
VARIABLE man
Tall(m) == [m EXCEPT !.y = 266, !.height = 34]
Low(m)  == [m EXCEPT !.y = 280, !.height = 20]
Init == man = Man(100, 266)
Next == \E keys \in KeysDown({"left", "right", "down"}) :
    LET bent == man.height = 20
        want == IF "down" \in keys \/ (bent /\ With = 1 /\ Overlaps(Tall(man), Rocks)) THEN Low(man) ELSE Tall(man)
        to   == Move(want, <<(IF want.height = 20 THEN 2 ELSE 4) * Axis(keys, "left", "right"), 0>>, Rocks)
    IN  man' = [to EXCEPT !.x = Clamp(@, 0, 616)]
Draw == <<Room, DrawSolids(Rocks), IF man.height = 20 THEN DrawThing("slime", man.x + 12, 288, 3) ELSE DrawMan(man, 1, 0), DrawRectangleLines(man.x, man.y, 24, man.height, GOLD), Say("hold down to crawl, and let go in the tunnel")>>
NeverInTheRock == ~Overlaps(man, Rocks)
```

## Swim
Water holds you up, and slows whatever you do.

In water, let every speed run out by itself, make gravity small, and let each stroke be a push. At the surface a jump is a real one again.

Also: water, buoyancy, dive.

```tla
Top == 150     \* where the water begins
VARIABLES x, y, dx, v      \* in tenths
Init == x = 3200 /\ y = 1200 /\ dx = 0 /\ v = 0
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"space"}) :
    LET wet == y > 10 * Top
        up  == IF wet THEN (IF "space" \in taps THEN (IF y < 10 * Top + 150 THEN -110 ELSE -45) ELSE Approach(v, 12, 2)) ELSE v + 6
    IN  /\ dx' = Approach(dx, (IF wet THEN 25 ELSE 40) * Axis(keys, "left", "right"), IF wet THEN 1 ELSE 5) /\ x' = Clamp(x + dx, 200, 6200)
        /\ v' = up /\ y' = Clamp(y + up, 300, 3400)
Draw == <<ClearBackground(SKYBLUE), DrawHero(x \div 10, y \div 10, IF dx < 0 THEN -1 ELSE 1, "jump"), DrawRectangle(0, Top, 640, 210, <<40, 110, 200, 130>>), {DrawThing("fish", 80 + 130 * i, 220 + 25 * (i % 3), 3) : i \in 1..4}, Say("space is a stroke, and at the top a leap")>>
```

## Trampoline
What you land on throws you higher than you came.

Turn the speed round, and hold the button for a bit more. A limit keeps you in the sky, and not above it.

Also: spring, bounce pad.

```tla
VARIABLES y, v, bent
Init == y = 100 /\ v = 0 /\ bent = 0
Next == \E keys \in KeysDown({"space"}) :
    LET up   == v - 1
        land == y + up <= 0
        off  == Min(20, 10 + (IF "space" \in keys THEN Abs(up) \div 2 + 3 ELSE 0))
    IN  y' = Max(0, y + up) /\ v' = (IF land THEN off ELSE up) /\ bent' = IF land THEN 10 ELSE Max(0, bent - 1)
Draw == <<Meadow, DrawRectangle(0, 330, 640, 30, <<96, 190, 110>>), DrawRectangle(262, 300 + bent, 116, 8, RED), DrawRectangle(262, 300, 6, 30, DARKGRAY), DrawRectangle(372, 300, 6, 30, DARKGRAY), DrawHero(320, 300 + bent - y, 1, IF v > 0 THEN "jump" ELSE "run2"), Say("hold space as you land")>>
Sound == IF bent' = 10 THEN PlayToneEx("sine", 200, 500, 150, 60) ELSE <<>>
```

## A floor that moves you
Belts carry you along, and running against one is running in place.

Add the speed of what is underfoot to your own. The hero does not know of it, and his legs go on as before.

Also: conveyor belt.

```tla
Belts == << [x |-> 0, v |-> 0], [x |-> 160, v |-> 3], [x |-> 320, v |-> -3], [x |-> 480, v |-> 0] >>
VARIABLES x, t
Init == x = 80 /\ t = 0
Next == \E keys \in KeysDown({"left", "right"}) : t' = (t + 1) % 960 /\ x' = Clamp(x + 4 * Axis(keys, "left", "right") + Belts[1 + (x \div 160)].v, 20, 620)
Draw == <<Room, DrawRectangle(0, 300, 640, 60, DARKGRAY),
          {LET b == Belts[k] IN ScissorMode(b.x, 300, 160, 12, {DrawRectangle(b.x + Wrap(20 * i + b.v * t, 0, 180) - 20, 300, 10, 12, IF b.v = 0 THEN GRAY ELSE GOLD) : i \in 0..8}) : k \in DOMAIN Belts},
          DrawHero(x, 300, 1, IF (t \div 8) % 2 = 0 THEN "run1" ELSE "run2"), Say("stand on a belt, and run against it")>>
```

## Wind
It pushes a jump, and hardly touches who stands.

A force that comes and goes, added to the speed, and stronger in the air. Show it before it blows: leaves, grass, a sound.

Also: updraft, fan, force.

```tla
VARIABLES x, y, v, dx, t
Init == x = 3200 /\ y = 0 /\ v = 0 /\ dx = 0 /\ t = 0
Blow == IF t < 60 THEN 0 ELSE IF t < 90 THEN 1 ELSE IF t < 240 THEN 3 ELSE 0
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"space"}) :
    LET up == IF y = 0 THEN (IF "space" \in taps THEN 14 ELSE 0) ELSE v - 1
    IN  /\ t' = (t + 1) % 300 /\ y' = Max(0, y + up) /\ v' = (IF y + up <= 0 THEN 0 ELSE up)
        /\ dx' = Approach(dx, 40 * Axis(keys, "left", "right") + Blow * (IF y > 0 THEN 18 ELSE 4), 4) /\ x' = Wrap(x + dx, 0, 6400)
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), IF Blow > 0 THEN {DrawRectangle((Scatter(i) * 7 + 9 * Blow * t) % 700, 60 + 23 * i, 10 * Blow, 2, WHITE) : i \in 1..9} ELSE <<>>,
          {DrawLineEx(<<30 * i, 300>>, <<30 * i + 4 * Blow, 286>>, 2, DARKGREEN) : i \in 1..20}, DrawHero(x \div 10, 300 - y, 1, IF y > 0 THEN "jump" ELSE "stand"), Say("jump with the wind, and against it")>>
```

## Jetpack
Push against your own fall, for as long as there is fuel.

The engine pushes a little more than gravity pulls. Fuel runs out in a second or two and comes back only on the ground, and that is what makes it a game.

Also: fuel, thrust.

```tla
Tank == 90
VARIABLES x, y, v, fuel
Init == x = 320 /\ y = 0 /\ v = 0 /\ fuel = Tank
Next == \E keys \in KeysDown({"left", "right", "space"}) :
    LET fire == "space" \in keys /\ fuel > 0
        up   == Clamp(v + (IF fire THEN 5 ELSE -5), -90, 60)
        to   == y + up
    IN  /\ y' = Clamp(to, 0, 2300) /\ v' = (IF to <= 0 \/ to >= 2300 THEN 0 ELSE up) /\ x' = Clamp(x + 4 * Axis(keys, "left", "right"), 20, 620)
        /\ fuel' = IF fire THEN fuel - 1 ELSE IF to <= 0 THEN Min(Tank, fuel + 3) ELSE fuel
Draw == <<Night, DrawSolids({Rectangle(0, 300, 640, 60)}), IF v > 0 THEN DrawTriangle(<<x - 8, 302 - y \div 10>>, <<x + 8, 302 - y \div 10>>, <<x, 316 - y \div 10 + (y % 7)>>, ORANGE) ELSE <<>>, DrawHero(x, 300 - y \div 10, 1, IF y > 0 THEN "jump" ELSE "stand"), DrawBar(12, 44, 160, 10, fuel, Tank, ORANGE), Say("hold space to fly")>>
```

## Turn the world over
Up becomes down, and the ceiling is a floor.

The sign of gravity is a part of the state. Allow the change only with the feet on something, or levels cannot be made at all.

Also: gravity flip.

```tla
Rocks == {Rectangle(0, 320, 640, 40), Rectangle(0, 32, 640, 28), Rectangle(200, 260, 60, 60), Rectangle(400, 60, 60, 70)}
VARIABLES man, v, down
Init == man = Man(60, 286) /\ v = 0 /\ down = 1
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"space"}) :
    LET stand == Overlaps([man EXCEPT !.y = @ + down], Rocks)
        way   == IF "space" \in taps /\ stand THEN -down ELSE down
        up    == Clamp(v + way, -12, 12)
        to    == Move(man, <<4 * Axis(keys, "left", "right"), up>>, Rocks)
    IN  man' = [to EXCEPT !.x = Clamp(@, 0, 616)] /\ down' = way /\ v' = IF to.y = man.y + up THEN up ELSE 0
Draw == <<Room, DrawSolids(Rocks), IF down = 1 THEN DrawMan(man, 1, v) ELSE <<DrawRectangleRounded(man, 60, 6, <<86, 197, 150>>), DrawRectangle(man.x + 3, man.y + 14, 18, 10, <<28, 30, 52>>), DrawRectangle(man.x + 12, man.y + 16, 3, 6, WHITE), DrawRectangle(man.x + 17, man.y + 16, 3, 6, WHITE)>>, Say("space, with the feet on something")>>
```

## Blink
Here, and then there, with nothing in between.

Look along the way for the furthest place that is free, and go there. If a wall is in it, go up to the wall. Leave a shadow where he was, or the eye loses him.

Also: teleport, warp.

```tla
Far == 120
Rocks == {Rectangle(0, 300, 640, 60), Rectangle(300, 200, 20, 100), Rectangle(480, 80, 24, 220)}
VARIABLES man, side, was, t
Init == man = Man(60, 266) /\ side = 1 /\ was = Man(60, 266) /\ t = 0
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"space"}) :
    LET go   == Axis(keys, "left", "right")
        free == {d \in 0..Far : ~Overlaps([man EXCEPT !.x = @ + side * d], Rocks)}
        best == CHOOSE d \in free : \A e \in free : e <= d
        jump == "space" \in taps /\ t = 0
        to   == IF jump THEN [man EXCEPT !.x = @ + side * best] ELSE MoveX(man, 3 * go, Rocks)
    IN  man' = [to EXCEPT !.x = Clamp(@, 0, 616)] /\ side' = (IF go = 0 THEN side ELSE go) /\ was' = (IF jump THEN man ELSE was) /\ t' = IF jump THEN 20 ELSE Max(0, t - 1)
Draw == <<Room, DrawSolids(Rocks), IF t > 0 THEN DrawHeroShape(was.x + 12, 300, side, "stand", <<190, 140, 255, 10 * t>>) ELSE <<>>, DrawMan(man, side, 0), Say("space goes right through a thin wall")>>
Effects == IF t' = 20 THEN Burst(<<man.x + 12, 280>>, 12, VIOLET, 200, 300) ELSE <<>>
```

## Wind up a jump
The longer you hold, the further it goes.

Fill a gauge while the button is down, and spend all of it when it comes up. Show it on the body as well, by a crouch, since the eyes are there.

Also: charge jump, power meter.

```tla
VARIABLES x, y, v, power
Init == x = 60 /\ y = 0 /\ v = 0 /\ power = 0
Next == \E keys \in KeysDown({"space"}) :
    LET holds == "space" \in keys /\ y = 0
        leap  == ~holds /\ power > 0 /\ y = 0
        up    == IF leap THEN 6 + power \div 5 ELSE IF y > 0 THEN v - 1 ELSE 0
    IN  /\ power' = (IF holds THEN Min(60, power + 1) ELSE IF leap THEN 0 ELSE power) /\ y' = Max(0, y + up) /\ v' = (IF y + up <= 0 THEN 0 ELSE up)
        /\ x' = IF y + up > 0 THEN Wrap(x + 5, 0, 640) ELSE x
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(x, 300 - y + power \div 8, 1, IF y > 0 THEN "jump" ELSE "stand"), DrawRectangle(0, 300, 640, 10, <<96, 190, 110>>), IF power > 0 THEN DrawBar(x - 25, 240, 50, 6, power, 60, IF power = 60 THEN RED ELSE GOLD) ELSE <<>>, Say("hold space, and let go")>>
```

## A car that drifts
The nose turns at once, and the car goes after it.

Keep where it points and where it goes apart. In each tick, let the second come a little nearer to the first: the smaller the share, the more it slides.

Also: drift, top-down car, handbrake.

```tla
Grip == 6      \* percent of the way in each tick
VARIABLES at, v, points      \* at and v in tenths
Init == at = <<3200, 1800>> /\ v = <<0, 0>> /\ points = 270
Next == \E keys \in KeysDown({"left", "right", "up"}) :
    LET way  == (points + 4 * Axis(keys, "left", "right")) % 360
        want == IF "up" \in keys THEN Polar(<<0, 0>>, way, 60) ELSE <<0, 0>>
        Slide(i) == v[i] + ((want[i] - v[i]) * Grip + 50 * Sign(want[i] - v[i])) \div 100
    IN  points' = way /\ v' = <<Slide(1), Slide(2)>> /\ at' = <<Wrap(at[1] + v[1], 0, 6400), Wrap(at[2] + v[2], 0, 3600)>>
Draw == LET p == <<at[1] \div 10, at[2] \div 10>> IN
    <<ClearBackground(<<70, 74, 90>>), {DrawRectangle(80 * i, 178, 40, 4, WHITE) : i \in 0..7}, DrawRectanglePro(Rectangle(p[1], p[2], 40, 22), <<20, 11>>, points, RED), DrawCircleV(Polar(p, points, 14), 6, SKYBLUE), Say("up drives, left and right steer")>>
```

## Tank
One key turns, and the other goes ahead.

It is slow to learn and good for being hunted in, since turning costs time. Let the gun turn by itself if you want the opposite.

Also: top-down vehicle, turret.

```tla
VARIABLES at, way
Init == at = <<320, 180>> /\ way = 0
Next == \E keys \in KeysDown({"left", "right", "up", "down"}) :
    LET to == Polar(at, way, -3 * Axis(keys, "up", "down"))
    IN  way' = (way + 3 * Axis(keys, "left", "right")) % 360 /\ at' = <<Clamp(to[1], 30, 610), Clamp(to[2], 60, 330)>>
Draw == <<Field, DrawRectanglePro(Rectangle(at[1], at[2], 44, 36), <<22, 18>>, way, DARKGREEN), DrawLineEx(at, Polar(at, way, 34), 8, BLACK), DrawCircleV(at, 11, LIME), Say("up and down drive, left and right turn")>>
```

## Two sticks
One hand walks, and the other aims.

Where you go and where you look are two things. On a computer, the mouse is the second stick.

Also: twin-stick, aim and move.

```tla
VARIABLES at, eye, shots, wait
Init == at = <<320, 200>> /\ eye = <<400, 200>> /\ shots = {} /\ wait = 0
Next == \E keys \in KeysDown({"w", "a", "s", "d", "mouse_left"}), m \in MousePosition(640, 360) :
    LET fire == "mouse_left" \in keys /\ wait = 0 /\ m # at
        far  == Max(1, Distance(at, m))
    IN  /\ at' = <<Clamp(at[1] + 3 * Axis(keys, "a", "d"), 20, 620), Clamp(at[2] + 3 * Axis(keys, "w", "s"), 60, 340)>> /\ eye' = m
        /\ wait' = (IF fire THEN 8 ELSE Max(0, wait - 1))
        /\ shots' = {[s EXCEPT !.x = @ + s.dx, !.y = @ + s.dy] : s \in {s \in shots : s.x \in 0..640 /\ s.y \in 0..360}}
                    \cup (IF fire THEN {[x |-> at[1], y |-> at[2], dx |-> ((m[1] - at[1]) * 9) \div far, dy |-> ((m[2] - at[2]) * 9) \div far]} ELSE {})
Draw == <<Field, {DrawCircle(s.x, s.y, 5, YELLOW) : s \in shots}, DrawLineEx(at, StepTo(at, eye, 30), 6, BLACK), DrawHero(at[1], at[2] + 18, IF eye[1] < at[1] THEN -1 ELSE 1, "stand"), DrawCircleLines(eye[1], eye[2], 8, WHITE), Say("w a s d to walk, the mouse to shoot")>>
```

## Go where I point
One click, and he finds his own way there.

Walk towards the point in steps, and stop when it is reached. A mark on the ground says that the order was heard.

Also: click to move, tap to move, pathing.

```tla
VARIABLES at, goal, t
Init == at = <<100, 200>> /\ goal = <<100, 200>> /\ t = 0
Next == \E taps \in KeysPressed({"mouse_left"}), m \in MousePosition(640, 360) :
    /\ goal' = (IF "mouse_left" \in taps THEN <<m[1], Max(60, m[2])>> ELSE goal) /\ t' = (IF "mouse_left" \in taps THEN 20 ELSE Max(0, t - 1))
    /\ at' = StepTo(at, goal, 4)
Draw == <<Field, IF at # goal THEN DrawEllipseLines(goal[1], goal[2], 10 + t, 5 + t \div 2, WHITE) ELSE <<>>, DrawHero(at[1], at[2], IF goal[1] < at[1] THEN -1 ELSE 1, IF at = goal THEN "stand" ELSE IF ((at[1] + at[2]) \div 14) % 2 = 0 THEN "run1" ELSE "run2"), Say("click on the grass")>>
```

## Flap
One button, and a world that will not wait.

Each press sets the speed upwards, and does not add to it. Then every press is the same, and hands can learn it.

Also: one-button flight, tap to fly.

```tla
VARIABLES y, v, t, best
Gap(n) == 70 + 2 * Scatter(n)
Pipe(n) == 700 + 220 * n - 3 * t
Hits(at) == at > 340 \/ \E n \in (t \div 74 - 3)..(t \div 74 + 2) : n >= 0 /\ Pipe(n) \in 90..190 /\ at \notin Gap(n)..(Gap(n) + 110)
Init == y = 180 /\ v = 0 /\ t = 0 /\ best = 0
Next == \E taps \in KeysPressed({"space"}) :
    LET up == IF "space" \in taps THEN -70 ELSE Min(v + 4, 90)
        to == Max(40, y + up \div 10)
    IN  IF Hits(to) THEN y' = 180 /\ v' = 0 /\ t' = 0 /\ best' = Max(best, t) ELSE y' = to /\ v' = up /\ t' = t + 1 /\ UNCHANGED best
Draw == <<Meadow, {LET n == t \div 74 + k IN IF n < 0 THEN <<>> ELSE <<DrawRectangle(Pipe(n) - 30, 0, 50, Gap(n) - 14, DARKGREEN), DrawRectangle(Pipe(n) - 30, Gap(n) + 124, 50, 300, DARKGREEN)>> : k \in -4..5}, DrawThing("bird", 140, y, 3), Say("space flaps. best: " \o ToString(best \div 10))>>
```

## Three lanes
Left, right, and the road does the rest.

The place is a lane and not a number of pixels, so there is nothing to aim. Glide between them for the eye.

Also: lane switching, endless runner.

```tla
Window == [title |-> "Three lanes", width |-> 640, height |-> 360, tps |-> 10]
VARIABLES lane, road, run
Init == lane = 2 /\ road = [i \in 1..10 |-> {}] /\ run = 0
Next == \E taps \in KeysPressed({"up", "down"}), new \in {{}, {1}, {2}, {3}, {1, 2}, {2, 3}, {1, 3}} :
    LET to == Clamp(lane + Axis(taps, "up", "down"), 1, 3)
    IN  /\ (new = {} \/ (road[10] = {} /\ road[9] = {})) /\ lane' = to
        /\ road' = (IF to \in road[2] THEN [i \in 1..10 |-> {}] ELSE Append(Tail(road), new)) /\ run' = IF to \in road[2] THEN 0 ELSE run + 1
Draw == <<ClearBackground(<<70, 74, 90>>), {DrawRectangle(((i * 80 - run * 64) % 720) - 40, 100 + 85 * l, 40, 4, WHITE) : i \in 0..8, l \in 1..2},
          [i \in DOMAIN road |-> {Smooth(<<"box", run + i, l>>, 100, DrawThing("crate", 64 * i - 32, 60 + 85 * l, 5)) : l \in road[i]}], Smooth("car", 100, DrawThing("car", 60, 60 + 85 * lane, 5)), Say(ToString(run) \o " along the road")>>
```

## Out of breath
Run as fast as you like, but not for as long.

Strength goes while you run, and comes back when you do not. If it is all gone, make the hero wait until some is back, or running on nothing becomes the best way to move.

Also: stamina bar, sprint.

```tla
VARIABLES x, breath, tired
Init == x = 100 /\ breath = 120 /\ tired = FALSE
Next == \E keys \in KeysDown({"left", "right", "x"}) :
    LET go   == Axis(keys, "left", "right")
        runs == "x" \in keys /\ go # 0 /\ ~tired
    IN  /\ x' = Wrap(x + go * (IF runs THEN 7 ELSE IF tired THEN 1 ELSE 3), 0, 640)
        /\ breath' = Clamp(breath + (IF runs THEN -2 ELSE 1), 0, 120) /\ tired' = IF breath' = 0 THEN TRUE ELSE IF breath' > 50 THEN FALSE ELSE tired
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(x, 300, 1, IF (x \div 14) % 2 = 0 THEN "run1" ELSE "run2"), DrawBar(x - 25, 246, 50, 6, breath, 120, IF tired THEN RED ELSE LIME), Say("hold x to run")>>
AlwaysTiredWhenEmpty == breath = 0 => tired
```

## Push a box
One can be pushed, and two cannot.

A step into a box moves it, if the cell behind it is free. That single rule has kept people busy since 1982.

Also: block pushing, crates, grid movement.

```tla
Window == [title |-> "Push a box", width |-> 640, height |-> 360, tps |-> 20]
Map == <<"################", "#......#.......#", "#..............#", "#......##......#", "#..............#", "#.......#......#", "#..............#", "################">>
Open == CellsWith(Map, {"."})
VARIABLES me, boxes
Init == me = <<4, 5>> /\ boxes = {<<6, 5>>, <<7, 5>>, <<10, 3>>, <<11, 6>>}
Next == \E taps \in KeysPressed(DOMAIN Toward) : \E k \in taps :
    LET Plus(c) == <<c[1] + Toward[k][1], c[2] + Toward[k][2]>>  to == Plus(me)
    IN  /\ to \in Open
        /\ \/ to \notin boxes /\ boxes' = boxes
           \/ to \in boxes /\ Plus(to) \in Open \ boxes /\ boxes' = (boxes \ {to}) \cup {Plus(to)}
        /\ me' = to
Draw == <<ClearBackground(<<28, 30, 52>>), {DrawRectangle(c[1] * 40 - 40, c[2] * 40 - 8, 39, 39, <<60, 64, 104>>) : c \in Open}, {DrawThing("crate", c[1] * 40 - 21, c[2] * 40 + 11, 3) : c \in boxes}, Smooth("me", 80, DrawHero(me[1] * 40 - 21, me[2] * 40 + 29, 1, "stand")), Say("arrows")>>
AlwaysFourBoxes == Cardinality(boxes) = 4 /\ boxes \subseteq Open /\ me \notin boxes
```
