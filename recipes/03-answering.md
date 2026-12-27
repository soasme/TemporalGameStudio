# Answering

What happens between the finger and the screen is where trust is won or lost.

## Answer at once
Something on the screen changes in the very tick of the press.

If the thing itself takes time, let a sign of it come first: a pose, a sound, a puff of dust. The switch puts eight ticks between them. It is hardly to be seen, and feels like glue.

Also: input latency, responsiveness, lag.

```tla
With == 1
VARIABLES x, line, puff      \* line: the keys of the last ticks
Init == x = 320 /\ line = [i \in 1..8 |-> 0] /\ puff = 0
Next == \E keys \in KeysDown({"left", "right"}) :
    LET go == Axis(keys, "left", "right")  use == IF With = 1 THEN go ELSE line[1]
    IN  line' = Append(Tail(line), go) /\ x' = Clamp(x + 6 * use, 20, 620) /\ puff' = IF use # 0 /\ x' # x THEN 6 ELSE Max(0, puff - 1)
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(x, 300, 1, IF puff = 0 THEN "stand" ELSE IF (x \div 18) % 2 = 0 THEN "run1" ELSE "run2"), DrawCircle(320, 330, 10, IF line[8] # 0 THEN GOLD ELSE DARKGRAY), Say("the light is your key. is he with it?")>>
```

## They warn, you do not
Your strokes begin now. Theirs are announced.

For the hero, put the weight after the blow. For a foe, put it before: twenty ticks at least, in a pose that can be read. It is the same animation, and only the order differs.

Also: telegraph, wind-up, anticipation, startup.

```tla
Warn == 40     \* ticks before the foe strikes
VARIABLES mine, his, hits
Init == mine = 0 /\ his = 0 /\ hits = 0
Next == \E taps \in KeysPressed({"space"}) :
    /\ mine' = (IF "space" \in taps /\ mine = 0 THEN 24 ELSE Max(0, mine - 1)) /\ his' = (his + 1) % 160
    /\ hits' = hits + One(mine' = 24)
Winds == his \in 100..(99 + Warn)
Draw == <<Room, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(240 + (IF mine > 12 THEN 12 ELSE mine), 300, 1, IF mine > 0 THEN "run1" ELSE "stand"), IF mine > 0 THEN DrawThing("sword", 262 + 2 * mine, 280, 4) ELSE <<>>,
          IF Winds THEN DrawShape("brute", 420 + (his - 100) \div 4, 270, -5, <<255, 200 - 4 * (his - 100), 120>>) ELSE DrawThing("brute", IF his > 99 + Warn THEN 360 ELSE 420, 270, -5),
          IF Winds THEN DrawText("!", 440, 200, 40, RED) ELSE <<>>, Say("space strikes at once. he does not")>>
```

## Even a no is an answer
A press that can do nothing still does something.

An empty gun clicks, and a full bag shakes its head. Silence reads as a broken button, and people press harder.

Also: dry fire, denied, cooldown feedback, error sound.

```tla
With == 1
VARIABLES shots, no, flash
Init == shots = 4 /\ no = 0 /\ flash = 0
Next == \E taps \in KeysPressed({"space", "r"}) :
    LET fire == "space" \in taps
    IN  /\ shots' = (IF "r" \in taps THEN 4 ELSE IF fire /\ shots > 0 THEN shots - 1 ELSE shots)
        /\ no' = (IF fire /\ shots = 0 THEN 12 * With ELSE Max(0, no - 1)) /\ flash' = IF fire /\ shots > 0 THEN 5 ELSE Max(0, flash - 1)
Draw == LET d == IF no > 0 THEN 6 * ((no % 3) - 1) ELSE 0 IN
    <<Room, DrawThing("turret", 260 - flash + d, 190, 9), IF flash > 0 THEN DrawPoly(<<350, 172>>, 6, 34, 9 * flash, YELLOW) ELSE <<>>,
      {DrawRectangle(240 + 24 * i + d, 280, 14, 30, IF i <= shots THEN GOLD ELSE IF no > 0 THEN RED ELSE DARKGRAY) : i \in 1..4}, Say("space until it is empty. r reloads")>>
Sound == IF flash' = 5 THEN PlayToneEx("noise", 900, 100, 160, 70) ELSE IF no' = 12 THEN PlayToneEx("square", 160, 120, 60, 40) ELSE <<>>
```

## The newest key wins
Roll from left to right, and you never stand still between them.

When both are down, go where the last one says, and go back to the first when it is let go. To add them up to nothing is right on paper, and wrong under the fingers.

Also: last key wins, opposite directions, SOCD.

```tla
With == 1
VARIABLES x, last
Init == x = 320 /\ last = 1
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"left", "right"}) :
    LET now  == IF Cardinality(taps) = 1 THEN Axis(taps, "left", "right") ELSE last
        both == {"left", "right"} \subseteq keys
    IN  last' = now /\ x' = Clamp(x + 5 * (IF both THEN With * now ELSE Axis(keys, "left", "right")), 20, 620)
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(x, 300, last, IF (x \div 14) % 2 = 0 THEN "run1" ELSE "run2"), Say("hold one, then press the other as well")>>
```

## Hold to repeat
One step at the press, a wait, and then many.

The wait keeps a tap from being two steps. Ten ticks of it and then a step every three is a good start, for falling pieces as well as for menus.

Also: key repeat, auto repeat, DAS.

```tla
Wait  == 10
Every == 3
VARIABLES at, held
Init == at = 5 /\ held = 0
Next == \E keys \in KeysDown({"left", "right"}) :
    LET go  == Axis(keys, "left", "right")  n == IF go = 0 THEN 0 ELSE held + 1
        now == n = 1 \/ (n > Wait /\ (n - Wait) % Every = 0)
    IN  held' = (IF n > 60 THEN n - Every * 10 ELSE n) /\ at' = IF now THEN Clamp(at + go, 1, 16) ELSE at
Draw == <<Room, {DrawRectangle(i * 36 - 4, 160, 34, 34, IF i = at THEN GOLD ELSE <<70, 74, 120>>) : i \in 1..16}, DrawBar(260, 230, 120, 8, held, Wait, SKYBLUE), Say("tap, then hold")>>
```

## Small tilts are small
Push a little and it moves finely, push far and it is fast.

A stick has a dead middle, and after it a curve: the square of the tilt. Here the mouse is the stick, and the ring its dead zone. Measure the zone all round, not for each axis, or the diagonals stick.

Also: dead zone, analogue stick, virtual joystick.

```tla
With == 1
Dead == 20
VARIABLES at, tilt
Init == at = <<3200, 1800>> /\ tilt = <<0, 0>>
Next == \E m \in MousePosition(640, 360) :
    LET d == <<m[1] - 540, m[2] - 260>>  far == Min(80, Distance(<<0, 0>>, d))
        force == IF far <= Dead THEN 0 ELSE IF With = 1 THEN ((far - Dead) * (far - Dead)) \div 60 ELSE far - Dead
    IN  tilt' = d /\ at' = IF far = 0 THEN at ELSE <<Clamp(at[1] + (d[1] * force) \div far, 200, 6200), Clamp(at[2] + (d[2] * force) \div far, 500, 3400)>>
Draw == <<Field, DrawThing("ship", at[1] \div 10, at[2] \div 10, 3), DrawCircle(540, 260, 80, <<0, 0, 0, 60>>), DrawCircleLines(540, 260, Dead, WHITE), DrawCircleV(StepTo(<<540, 260>>, <<540 + tilt[1], 260 + tilt[2]>>, 80), 14, WHITE), Say("move the mouse within the large ring")>>
```

## Tap, tap
Twice in a short while is another button.

Remember when the last press was. If a second comes within some fifteen ticks, it is a double one. Never let the first wait to see whether there is a second: do it, and then do more.

Also: double tap, run.

```tla
Soon == 15
VARIABLES x, since, dash, side
Init == x = 320 /\ since = 99 /\ dash = 0 /\ side = 1
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"left", "right"}) :
    LET go == Axis(taps, "left", "right")  twice == go # 0 /\ go = side /\ since < Soon
    IN  /\ since' = (IF go # 0 THEN 0 ELSE Min(99, since + 1)) /\ side' = (IF go # 0 THEN go ELSE side) /\ dash' = (IF twice THEN 14 ELSE Max(0, dash - 1))
        /\ x' = Clamp(x + (IF dash > 0 THEN 12 * side ELSE 3 * Axis(keys, "left", "right")), 20, 620)
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), IF dash > 0 THEN DrawHeroShape(x - 26 * side, 300, side, "run1", <<255, 255, 255, 120>>) ELSE <<>>, DrawHero(x, 300, side, IF (x \div 14) % 2 = 0 THEN "run1" ELSE "run2"), Say("press right twice")>>
```

## Short is one thing, long another
A tap throws, and a hold aims.

Decide when the button comes up, by how long it was down, or as soon as it has been down for long. The second is what makes it feel quick.

Also: tap versus hold, long press.

```tla
Long == 18
VARIABLES held, shield, balls
Init == held = 0 /\ shield = FALSE /\ balls = {}
Next == \E keys \in KeysDown({"space"}) :
    LET down == "space" \in keys
        tap  == ~down /\ held \in 1..Long
    IN  /\ held' = (IF down THEN Min(held + 1, 99) ELSE 0) /\ shield' = (down /\ held >= Long)
        /\ balls' = {b + 9 : b \in {b \in balls : b < 640}} \cup (IF tap THEN {240} ELSE {})
Draw == <<Room, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(220, 300, 1, "stand"), IF shield THEN DrawThing("shield", 256, 276, 5) ELSE <<>>, {DrawCircle(b, 274, 7, ORANGE) : b \in balls}, Say("tap space to throw, hold it for the shield")>>
```

## Fire for as long as it is held
Nobody should have to press a button a hundred times.

A held button repeats at the rate of the weapon. Let a tap that comes a little early still count, and quick fingers are not slower than lazy ones.

Also: automatic fire, fire rate.

```tla
Rate == 9
VARIABLES wait, shots
Init == wait = 0 /\ shots = {}
Next == \E keys \in KeysDown({"space"}), taps \in KeysPressed({"space"}) :
    LET fire == wait = 0 /\ ("space" \in keys \/ "space" \in taps)
    IN  wait' = (IF fire THEN Rate ELSE Max(0, wait - 1)) /\ shots' = {s - 10 : s \in {s \in shots : s > -20}} \cup (IF fire THEN {270} ELSE {})
Draw == <<Space, {DrawRectangle(317, s, 6, 16, YELLOW) : s \in shots}, DrawThing("ship", 320, 300 + (IF wait > 6 THEN 3 ELSE 0), 4), Say("hold space")>>
Sound == IF wait' = Rate THEN PlayToneEx("square", 700, 300, 60, 25) ELSE <<>>
```

## One button for what is near
The same key opens, takes and talks, and says which.

Find the nearest thing in reach and write its verb over it, before the key is pressed. If two are in reach, only one may be marked.

Also: interact button, context action, prompt.

```tla
Near == << [x |-> 120, what |-> "door", verb |-> "open"], [x |-> 300, what |-> "key", verb |-> "take"], [x |-> 500, what |-> "ghost", verb |-> "talk"] >>
VARIABLES x, did, t
Init == x = 210 /\ did = "" /\ t = 0
Reach == {i \in DOMAIN Near : Abs(Near[i].x - x) < 60}
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"space"}) :
    /\ x' = Clamp(x + 4 * Axis(keys, "left", "right"), 20, 620) /\ t' = (IF "space" \in taps /\ Reach # {} THEN 60 ELSE Max(0, t - 1))
    /\ did' = IF "space" \in taps /\ Reach # {} THEN "you " \o Near[CHOOSE i \in Reach : TRUE].verb \o " the " \o Near[CHOOSE i \in Reach : TRUE].what ELSE did
Draw == <<Room, DrawSolids({Rectangle(0, 300, 640, 60)}), {DrawThing(Near[i].what, Near[i].x, 270, 5) : i \in DOMAIN Near}, {DrawTextCentered("space: " \o Near[i].verb, Near[i].x, 200, 20, GOLD) : i \in Reach}, DrawHero(x, 300, 1, "stand"), Say(IF t > 0 THEN did ELSE "walk up to something")>>
```

## Drag and drop
Take it, carry it, and let it go where it fits.

Keep what is in the hand and by which point of it, or it will jump to the pointer. Show the place where it would land while it is still in the hand.

Also: pick up, inventory drag.

```tla
Homes == {<<120, 260>>, <<320, 260>>, <<520, 260>>}
Names == <<"gem", "potion", "star">>
VARIABLES at, hand, by
Init == at = <<<<120, 120>>, <<320, 120>>, <<520, 120>>>> /\ hand = 0 /\ by = <<0, 0>>
Next == \E keys \in KeysDown({"mouse_left"}), m \in MousePosition(640, 360) :
    LET down == "mouse_left" \in keys
        over == {i \in 1..3 : Distance(at[i], m) < 34}
        take == IF hand = 0 /\ down /\ over # {} THEN CHOOSE i \in over : TRUE ELSE hand
        fits == IF take = 0 THEN {} ELSE {h \in Homes : Distance(h, at[take]) < 70 /\ h \notin {at[j] : j \in 1..3 \ {take}}}
    IN  /\ hand' = (IF down THEN take ELSE 0) /\ by' = (IF hand = 0 /\ take # 0 THEN <<at[take][1] - m[1], at[take][2] - m[2]>> ELSE by)
        /\ at' = IF take = 0 THEN at ELSE [at EXCEPT ![take] = IF down THEN <<m[1] + by'[1], m[2] + by'[2]>> ELSE IF fits # {} THEN CHOOSE h \in fits : TRUE ELSE @]
Draw == <<Room, {DrawRectangleLines(h[1] - 40, h[2] - 40, 80, 80, IF hand # 0 /\ Distance(h, at[hand]) < 70 THEN GOLD ELSE GRAY) : h \in Homes}, [i \in 1..3 |-> DrawThing(Names[i], at[i][1], at[i][2], IF hand = i THEN 7 ELSE 6)], Say("drag them into the boxes")>>
```

## Three in a row
Press at the end of a blow, and the next one is stronger.

Each stroke leaves a window open. A press within it goes on to the next stroke, and the third ends the row. After the window he begins again.

Also: combo, attack chain, timing window.

```tla
VARIABLES n, t      \* the stroke, and its ticks
Long == <<18, 18, 34>>
Init == n = 0 /\ t = 0
Next == \E taps \in KeysPressed({"space"}) :
    LET ask == "space" \in taps  open == n # 0 /\ n < 3 /\ t > 10
    IN  \/ (n = 0 \/ (n = 3 /\ t > Long[3])) /\ n' = One(ask) /\ t' = 0
        \/ open /\ ask /\ n' = n + 1 /\ t' = 0
        \/ n # 0 /\ ~(open /\ ask) /\ ~(n = 3 /\ t > Long[3]) /\ (IF t > Long[n] + 14 THEN n' = 0 /\ t' = 0 ELSE n' = n /\ t' = t + 1)
Draw == <<Room, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(260 + 14 * n, 300, 1, IF n > 0 /\ t < 10 THEN "run1" ELSE "stand"),
          IF n > 0 /\ t < 14 THEN DrawThing("sword", 300 + 14 * n + 2 * t, 270 - 10 * n, 3 + 2 * n) ELSE <<>>, [i \in 1..n |-> DrawTextCentered(<<"one", "two", "THREE">>[i], 200 + 60 * i, 80, 20 + 6 * i, GOLD)], Say("space, space, space, in time")>>
Sound == IF n' # 0 /\ t' = 0 THEN PlayToneEx("noise", 500 + 300 * n', 200, 80 + 40 * n', 60) ELSE <<>>
AlwaysAStroke == n \in 0..3
```

## The world goes on without waiting for the picture
However fast the screen is, the game runs at the same pace.

A tick is the only clock that the rules know. The studio draws as often as it can and glides between the ticks, so there is nothing for you to do. Turn `tps` down to see what is hidden there.

Also: fixed timestep, interpolation, smooth motion.

```tla
Window == [title |-> "Ticks and frames", width |-> 640, height |-> 360, tps |-> 6]
VARIABLE t
Init == t = 0
Next == t' = (t + 1) % 24
Path(n) == <<60 + 22 * n, 240 - (Sin(15 * n) * 60) \div 1000>>
Draw == <<Room, DrawText("as it is", 20, 60, 20, GRAY), DrawCircle(Path(t)[1], 110, 14, GRAY), DrawText("with Smooth", 20, 170, 20, GOLD), Smooth(<<"ball", t = 0>>, 167, DrawCircleV(Path(t), 14, GOLD)), Say("six ticks a second, and sixty frames")>>
```

## Swipe
On a phone, a stroke of the thumb is a direction.

The studio turns swipes into arrow keys, and a tap into the first other key, so a game that is written for keys is one for phones. Keep to one key and four ways, and it needs no buttons at all.

Also: touch gesture, flick, mobile.

```tla
Window == [title |-> "Swipe", width |-> 640, height |-> 360, tps |-> 20]
VARIABLES at, color
Colors == <<RED, GOLD, LIME, SKYBLUE, VIOLET>>
Init == at = <<8, 5>> /\ color = 1
Next == \E taps \in KeysPressed(DOMAIN Toward \cup {"space"}) :
    /\ color' = (IF "space" \in taps THEN (color % 5) + 1 ELSE color)
    /\ at' = <<Wrap(at[1] + Axis(taps, "left", "right"), 1, 17), Wrap(at[2] + Axis(taps, "up", "down"), 2, 10)>>
Draw == <<Room, Smooth("me", 80, DrawRectangleRounded(CellRec(at, 40), 40, 6, Colors[color])), Say("swipe, or use the arrows. tap, or press space")>>
```
