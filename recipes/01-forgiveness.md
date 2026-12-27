# Forgiveness

Judge what the player meant, and not the tick in which they said it.

## Coyote time
You can still jump for a moment after you ran off the edge.

Count the ticks since the feet last stood on something, and let a jump go ahead while the count is small. A jump uses the count up, or it would be a free double jump. Five to seven ticks at 60 a second is enough: players do not see it, they only stop complaining.

Also: late jump, grace time, ledge forgiveness.

```tla
With == 1
Late == 6      \* ticks after the edge in which a jump still counts
Rocks == {Rectangle(0, 240, 280, 120), Rectangle(400, 240, 240, 120)}
VARIABLES man, v, air
Init == man = Man(60, 206) /\ v = 0 /\ air = 0
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"space"}) :
    LET jump == "space" \in taps /\ air <= With * Late
        up   == IF jump THEN -13 ELSE Min(v + 1, 12)
        to   == Move(man, <<4 * Axis(keys, "left", "right"), up>>, Rocks)
    IN  /\ man' = IF to.y > 400 THEN Man(60, 100) ELSE to
        /\ v' = IF to.y = man.y + up THEN up ELSE 0
        /\ air' = IF OnFloor(to, Rocks) THEN 0 ELSE IF jump THEN 99 ELSE Min(99, air + 1)
Draw == <<Meadow, DrawSolids(Rocks), DrawMan(man, 1, v), Say("run to the edge, and jump late")>>
```

## Jump buffering
Press jump just before you land, and you jump the moment you do.

Remember the press for a few ticks, and look at the memory when the feet touch. Clear it once it is used, and when the hero dies, or he will jump by himself afterwards.

Also: input buffer, early jump.

```tla
With == 1
Early == 8     \* ticks for which a press is remembered
VARIABLES y, v, press
Init == y = 0 /\ v = 0 /\ press = 0
Next == \E taps \in KeysPressed({"space"}) :
    LET asked == IF "space" \in taps THEN 1 + With * Early ELSE Max(0, press - 1)
        jump  == asked > 0 /\ y = 0
        up    == IF jump THEN 14 ELSE v - 1
    IN  /\ y' = Max(0, y + up) /\ v' = IF y' = 0 THEN 0 ELSE up
        /\ press' = IF jump THEN 0 ELSE asked
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(320, 300 - y, 1, IF y > 0 THEN "jump" ELSE "stand"),
          IF press > 0 /\ y > 0 THEN DrawCircle(320, 240 - y, 6, GOLD) ELSE <<>>, Say("press space again just before the ground")>>
```

## One order kept in mind
Press attack while a move is still going on, and it comes out as soon as it may.

Keep one order, not a queue: the newest press takes the place of the older one, and an old order runs out. Without this, quick players feel ignored; with too long a memory, the hero does what they wanted a while ago.

Also: input queue, combat buffer.

```tla
With == 1
Moves == [z |-> 24, x |-> 40]      \* a stab and a swing, in ticks
VARIABLES move, left, next, wait
Init == move = "none" /\ left = 0 /\ next = "none" /\ wait = 0
Next == \E taps \in KeysPressed({"z", "x"}) :
    LET asked == IF "x" \in taps THEN "x" ELSE IF "z" \in taps THEN "z" ELSE IF wait > 0 THEN next ELSE "none"
        free  == left <= 1
    IN  /\ move' = IF free THEN asked ELSE move
        /\ left' = IF free THEN (IF asked = "none" THEN 0 ELSE Moves[asked]) ELSE left - 1
        /\ next' = IF free \/ With = 0 THEN "none" ELSE asked
        /\ wait' = IF taps # {} THEN 15 ELSE Max(0, wait - 1)
Draw == <<Room, DrawHero(300, 260, 1, IF left > 0 THEN "run1" ELSE "stand"),
          IF left > 0 THEN DrawThing("sword", 350 + (IF move = "x" THEN left ELSE left \div 3), 240, IF move = "x" THEN 7 ELSE 4) ELSE <<>>,
          DrawBar(260, 290, 80, 8, left, 40, GOLD), DrawText(IF next = "none" THEN "" ELSE "next: " \o next, 270, 306, 20, WHITE), Say("z stabs, x swings: press the next one early")>>
```

## Round the corner of a ceiling
Bump the edge of a block with your head, and you slip past it instead of falling.

When a rise is stopped, try the same place a few pixels to each side. If one is free, go there and keep the speed. Only while rising, and only by a quarter of a body.

Also: corner correction, head bump.

```tla
With == 1
Slip == 9      \* pixels to either side
Rocks == {Rectangle(0, 300, 640, 60), Rectangle(260, 190, 120, 24)}
VARIABLES man, v
Init == man = Man(232, 266) /\ v = 0
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"space"}) :
    LET up   == IF "space" \in taps /\ OnFloor(man, Rocks) THEN -15 ELSE v + 1
        side == Move(man, <<3 * Axis(keys, "left", "right"), 0>>, Rocks)
        Try(d) == [side EXCEPT !.x = @ + d]
        free == {d \in -Slip..Slip : ~Overlaps([Try(d) EXCEPT !.y = @ + up], Rocks)}
        from == IF With = 1 /\ up < 0 /\ free # {} THEN Try(CHOOSE d \in free : \A e \in free : Abs(d) <= Abs(e)) ELSE side
        to   == Move(from, <<0, up>>, Rocks)
    IN  man' = to /\ v' = IF to.y = man.y + up THEN up ELSE 0
Draw == <<Meadow, DrawSolids(Rocks), DrawMan(man, 1, v), Say("jump up at the edge of the block")>>
```

## Over the lip
A dash that meets the edge of a step a little too low takes the step.

When a sideways move is stopped, try it a few pixels higher. If there is room, lift the hero and go on.

Also: step up, ledge snap, dash correction.

```tla
With == 1
Lift == 10     \* pixels
Rocks == {Rectangle(0, 300, 640, 60), Rectangle(330, 292, 90, 8), Rectangle(420, 262, 220, 38)}
VARIABLES man, dash
Init == man = Man(40, 266) /\ dash = 0
Next == \E taps \in KeysPressed({"space"}) :
    LET go   == IF "space" \in taps THEN 30 ELSE Max(0, dash - 1)
        step == [man EXCEPT !.x = @ + 9, !.y = @ - Lift]
        way  == Move(man, <<IF go > 0 THEN 9 ELSE 0, 0>>, Rocks)
        over == With = 1 /\ go > 0 /\ way.x < man.x + 9 /\ ~Overlaps(step, Rocks)
        to   == Move(IF over THEN step ELSE way, <<0, 12>>, Rocks)
    IN  man' = (IF "space" \in taps /\ man.x > 300 THEN Man(40, 266) ELSE to) /\ dash' = go
Draw == <<Meadow, DrawSolids(Rocks), DrawMan(man, 1, 0), IF dash > 0 THEN DrawRectangleGradientH(man.x - 60, man.y + 8, 60, 18, <<255, 255, 255, 0>>, WHITE) ELSE <<>>, Say("space dashes to the right")>>
```

## A wall need not be touched
You can kick off a wall that you are only near, or have just left.

Look for a wall some pixels to each side when jump is pressed. If both sides have one, take the one behind the hero.

Also: wall jump leniency, wall coyote.

```tla
With == 1
Reach == 8     \* pixels
Rocks == {Rectangle(0, 340, 640, 20), Rectangle(200, 0, 30, 300), Rectangle(330, 60, 30, 300)}
VARIABLES man, v, dx
Init == man = Man(260, 306) /\ v = 0 /\ dx = 0
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"space"}) :
    LET near == 1 + With * Reach
        Wall(d) == Overlaps([man EXCEPT !.x = @ + d], Rocks)
        kick == IF "space" \notin taps \/ OnFloor(man, Rocks) THEN 0 ELSE IF Wall(-near) THEN 5 ELSE IF Wall(near) THEN -5 ELSE 0
        up   == IF kick # 0 \/ ("space" \in taps /\ OnFloor(man, Rocks)) THEN -12 ELSE Min(8, v + 1)
        go   == IF kick # 0 THEN kick ELSE Approach(dx, 4 * Axis(keys, "left", "right"), 1)
        to   == Move(man, <<go, up>>, Rocks)
    IN  /\ man' = [to EXCEPT !.x = Clamp(@, 0, 616), !.y = Max(-60, @)] /\ v' = (IF to.y = man.y + up THEN up ELSE 0) /\ dx' = go
Draw == <<Room, DrawSolids(Rocks), DrawMan(man, IF dx < 0 THEN -1 ELSE 1, v), Say("climb the shaft: jump from wall to wall")>>
```

## The lift gives you its speed
Jump off something that moves, and you go as fast as it did, even if it stopped just now.

Keep the best speed of the lift for a few ticks after it has gone, and add it to the jump. Put a limit on the sum.

Also: lift momentum, moving platform, velocity storage.

```tla
With == 1
Keep == 8      \* ticks
VARIABLES lift, up, best, age, y, v
Init == lift = 0 /\ up = 4 /\ best = 0 /\ age = 0 /\ y = 0 /\ v = 0
Next == \E taps \in KeysPressed({"space"}) :
    LET rides == y = lift
        speed == IF lift + up > 120 THEN 0 ELSE up
        kept  == IF speed > 0 THEN speed ELSE IF age < Keep THEN best ELSE 0
        jump  == rides /\ "space" \in taps
        rise  == IF jump THEN 9 + 2 * With * kept ELSE v - 1
        next  == IF lift + up \in 0..120 THEN lift + up ELSE lift
    IN  /\ lift' = next /\ up' = IF lift + up > 120 THEN -1 ELSE IF lift + up < 0 THEN 4 ELSE up
        /\ best' = kept /\ age' = IF speed > 0 THEN 0 ELSE Min(age + 1, 99)
        /\ y' = (IF rides /\ ~jump THEN next ELSE Max(next, y + rise)) /\ v' = IF y' = next THEN 0 ELSE rise
Draw == <<Room, DrawRectangle(0, 40, 640, 2, <<90, 94, 130>>), DrawRectangle(270, 320 - lift, 100, 14, GOLD), DrawHero(320, 320 - y, 1, IF y > lift THEN "jump" ELSE "stand"),
          Say("jump when the lift is quickest: can you touch the line?")>>
```

## Near misses miss
What hurts you is smaller than it looks, and what helps you is larger.

Give the hero a body for danger that is well inside the picture, and one for coins that is well outside it. Two thirds, and one and a half times, are good to begin with. Show both while you tune.

Also: hitbox, hurtbox, grazing, smaller hitbox.

```tla
With == 1
VARIABLES at, t, coins, hurt
Hit   == IF With = 1 THEN 9 ELSE 18       \* half the size of what can be hurt
Catch == IF With = 1 THEN 36 ELSE 18      \* and of what picks up
Rock(i) == <<(i * 97 + t * (2 + (i % 3))) % 700, 60 + 50 * i>>
Coin(i) == <<100 * i, 330 - ((i * 83) % 260)>>
Init == at = <<320, 180>> /\ t = 0 /\ coins = 1..6 /\ hurt = 0
Next == \E keys \in KeysDown({"left", "right", "up", "down"}) :
    /\ at' = <<Clamp(at[1] + 4 * Axis(keys, "left", "right"), 18, 622), Clamp(at[2] + 4 * Axis(keys, "up", "down"), 50, 342)>>
    /\ t' = (t + 1) % 4200 /\ coins' = IF t % 600 = 0 THEN 1..6 ELSE {i \in coins : Distance(at, Coin(i)) > Catch + 12}
    /\ hurt' = IF hurt = 0 /\ \E i \in 1..5 : Distance(at, Rock(i)) < Hit + 12 THEN 40 ELSE Max(0, hurt - 1)
Draw == <<Field, {DrawThing("coin", Coin(i)[1], Coin(i)[2], 3) : i \in coins}, [i \in 1..5 |-> DrawThing("bomb", Rock(i)[1], Rock(i)[2], 3)],
          IF hurt > 0 THEN DrawHeroShape(at[1], at[2] + 18, 1, "hurt", RED) ELSE DrawHero(at[1], at[2] + 18, 1, "stand"),
          DrawCircleLines(at[1], at[2], Hit, RED), DrawCircleLines(at[1], at[2], Catch, GOLD), Say("gather coins between the bombs")>>
```

## A moment of mercy
After a hit nothing can hurt you for a second.

Count down from the hit, blink while it lasts, and let the hero move. The checker says what it is for: without it, one touch can cost two hearts.

Also: invincibility frames, i-frames, damage grace.

```tla
With == 1
Mercy == 60    \* ticks
VARIABLES x, hearts, safe, last, twice      \* last: since the last hit
Spikes == 260..380
Init == x = 100 /\ hearts = 5 /\ safe = 0 /\ last = 99 /\ twice = FALSE
Next == \E keys \in KeysDown({"left", "right"}) :
    LET ouch == x \in Spikes /\ safe = 0 /\ hearts > 0
    IN  /\ x' = Clamp(x + 4 * Axis(keys, "left", "right"), 20, 620)
        /\ hearts' = IF hearts = 0 THEN 5 ELSE hearts - One(ouch)
        /\ safe' = IF ouch THEN With * Mercy ELSE Max(0, safe - 1)
        /\ last' = (IF ouch THEN 0 ELSE Min(99, last + 1)) /\ twice' = (ouch /\ last < 30)
Draw == <<Room, DrawSolids({Rectangle(0, 300, 640, 60)}), {DrawTriangle(<<270 + 20 * i, 300>>, <<290 + 20 * i, 300>>, <<280 + 20 * i, 276>>, LIGHTGRAY) : i \in 0..5},
          IF (safe \div 5) % 2 = 0 THEN DrawHero(x, 300, 1, "stand") ELSE <<>>, DrawHearts(12, 44, hearts, 5), Say("cross the spikes")>>
NeverTwoAtOnce == ~twice
```

## The right motion, roughly
Down, forward and strike is a fireball, even if there was something in between.

Keep the last presses with their times. A move comes out if its keys are in there in their order, however many others are between them, and none too long ago.

Also: fighting game motion, quarter circle, special move.

```tla
With == 1
Window == [title |-> "The right motion, roughly", width |-> 640, height |-> 360, tps |-> 60]
VARIABLES past, ball
Init == past = <<>> /\ ball = -1
Fresh == SelectSeq(past, LAMBDA p : p[2] < 30)
Keys == [i \in DOMAIN Fresh |-> Fresh[i][1]]
Loose == \E i, j \in DOMAIN Keys : i < j /\ Keys[i] = "down" /\ Keys[j] = "right"
Strict == Len(Keys) >= 2 /\ Keys[Len(Keys) - 1] = "down" /\ Keys[Len(Keys)] = "right" /\ Fresh[Len(Keys) - 1][2] < 10
Next == \E taps \in KeysPressed({"left", "right", "up", "down", "space"}) :
    LET older == [i \in DOMAIN Fresh |-> <<Fresh[i][1], Fresh[i][2] + 1>>]
        dirs  == taps \ {"space"}
    IN  /\ past' = IF dirs = {} THEN older ELSE Append(older, <<CHOOSE k \in dirs : TRUE, 0>>)
        /\ ball' = IF "space" \in taps /\ (IF With = 1 THEN Loose ELSE Strict) THEN 0 ELSE IF ball < 0 \/ ball > 480 THEN -1 ELSE ball + 8
Way == [left |-> -1, right |-> 1, up |-> 0, down |-> 0]
Draw == <<Room, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(120, 300, 1, IF ball \in 0..120 THEN "run1" ELSE "stand"),
          IF ball >= 0 THEN DrawCircleGradient(150 + ball, 276, 22, YELLOW, RED) ELSE <<>>,
          [i \in DOMAIN Fresh |-> DrawText(Fresh[i][1], 20 + 70 * i, 60, 20, <<255, 255, 255, 255 - 8 * Fresh[i][2]>>)], Say("down, right, space")>>
```

## Take the corner early
Ask for a turn before you reach the crossing, and you turn there.

In a maze, keep the direction that was asked for, and try it at each cell. Going on in the old one is what happens until then.

Also: cornering, turn buffer, maze movement.

```tla
With == 1
Window == [title |-> "Take the corner early", width |-> 640, height |-> 360, tps |-> 8]
Map == <<"################", "#......#.......#", "#.####.#.#####.#", "#.#..........#.#", "#.#.##.##.##.#.#", "#...#......#...#", "#.#.#.####.#.#.#", "#.#............#", "################">>
Open == CellsWith(Map, {"."})
Go(c, k) == <<c[1] + Toward[k][1], c[2] + Toward[k][2]>>
VARIABLES at, way, wish
Init == at = <<2, 2>> /\ way = "right" /\ wish = "right"
Next == \E taps \in KeysPressed(DOMAIN Toward) :
    LET ask  == IF taps # {} THEN CHOOSE k \in taps : TRUE ELSE IF With = 1 THEN wish ELSE way
        turn == Go(at, ask) \in Open
        now  == IF turn THEN ask ELSE way
    IN  /\ wish' = ask /\ way' = now /\ at' = IF Go(at, now) \in Open THEN Go(at, now) ELSE at
Draw == <<ClearBackground(<<28, 30, 52>>), {DrawRectangle(c[1] * 40 - 40, c[2] * 40 - 40, 38, 38, <<60, 64, 104>>) : c \in Open},
          Smooth("me", 125, DrawHero(at[1] * 40 - 21, at[2] * 40 - 4, 1, "stand")), DrawText(IF wish # way THEN "wants to go " \o wish ELSE "", 12, 334, 20, GOLD)>>
AlwaysInside == at \in Open
```

## It lies, but it is not fixed yet
A piece that has landed can still be pushed for half a second.

Begin a clock when the piece touches down. A push sets it back, but only so many times, or a player could wait for ever. The checker looks after that last part.

Also: lock delay, falling blocks, tetromino.

```tla
With == 1
Window == [title |-> "It lies, but it is not fixed yet", width |-> 640, height |-> 360, tps |-> 20]
Wait == 10     \* ticks until it is fixed
Most == 8      \* pushes that set the clock back
VARIABLES x, y, clock, pushes, fixed
Floor(c) == IF c \in 5..7 THEN 6 ELSE 8
Init == x = 6 /\ y = 1 /\ clock = 0 /\ pushes = 0 /\ fixed = {}
Next == \E taps \in KeysPressed({"left", "right"}) :
    LET to   == Clamp(x + Axis(taps, "left", "right"), 1, 11)
        nx   == IF y <= Floor(to) THEN to ELSE x
        lies == y = Floor(nx)
        push == nx # x /\ pushes < Most
        done == lies /\ clock >= With * Wait /\ ~push
    IN  /\ x' = (IF done THEN 6 ELSE nx) /\ y' = IF done THEN 1 ELSE IF lies THEN y ELSE y + 1
        /\ clock' = IF done \/ ~lies \/ push THEN 0 ELSE clock + 1
        /\ pushes' = IF done THEN 0 ELSE IF lies /\ push THEN pushes + 1 ELSE pushes
        /\ fixed' = IF done THEN (IF Cardinality(fixed) > 5 THEN {} ELSE fixed \cup {<<nx, y>>}) ELSE fixed
Block(c, color) == DrawRectangle(100 + 38 * c[1], 20 + 34 * c[2], 36, 32, color)
Draw == <<Room, {Block(<<c, Floor(c) + 1>>, GRAY) : c \in 1..11}, {Block(c, PURPLE) : c \in fixed}, Block(<<x, y>>, IF clock > 0 THEN <<255, 255 - 12 * clock, 120>> ELSE GOLD), Say("push it off the step after it has landed")>>
AlwaysFixedInTime == pushes <= Most /\ clock <= Wait
Small == Cardinality(fixed) < 2
```

## Down through a thin floor
Down and jump lets you fall through a platform that you jumped onto from below.

A thin floor holds only who comes from above. To let go, forget it for some ticks. Without the forgetting, the feet are caught again at once.

Also: one-way platform, drop through.

```tla
With == 1
Rocks == {Rectangle(0, 320, 640, 40)}
Thin  == {Rectangle(200, 240, 240, 10), Rectangle(260, 160, 120, 10)}
VARIABLES man, v, drop
Init == man = Man(310, 126) /\ v = 0 /\ drop = 0
Next == \E keys \in KeysDown({"left", "right", "down"}), taps \in KeysPressed({"space"}) :
    LET holds == IF drop > 0 THEN Rocks ELSE Rocks \cup {t \in Thin : man.y + 34 <= t.y}
        stand == OnFloor(man, holds)
        fall  == "space" \in taps /\ "down" \in keys /\ stand
        up    == IF "space" \in taps /\ stand /\ ~fall THEN -14 ELSE Min(v + 1, 10)
        to    == Move(man, <<4 * Axis(keys, "left", "right"), up>>, holds)
    IN  /\ man' = [to EXCEPT !.x = Clamp(@, 0, 616)] /\ v' = IF to.y = man.y + up THEN up ELSE 0
        /\ drop' = IF fall THEN 12 * With ELSE Max(0, drop - 1)
Draw == <<Room, DrawSolids(Rocks), {DrawRectangleRec(t, GOLD) : t \in Thin}, DrawMan(man, 1, v), Say("hold down and press space")>>
```

## A cursor that sticks
The cursor is drawn to what can be chosen, so you need not aim well.

Choose the nearest thing within reach, not only the one under the pointer. On phones, where a finger is as wide as a button, this is most of what makes a menu feel right.

Also: magnetism, snapping, big targets, aim.

```tla
With == 1
Reach == 60    \* pixels
Gems == {<<120, 120>>, <<230, 220>>, <<320, 110>>, <<430, 250>>, <<520, 140>>}
VARIABLES at, got
Init == at = <<320, 200>> /\ got = {}
Best == LET near == {g \in Gems : Distance(at, g) <= (IF With = 1 THEN Reach ELSE 12)} IN {g \in near : \A h \in near : Distance(at, g) <= Distance(at, h)}
Next == \E taps \in KeysPressed({"mouse_left"}), m \in MousePosition(640, 360) :
    at' = m /\ got' = IF "mouse_left" \notin taps THEN got ELSE IF got = Gems THEN {} ELSE got \cup Best
Draw == <<Room, {DrawThing("gem", g[1], g[2], IF g \in got THEN 5 ELSE 3) : g \in Gems}, {DrawRing(g, 24, 28, 0, 360, 24, GOLD) : g \in Best}, DrawCircleLines(at[1], at[2], 5, WHITE), Say("click near a gem")>>
```

## The edge will not take you
Walking, you stop at the edge. You have to mean it to fall.

Hold a key for care, or let every slow walk be a careful one. The step is not taken if there is no floor under where it leads.

Also: ledge guard, edge stop, walk versus run.

```tla
With == 1
Rocks == {Rectangle(160, 240, 320, 120)}
VARIABLES man, v
Init == man = Man(300, 206) /\ v = 0
Next == \E keys \in KeysDown({"left", "right", "x"}) :
    LET runs == "x" \in keys
        dx   == Axis(keys, "left", "right") * (IF runs THEN 6 ELSE 2)
        safe == With = 0 \/ runs \/ ~OnFloor(man, Rocks) \/ OnFloor([man EXCEPT !.x = @ + dx], Rocks)
        to   == Move(man, <<IF safe THEN dx ELSE 0, Min(v + 1, 12)>>, Rocks)
    IN  man' = (IF to.y > 380 THEN Man(300, 100) ELSE to) /\ v' = IF to.y = man.y + Min(v + 1, 12) THEN Min(v + 1, 12) ELSE 0
Draw == <<Meadow, DrawSolids(Rocks), DrawMan(man, 1, v), Say("walk to the edge. hold x to run")>>
```

## Hang on
Miss the top of a wall by a hand, and you hang from it.

If the hero falls past an edge that his hands could reach, stop him there. Up climbs, and down lets go. It turns a lost jump into a small adventure.

Also: ledge grab, climbing up.

```tla
With == 1
Rocks == {Rectangle(0, 320, 300, 40), Rectangle(380, 170, 260, 190)}
VARIABLES man, v, hangs
Init == man = Man(60, 286) /\ v = 0 /\ hangs = FALSE
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"up", "down", "space"}) :
    LET up   == IF taps \cap {"space", "up"} # {} /\ OnFloor(man, Rocks) THEN -16 ELSE Min(v + 1, 12)
        to   == Move(man, <<4 * Axis(keys, "left", "right"), up>>, Rocks)
        grab == With = 1 /\ up > 0 /\ to.x = 356 /\ "right" \in keys /\ man.y < 170 /\ to.y >= 170
    IN  IF hangs
        THEN /\ hangs' = (taps = {}) /\ v' = 0
             /\ man' = IF taps \cap {"up", "space"} # {} THEN Man(384, 136) ELSE man
        ELSE /\ hangs' = grab /\ v' = IF grab \/ to.y # man.y + up THEN 0 ELSE up
             /\ man' = IF to.y > 380 \/ to.x > 600 THEN Man(60, 200) ELSE IF grab THEN Man(356, 170) ELSE to
Draw == <<Meadow, DrawSolids(Rocks), IF hangs THEN DrawHero(man.x + 12, man.y + 34, 1, "run1") ELSE DrawMan(man, 1, v), Say(IF hangs THEN "up to climb, down to let go" ELSE "jump over to the high ground")>>
```

## Ask before it is gone
What cannot be taken back takes a longer press.

A question box is answered without being read. A button that must be held for a second is understood by everybody, and cannot be pressed by mistake.

Also: hold to confirm, destructive action, undo.

```tla
With == 1
Long == 45     \* ticks
VARIABLES held, saves
Init == held = 0 /\ saves = 3
Next == \E keys \in KeysDown({"x"}) :
    LET now == IF "x" \in keys THEN held + 1 ELSE 0
        does == now = (IF With = 1 THEN Long ELSE 1)
    IN  /\ held' = Min(now, Long + 1) /\ saves' = IF does THEN (IF saves = 0 THEN 3 ELSE saves - 1) ELSE saves
Draw == <<Room, [i \in 1..saves |-> <<DrawRectangleRounded(Rectangle(60 + 180 * (i - 1), 100, 160, 100), 20, 6, <<90, 96, 150>>), DrawTextCentered("save " \o ToString(i), 140 + 180 * (i - 1), 140, 20, WHITE)>>],
          DrawRing(<<320, 280>>, 22, 32, 0, 360, 32, DARKGRAY), DrawRing(<<320, 280>>, 22, 32, -90, -90 + (360 * Min(held, Long)) \div Long, 32, RED), DrawTextCentered("x", 320, 270, 20, WHITE), Say("hold x to delete a save")>>
```
