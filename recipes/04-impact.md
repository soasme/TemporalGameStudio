# Impact

Every contact should say how hard it was.

## Hit stop
Everything stands still for a blink, and the blow feels solid.

At contact, let the two of them freeze: three ticks for a light blow, eight for a heavy one. The sparks and the shaking go on. It costs one number, and is the best bargain in this book.

Also: freeze frames, hit pause, hitlag.

```tla
With == 1
Stop == 7
VARIABLES t, stop, x
Init == t = 0 /\ stop = 0 /\ x = 400
Next == \E taps \in KeysPressed({"space"}) :
    LET hit == t = 10 /\ stop = 0
    IN  IF stop > 1 THEN stop' = stop - 1 /\ UNCHANGED <<t, x>>
        ELSE /\ stop' = (IF hit /\ stop = 0 THEN 1 + With * Stop ELSE 0) /\ t' = (IF t = 0 THEN One("space" \in taps) ELSE IF hit THEN 11 ELSE (t + 1) % 30)
             /\ x' = IF t \in 11..16 THEN x + 8 ELSE IF x > 400 THEN x - 1 ELSE x
Draw == <<Room, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(320, 300, 1, IF t > 0 THEN "run1" ELSE "stand"), IF t \in 6..18 THEN DrawThing("sword", 330 + 5 * Min(t, 11), 270, 5) ELSE <<>>,
          IF stop > 0 THEN DrawShape("slime", x, 280, -5, WHITE) ELSE DrawThing("slime", x, 280, -5), Say("space strikes")>>
Effects == IF stop' > stop THEN <<Burst(<<385, 270>>, 14, YELLOW, 350, 300), Shake(5, 150)>> ELSE <<>>
Sound == IF stop' > stop THEN PlayToneEx("noise", 700, 120, 140, 80) ELSE <<>>
```

## Shake that adds up
Small knocks tremble, great ones throw the picture about.

Keep a number for how shaken the world is. Each event adds to it, it runs out by itself, and the picture moves by its square: so ten small knocks are not one great one. Always offer a way to turn it off.

Also: screen shake, trauma, camera shake.

```tla
With == 1
VARIABLES shock, t      \* shock from 0 to 100
Init == shock = 0 /\ t = 0
Next == \E taps \in KeysPressed({"z", "x"}) :
    t' = (t + 1) % 3600 /\ shock' = Clamp(shock + 25 * One("z" \in taps) + 65 * One("x" \in taps) - 1, 0, 100)
Off(a) == With * ((shock * shock * (Sin(t * a) + Sin(t * (a + 24)))) \div 800000)
Draw == <<ClearBackground(BLACK), Mode2D(Camera2D(<<320 + Off(47), 180 + Off(61)>>, <<320, 180>>, Off(31) \div 8, 104), <<Room, DrawSolids({Rectangle(-40, 300, 720, 80)}), DrawHero(260, 300, 1, "stand"), DrawThing("bomb", 380, 276, 5)>>), DrawBar(12, 44, 100, 8, shock, 100, RED), Say("z is a knock, x a bang. add them up")>>
```

## A white flash
For a blink the thing that was hit is all white.

Three ticks are enough to say which it was. Colour the thing, and never the whole screen: that hurts, and for some it is dangerous.

Also: hit flash, damage blink.

```tla
With == 1
VARIABLES flash, who
Init == flash = 0 /\ who = 1
Next == \E taps \in KeysPressed({"space"}), i \in 1..5 :
    IF "space" \in taps THEN flash' = 5 /\ who' = i ELSE flash' = Max(0, flash - 1) /\ UNCHANGED who
Draw == <<Room, DrawSolids({Rectangle(0, 300, 640, 60)}), [i \in 1..5 |-> IF With = 1 /\ who = i /\ flash > 0 THEN DrawShape("brute", 110 * i - 10, 270, 5, WHITE) ELSE DrawThing("brute", 110 * i - 10, 270, 5)], Say("space hits one of them. which?")>>
Sound == IF flash' = 5 THEN PlayToneEx("noise", 700, 200, 90, 60) ELSE <<>>
```

## Thrown back
Force goes somewhere, and it goes both ways.

The one who is hit slides away, quickly at first, and stops soon. The one who shoots is pushed a little as well.

Also: knockback, recoil, pushback.

```tla
With == 1
VARIABLES foe, push, me, kick
Init == foe = 4000 /\ push = 0 /\ me = 2000 /\ kick = 0      \* tenths
Next == \E taps \in KeysPressed({"space"}) :
    LET hit == "space" \in taps
    IN  /\ push' = (IF hit THEN 120 * With ELSE (push * 82) \div 100) /\ foe' = Clamp((IF push < 5 THEN Approach(foe, 4000, 8) ELSE foe + push), 0, 6100)
        /\ kick' = (IF hit THEN 40 * With ELSE (kick * 75) \div 100) /\ me' = IF kick < 5 THEN Approach(me, 2000, 5) ELSE me - kick
Draw == <<Room, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(me \div 10, 300, 1, "stand"), DrawThing("turret", me \div 10 + 30, 276, 3), DrawThing("slime", foe \div 10, 280, IF push > 5 THEN 5 ELSE -5), IF kick > 25 THEN DrawLineEx(<<me \div 10 + 50, 272>>, <<foe \div 10 - 10, 278>>, 4, YELLOW) ELSE <<>>, Say("space shoots")>>
```

## Sparks that point
Dust and sparks fly the way that the blow went.

Let them start at the point of contact, fast, along the blow, and slow down hard. These are part of the state, and so they can bounce. Where that does not matter, `Burst` is one line.

Also: directional particles, impact.

```tla
VARIABLE bits
Init == bits = <<>>
Next == \E taps \in KeysPressed({"space"}) :
    LET old == [i \in DOMAIN bits |-> [bits[i] EXCEPT !.x = @ + bits[i].dx, !.y = IF @ + bits[i].dy > 2950 THEN 2950 ELSE @ + bits[i].dy, !.dx = (@ * 92) \div 100, !.dy = IF bits[i].y + @ > 2950 THEN -(@ \div 2) ELSE @ + 4, !.t = @ - 1]]
        new == [i \in 1..14 |-> [x |-> 2600, y |-> 2300, dx |-> 60 + 2 * Scatter(i * 3), dy |-> 60 - 2 * Scatter(i * 7), t |-> 30 + Scatter(i) \div 3]]
    IN  bits' = SelectSeq(old, LAMBDA b : b.t > 0) \o (IF "space" \in taps THEN new ELSE <<>>)
Draw == <<Room, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawThing("shield", 250, 240, 6), [i \in DOMAIN bits |-> DrawCircle(bits[i].x \div 10, bits[i].y \div 10, Max(1, bits[i].t \div 9), IF bits[i].t > 20 THEN YELLOW ELSE ORANGE)], Say("space strikes from the left")>>
```

## A shot is larger than a shot
A bright shape at the muzzle, a bullet that is too big, and a gun that jumps.

The first frame of a shot should be the largest thing on the screen. Two ticks of it are plenty.

Also: muzzle flash, big bullets, fat projectiles, recoil.

```tla
With == 1
VARIABLES shots, t
Init == shots = {} /\ t = 0
Next == \E taps \in KeysPressed({"space"}) :
    /\ t' = (IF "space" \in taps THEN 8 ELSE Max(0, t - 1)) /\ shots' = {s + 14 : s \in {s \in shots : s < 660}} \cup (IF "space" \in taps THEN {200} ELSE {})
Draw == <<Room, DrawThing("turret", 140 - With * 2 * t, 190, 8), IF t > 5 /\ With = 1 THEN <<DrawPoly(<<220, 174>>, 5, 44, 20 * t, YELLOW), DrawPoly(<<220, 174>>, 5, 24, 30 * t, WHITE)>> ELSE <<>>,
          {IF With = 1 THEN DrawRectangleRounded(Rectangle(s, 166, 30, 16), 100, 6, YELLOW) ELSE DrawRectangle(s, 173, 6, 2, GRAY) : s \in shots}, Say("space shoots")>>
Sound == IF t' = 8 THEN (IF With = 1 THEN PlayToneEx("noise", 1200, 80, 200, 80) ELSE PlayToneEx("square", 400, 400, 30, 20)) ELSE <<>>
```

## Time holds its breath
The last blow of all is seen slowly.

Let the world take a step only in every fourth tick, for half a second. Do it for what decides a fight, and for nothing else, for it wears out quickly.

Also: slow motion, bullet time, near miss.

```tla
With == 1
VARIABLES x, y, v, slow, wait
Init == x = 100 /\ y = 0 /\ v = 0 /\ slow = 0 /\ wait = 0
Next == \E taps \in KeysPressed({"space"}) :
    LET near == Abs(x - 380) < 40 /\ y > 20
        run  == slow = 0 \/ slow % 4 = 0
        up   == IF y = 0 THEN (IF "space" \in taps THEN 14 ELSE 0) ELSE v - 1
    IN  /\ slow' = (IF near /\ slow = 0 /\ wait = 0 THEN 48 * With ELSE Max(0, slow - 1)) /\ wait' = (IF near THEN 90 ELSE Max(0, wait - 1))
        /\ IF run THEN x' = Wrap(x + 5, 0, 660) /\ y' = Max(0, y + up) /\ v' = (IF y + up <= 0 THEN 0 ELSE up) ELSE UNCHANGED <<x, y, v>>
Draw == <<IF slow > 0 THEN Night ELSE Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawThing("bomb", 380, 282, 4), DrawHero(x, 300 - y, 1, IF y > 0 THEN "jump" ELSE IF (x \div 12) % 2 = 0 THEN "run1" ELSE "run2"), Say("jump over the bomb")>>
```

## The floor remembers
What happened here can still be seen.

Keep the last marks, and let the oldest go. Draw them under everything and paler than what matters. A room with marks has a story.

Also: decals, scorch marks, permanence, corpses.

```tla
Most == 40
VARIABLES marks, at
Init == marks = <<>> /\ at = <<320, 200>>
Next == \E taps \in KeysPressed({"mouse_left"}), m \in MousePosition(640, 360) :
    at' = m /\ marks' = IF "mouse_left" \in taps THEN (IF Len(marks) = Most THEN Tail(marks) ELSE marks) \o <<[x |-> m[1], y |-> m[2], r |-> 12 + ((m[1] * 7 + m[2]) % 14)]>> ELSE marks
Draw == <<Field, [i \in DOMAIN marks |-> <<DrawCircle(marks[i].x, marks[i].y, marks[i].r + 6, <<60, 80, 60, 90>>), DrawCircle(marks[i].x, marks[i].y, marks[i].r, <<40, 50, 44, 160>>)>>], DrawCircleLines(at[1], at[2], 14, RED), DrawLine(at[1] - 20, at[2], at[1] + 20, at[2], RED), DrawLine(at[1], at[2] - 20, at[1], at[2] + 20, RED), Say("click, and see what you have done")>>
Effects == IF Len(marks') > Len(marks) THEN <<Burst(at, 20, ORANGE, 250, 350), Shake(4, 120)>> ELSE <<>>
Sound == IF Len(marks') > Len(marks) THEN PlayToneEx("noise", 400, 60, 260, 70) ELSE <<>>
```

## The last blow is the greatest
You always know which hit was the one that did it.

Twice the freeze, twice the sparks, a deeper sound, and something that flies. Give all of these to the last hit only.

Also: finisher, kill emphasis, last hit.

```tla
VARIABLES hp, stop, dead
Init == hp = 4 /\ stop = 0 /\ dead = 0
Next == \E taps \in KeysPressed({"space"}) :
    IF stop > 0 THEN stop' = stop - 1 /\ UNCHANGED <<hp, dead>>
    ELSE IF dead > 0 THEN dead' = (dead + 1) % 60 /\ hp' = (IF dead = 59 THEN 4 ELSE 0) /\ UNCHANGED stop
    ELSE IF "space" \in taps THEN hp' = hp - 1 /\ stop' = (IF hp = 1 THEN 16 ELSE 4) /\ dead' = One(hp = 1) ELSE UNCHANGED <<hp, stop, dead>>
Draw == <<Room, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(260, 300, 1, IF stop > 0 THEN "run1" ELSE "stand"),
          IF dead > 0 /\ stop = 0 THEN DrawThing("slime", 360 + 5 * dead, 280 - dead * 8 + (dead * dead) \div 5, 5) ELSE IF stop > 0 THEN DrawShape("slime", 360, 280, 5, WHITE) ELSE DrawThing("slime", 360, 280, 5), DrawBar(330, 230, 60, 6, hp, 4, RED), Say("space, four times")>>
Effects == IF hp' < hp THEN (IF hp' = 0 THEN <<Burst(<<360, 270>>, 60, LIME, 500, 700), Shake(14, 350)>> ELSE <<Burst(<<345, 270>>, 10, LIME, 250, 300), Shake(3, 100)>>) ELSE <<>>
Sound == IF hp' < hp THEN (IF hp' = 0 THEN PlayToneEx("noise", 900, 40, 600, 95) ELSE PlayToneEx("noise", 900, 300, 90, 60)) ELSE <<>>
```

## All of it at once
One event, and the eye, the ear and the hand all hear of it.

Write down for each thing that matters what moves, what lights up, what sounds, and what the camera does, and start them in the same tick. Turn them off one by one here, to hear which you miss.

Also: juice, layering, game feel, polish.

```tla
Leap  == 1     \* it jumps
Spark == 1
Tone  == 1
Quake == 1
VARIABLES t, n
Init == t = 0 /\ n = 0
Next == \E taps \in KeysPressed({"space"}) : IF "space" \in taps THEN t' = 14 /\ n' = n + 1 ELSE t' = Max(0, t - 1) /\ UNCHANGED n
Draw == <<Room, DrawThing("chest", 320, 220 - (Leap * t * (14 - t)) \div 2, 8 + Leap * One(t > 8)), DrawTextCentered(n, 320, 80, 40, GOLD), Say("space. then set some of the numbers to 0")>>
Effects == IF t' = 14 THEN <<IF Spark = 1 THEN Burst(<<320, 200>>, 24, GOLD, 350, 500) ELSE <<>>, IF Quake = 1 THEN Shake(6, 150) ELSE <<>>>> ELSE <<>>
Sound == IF t' = 14 /\ Tone = 1 THEN <<PlayToneEx("noise", 500, 100, 120, 60), PlayToneEx("sine", 500, 900, 160, 50)>> ELSE <<>>
```

## Numbers that fly up
How much it was, where it was.

Give each number a place, a value and an age. Let it rise fast and then slowly, and be larger the more it says.

Also: damage numbers, critical hit, floating text.

```tla
VARIABLES notes, n
Init == notes = <<>> /\ n = 0
Next == \E taps \in KeysPressed({"space"}), d \in {3, 5, 7, 24} :
    LET old == SelectSeq([i \in DOMAIN notes |-> [notes[i] EXCEPT !.t = @ + 1]], LAMBDA a : a.t < 45)
    IN  IF "space" \in taps THEN notes' = Append(old, [x |-> 300 + Scatter(n) \div 2, d |-> d, t |-> 0]) /\ n' = (n + 1) % 100 ELSE notes' = old /\ UNCHANGED n
Draw == <<Room, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawThing("brute", 320, 262, 6), [i \in DOMAIN notes |-> DrawTextCentered(notes[i].d, notes[i].x, EaseOut(210, 120, notes[i].t, 45), IF notes[i].d > 10 THEN 50 ELSE 20, IF notes[i].d > 10 THEN GOLD ELSE WHITE)], Say("space. one in four is a lucky one")>>
```

## Red at the edges
When it hurts, the edge of the picture says so.

Put it at the rim, where it cannot hide the next danger. When little life is left, let it beat like a heart.

Also: damage vignette, low health.

```tla
VARIABLES hearts, hurt, t
Init == hearts = 4 /\ hurt = 0 /\ t = 0
Next == \E taps \in KeysPressed({"space"}) :
    t' = (t + 1) % 60 /\ IF "space" \in taps THEN hearts' = (IF hearts = 1 THEN 4 ELSE hearts - 1) /\ hurt' = 30 ELSE hurt' = Max(0, hurt - 1) /\ UNCHANGED hearts
Draw == LET a == Clamp(6 * hurt + (IF hearts = 1 THEN 60 + (Sin(12 * t) * 50) \div 1000 ELSE 0), 0, 255)  c == <<220, 30, 40, a>>  o == <<220, 30, 40, 0>> IN
    <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(320, 300, 1, IF hurt > 15 THEN "hurt" ELSE "stand"), DrawRectangleGradientH(0, 0, 90, 360, c, o), DrawRectangleGradientH(550, 0, 90, 360, o, c), DrawRectangleGradientV(0, 0, 640, 60, c, o), DrawRectangleGradientV(0, 300, 640, 60, o, c), DrawHearts(12, 44, hearts, 4), Say("space hurts")>>
```

## It breaks into pieces
Things that are gone leave something behind.

When a thing breaks, put pieces in its place that keep its colour, and throw them apart. They fall, and fade when nobody looks any more.

Also: shatter, debris, destructible.

```tla
VARIABLES whole, t
Init == whole = TRUE /\ t = 0
Next == \E taps \in KeysPressed({"space"}) : IF whole THEN whole' = ("space" \notin taps) /\ t' = 0 ELSE t' = (t + 1) % 90 /\ whole' = (t = 89)
Piece(i, j) == LET dx == (i - 2) * 2 + (Scatter(i + 4 * j) - 50) \div 25  dy == -9 + j - Scatter(i * 5 + j) \div 25  y == 210 + 30 * j + dy * t + (t * t) \div 3 IN
    DrawRectanglePro(Rectangle(265 + 30 * i + dx * t, Min(290, y), 28, 28), <<14, 14>>, IF y > 290 THEN 0 ELSE t * dx * 4, <<140, 92, 60, Max(0, 255 - 3 * t)>>)
Draw == <<Room, DrawSolids({Rectangle(0, 300, 640, 60)}), IF whole THEN DrawThing("crate", 325, 240, 12) ELSE {Piece(i, j) : i \in 0..3, j \in 0..3}, Say("space")>>
Sound == IF whole /\ ~whole' THEN PlayToneEx("noise", 1500, 150, 300, 70) ELSE <<>>
```

## Off the wall
What strikes at an angle leaves at the same one.

Turn round the part of the speed that goes into the wall, and leave the other. Three bounces are a trick shot, and more are confetti.

Also: bounce, ball, reflection.

```tla
VARIABLE balls
Init == balls = {[id |-> 1, x |-> 100, y |-> 200, dx |-> 5, dy |-> 3]}
Next == \E taps \in KeysPressed({"space"}) :
    balls' = {LET x == b.x + b.dx  y == b.y + b.dy IN [b EXCEPT !.x = Clamp(x, 14, 626), !.y = Clamp(y, 46, 346), !.dx = IF x \in 14..626 THEN @ ELSE -@, !.dy = IF y \in 46..346 THEN @ ELSE -@] : b \in balls}
             \cup (IF "space" \in taps /\ Cardinality(balls) < 12 THEN {[id |-> Cardinality(balls) + 1, x |-> 320, y |-> 180, dx |-> (Cardinality(balls) % 5) + 2, dy |-> -4]} ELSE {})
Draw == <<Room, {DrawCircle(b.x, b.y, 14, <<GOLD, RED, LIME, SKYBLUE>>[1 + (b.id % 4)]) : b \in balls}, Say("space for one more")>>
AlwaysInside == \A b \in balls : b.x \in 14..626 /\ b.y \in 46..346
```

## Shadows of a moment ago
Speed can be seen by what it leaves behind.

Keep the last few places, and draw the hero there again, paler and paler. Only when he is fast: it is a word for speed.

Also: afterimage, motion trail.

```tla
VARIABLES x, past
Init == x = 100 /\ past = <<>>
Next == \E keys \in KeysDown({"left", "right", "x"}) :
    LET to == Wrap(x + Axis(keys, "left", "right") * (IF "x" \in keys THEN 11 ELSE 4), 0, 640)
    IN  x' = to /\ past' = IF Len(past) > 12 THEN Append(Tail(past), <<x, Abs(to - x) > 8>>) ELSE Append(past, <<x, Abs(to - x) > 8>>)
Draw == <<Night, DrawSolids({Rectangle(0, 300, 640, 60)}), [i \in DOMAIN past |-> IF i % 3 = 0 /\ past[i][2] THEN DrawHeroShape(past[i][1], 300, 1, "run1", <<120, 220, 255, 12 * i>>) ELSE <<>>], DrawHero(x, 300, 1, IF (x \div 16) % 2 = 0 THEN "run1" ELSE "run2"), Say("run, and hold x to run fast")>>
```

## A ring goes out
A circle that grows and thins says: from here, and this far.

It is a wave without water. Use it for a landing, a blast, a spell, and let it reach just as far as the effect does. Then it is information as well.

Also: shockwave, explosion ring.

```tla
Reach == 150
VARIABLES at, t
Init == at = <<320, 200>> /\ t = 99
Next == \E taps \in KeysPressed({"mouse_left"}), m \in MousePosition(640, 360) :
    IF "mouse_left" \in taps THEN at' = m /\ t' = 0 ELSE t' = Min(99, t + 1) /\ UNCHANGED at
Far == EaseOut(10, Reach, t, 24)
Draw == <<Field, {LET p == <<80 * i, 60 * j + 40>> IN DrawThing("slime", p[1], p[2] - (IF t < 40 /\ Abs(Distance(p, at) - Far) < 20 THEN 10 ELSE 0), 3) : i \in 1..7, j \in 1..4},
          IF t < 24 THEN DrawRing(at, Max(0, Far - 20 + t \div 2), Far, 0, 360, 40, <<255, 255, 255, 220 - 9 * t>>) ELSE <<>>, Say("click among them")>>
Effects == IF t' = 0 THEN Shake(6, 200) ELSE <<>>
Sound == IF t' = 0 THEN PlayToneEx("sine", 160, 40, 400, 90) ELSE <<>>
```

## The camera is hit as well
For a moment the picture comes nearer.

Let the zoom jump by a few percent, and come back quickly. It is quieter than shaking, and does not make anybody ill.

Also: camera kick, punch zoom.

```tla
With == 1
VARIABLE t
Init == t = 0
Next == \E taps \in KeysPressed({"space"}) : t' = IF "space" \in taps THEN 12 ELSE Max(0, t - 1)
Draw == <<Mode2D(Camera2D(<<320, 220>>, <<320, 220>>, 0, 100 + (With * t * t) \div 12), <<Room, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(270, 300, 1, IF t > 0 THEN "run1" ELSE "stand"), IF t > 8 THEN DrawShape("brute", 380, 264, -6, WHITE) ELSE DrawThing("brute", 380 + t, 264, -6)>>), Say("space")>>
Sound == IF t' = 12 THEN PlayToneEx("noise", 600, 80, 150, 80) ELSE <<>>
```

## One thing after another
A blast sets off its neighbours, a moment later each.

Give every bomb a fuse. When one goes off, it lights those that are near, and does not blow them up in the same tick. The little wait is where all the joy is.

Also: chain reaction, domino, explosion.

```tla
With == 1
VARIABLES fuse, out
Place(i) == <<50 + ((i * 407) % 540), 70 + ((i * 137) % 240)>>
Init == fuse = [i \in 1..24 |-> 0] /\ out = {}
Next == \E taps \in KeysPressed({"mouse_left"}), m \in MousePosition(640, 360) :
    LET bang == {i \in DOMAIN fuse : fuse[i] = 1}
        near(i) == (\E b \in bang : Distance(Place(i), Place(b)) < 130) \/ ("mouse_left" \in taps /\ Distance(Place(i), m) < 40)
    IN  IF Cardinality(out) = 24 THEN out' = {} /\ fuse' = [i \in 1..24 |-> 0]
        ELSE out' = out \cup bang /\ fuse' = [i \in DOMAIN fuse |-> IF i \in out \cup bang THEN 0 ELSE IF fuse[i] > 0 THEN fuse[i] - 1 ELSE IF near(i) THEN (IF With = 1 THEN 8 + (i % 5) ELSE 1) ELSE 0]
Draw == <<Field, {IF i \in out THEN DrawCircle(Place(i)[1], Place(i)[2], 14, <<60, 90, 66>>) ELSE IF fuse[i] % 4 > 1 THEN DrawShape("bomb", Place(i)[1], Place(i)[2], 4, RED) ELSE DrawThing("bomb", Place(i)[1], Place(i)[2], 3) : i \in 1..24}, Say("click on a bomb")>>
Effects == LET new == out' \ out IN IF new = {} \/ out' = {} THEN <<>> ELSE <<Shake(3 + Cardinality(new), 150), {Burst(Place(i), 14, ORANGE, 300, 400) : i \in new}>>
Sound == IF out' \ out # {} THEN PlayToneEx("noise", 300 + 40 * Cardinality(out), 50, 300, 70) ELSE <<>>
```

## So many in a row
Hits that follow one another are counted, and the count wants to go on.

A counter with a clock. Each hit adds one and fills the clock, and when it runs out the count is gone. Let it grow on the screen as it grows.

Also: combo meter, combo counter, streak, hit counter.

```tla
Time == 60
VARIABLES n, left, best
Init == n = 0 /\ left = 0 /\ best = 0
Next == \E taps \in KeysPressed({"space"}) :
    LET hit == "space" \in taps
    IN  /\ left' = (IF hit THEN Max(20, Time - n) ELSE Max(0, left - 1)) /\ n' = (IF hit THEN n + 1 ELSE IF left <= 1 THEN 0 ELSE n) /\ best' = Max(best, n')
Draw == <<Room, IF n > 0 THEN <<DrawTextCentered(n, 320, 130 - Min(n, 30), 40 + Min(80, 4 * n), IF n > 9 THEN GOLD ELSE WHITE), DrawBar(220, 270, 200, 10, left, Time, IF n > 9 THEN GOLD ELSE SKYBLUE)>> ELSE <<>>, Say("keep on pressing space. best: " \o ToString(best))>>
Sound == IF n' > n THEN PlayTone(MidiNote(55 + Min(n, 24)), 60) ELSE <<>>
```
