# Mastery

Hands learn when the rules are honest, the next try is quick, and there is room above.

## The same press, the same jump
What you do with the same hands comes out the same.

No dice in anything that the hero does. Here the last jump is drawn as a ghost of the next: they lie on each other, always.

Also: consistency, determinism, predictable.

```tla
VARIABLES y, v, line, last
Init == y = 0 /\ v = 0 /\ line = <<>> /\ last = <<>>
Next == \E keys \in KeysDown({"space"}), taps \in KeysPressed({"space"}) :
    LET up == IF y = 0 THEN (IF "space" \in taps THEN 15 ELSE 0) ELSE IF "space" \notin keys /\ v > 5 THEN 5 ELSE v - 1
    IN  y' = Max(0, y + up) /\ v' = (IF y + up <= 0 THEN 0 ELSE up) /\ (IF y = 0 /\ up = 15 THEN line' = <<15>> /\ last' = line ELSE line' = (IF y > 0 THEN Append(line, y') ELSE line) /\ UNCHANGED last)
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), [i \in DOMAIN last |-> DrawCircle(120 + 10 * i, 300 - last[i], 6, <<255, 255, 255, 140>>)], [i \in DOMAIN line |-> DrawCircle(120 + 10 * i, 300 - line[i], 3, RED)], DrawHero(120 + 10 * Len(line), 300 - y, 1, IF y > 0 THEN "jump" ELSE "stand"), Say("jump twice in the same way")>>
```

## Again, at once
You are trying again before you can be annoyed.

Under a second, with the music playing on, and in the same place. Whatever stands between a death and the next try is time in which people stop.

Also: instant retry, instant restart, quick retry, death.

```tla
With == 1
VARIABLES x, dead, tries
Init == x = 40 /\ dead = 0 /\ tries = 1
Gate(t) == (t \div 40) % 2 = 0
Next == \E keys \in KeysDown({"right"}) :
    LET hit == dead = 0 /\ x \in {200, 201, 202, 203, 204, 320, 321, 322, 323, 324, 440, 441, 442, 443, 444} /\ Scatter(x + tries) < 45
    IN  IF dead > 0 THEN dead' = dead - 1 /\ x' = (IF dead = 1 THEN 40 ELSE x) /\ tries' = (IF dead = 1 THEN (tries + 1) % 1000 ELSE tries)
        ELSE dead' = (IF hit THEN (IF With = 1 THEN 12 ELSE 200) ELSE 0) /\ x' = (IF x > 600 THEN 40 ELSE x + 5 * One("right" \in keys)) /\ UNCHANGED tries
Music == PlayTune(<<MidiNote(57), MidiNote(64), MidiNote(60), MidiNote(64)>>, 160, "triangle", 35)
Draw == <<Night, DrawSolids({Rectangle(0, 300, 640, 60)}), {DrawTriangle(<<180 + 120 * i, 300>>, <<220 + 120 * i, 300>>, <<200 + 120 * i, 270>>, RED) : i \in 0..2}, IF dead > 0 /\ With = 0 THEN <<DrawRectangle(0, 0, 640, 360, <<0, 0, 0, 200>>), DrawTextCentered("you have failed. loading...", 320, 160, 30, WHITE)>> ELSE DrawHero(x, 300, 1, IF dead > 0 THEN "hurt" ELSE IF (x \div 14) % 2 = 0 THEN "run1" ELSE "run2"), Say("hold right. try number " \o ToString(tries))>>
```

## The flag before the hard part
Practise the jump, and not the walk to it.

Remember the last flag that was passed, and begin again there. Put them just before what is hard, and after what is slow.

Also: checkpoint, respawn, save point.

```tla
Flags == {60, 700, 1300}
Rocks == {Rectangle(0, 300, 400, 60), Rectangle(520, 300, 400, 60), Rectangle(1060, 300, 400, 60), Rectangle(1600, 300, 300, 60)}
VARIABLES man, v, flag
Init == man = Man(60, 266) /\ v = 0 /\ flag = 60
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"space"}) :
    LET up == IF "space" \in taps /\ OnFloor(man, Rocks) THEN -14 ELSE Min(12, v + 1)  to == Move(man, <<5 * Axis(keys, "left", "right"), up>>, Rocks)
    IN  /\ man' = (IF to.y > 400 THEN Man(flag, 200) ELSE [to EXCEPT !.x = Clamp(@, 0, 1870)]) /\ v' = (IF to.y > 400 \/ to.y # man.y + up THEN 0 ELSE up)
        /\ flag' = CHOOSE f \in Flags : f <= Max(flag, man.x) /\ \A g \in Flags : g <= Max(flag, man.x) => g <= f
Draw == <<Meadow, Mode2D(Camera2D(<<320, 0>>, <<Clamp(man.x, 320, 1580), 0>>, 0, 100), <<DrawSolids(Rocks), {IF f <= flag THEN DrawThing("flag", f, 270, 6) ELSE DrawShape("flag", f, 270, 6, GRAY) : f \in Flags}, DrawMan(man, 1, v)>>), Say("fall, once you have passed a flag")>>
```

## A level with a beat
At full speed, the jumps come as in a song.

Space the obstacles by the time from press to press and not by the look: here one in every second. Then break the beat once, on purpose, and everybody sits up.

Also: rhythm level, sync, music.

```tla
Speed == 5
Beat  == 60    \* ticks from one to the next
VARIABLES t, y, v, falls
Stone(n) == n % 8 \notin {6, 7}
Init == t = 0 /\ y = 0 /\ v = 0 /\ falls = 0
Next == \E taps \in KeysPressed({"space"}) :
    LET up == IF y = 0 THEN (IF "space" \in taps THEN 12 ELSE 0) ELSE v - 1
    IN  t' = (t + 1) % (Beat * 64) /\ y' = Max(0, y + up) /\ v' = (IF y + up <= 0 THEN 0 ELSE up) /\ falls' = IF t % Beat = 0 /\ Stone(t \div Beat) /\ y < 24 THEN falls + 1 ELSE falls
Music == PlayTune([i \in 1..16 |-> IF i % 2 = 1 /\ Stone((i - 1) \div 2) THEN MidiNote(48) ELSE IF i % 2 = 0 THEN MidiNote(<<67, 64, 69, 67, 72, 71, 67, 64>>[i \div 2]) ELSE 0], (Beat * 1000) \div 120, "triangle", 45)
Draw == <<Night, DrawSolids({Rectangle(0, 300, 640, 60)}), {LET n == t \div Beat + k  x == 160 + Speed * (n * Beat - t) IN IF Stone(n) THEN DrawTriangle(<<x - 14, 300>>, <<x + 14, 300>>, <<x, 274>>, RED) ELSE <<>> : k \in 0..2}, DrawHero(160, 300 - y, 1, IF y > 0 THEN "jump" ELSE IF (t \div 5) % 2 = 0 THEN "run1" ELSE "run2"), Say("jump with the bass. fallen " \o ToString(falls))>>
```

## Gaps measured in jumps
Every gap looks as hard as it is.

Work out how far a jump goes, and build with parts of that: sixty percent is easy, seventy-five is fair, ninety is hard, and a hundred and one is a bug. The ruler comes from the same numbers as the jump.

Also: level metrics, gap width, reach.

```tla
Up    == 14
Run   == 5
Far   == Run * (2 * Up)        \* how far a jump goes
Parts == <<60, 75, 90, 101>>
VARIABLES man, v, level
Rocks == {Rectangle(0, 300, 160, 60), Rectangle(160 + (Far * Parts[level]) \div 100 + 24, 300, 640, 60)}
Init == man = Man(40, 266) /\ v = 0 /\ level = 1
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"space"}) :
    LET up == IF "space" \in taps /\ OnFloor(man, Rocks) THEN -Up ELSE Min(14, v + 1)  to == Move(man, <<Run * Axis(keys, "left", "right"), up>>, Rocks)  won == to.x > 600
    IN  man' = (IF won \/ to.y > 380 THEN Man(40, 266) ELSE [to EXCEPT !.x = Max(0, @)]) /\ v' = (IF won \/ to.y > 380 \/ to.y # man.y + up THEN 0 ELSE up) /\ level' = IF won THEN (level % 4) + 1 ELSE level
Draw == <<Meadow, DrawSolids(Rocks), DrawRectangle(160, 340, (Far * Parts[level]) \div 100, 4, GOLD), DrawMan(man, 1, v), Say("a gap of " \o ToString(Parts[level]) \o " percent of a jump")>>
```

## Good, and perfect
Everybody gets through, and some shine.

A wide window for it to work, and a narrow one in the middle that is worth more. Never ask for the narrow one.

Also: perfect timing, timing windows, tiers, skill shot.

```tla
Wide == 12
Narrow == 3
VARIABLES t, score, said, age
Init == t = 0 /\ score = 0 /\ said = "" /\ age = 0
Next == \E taps \in KeysPressed({"space"}) :
    LET off == Abs(t - 60)  hit == "space" \in taps
    IN  /\ t' = (IF hit THEN 0 ELSE (t + 1) % 120) /\ said' = (IF hit THEN (IF off <= Narrow THEN "perfect!" ELSE IF off <= Wide THEN "good" ELSE "oh") ELSE said)
        /\ age' = (IF hit THEN 0 ELSE Min(60, age + 1)) /\ score' = score + (IF ~hit THEN 0 ELSE IF off <= Narrow THEN 5 ELSE IF off <= Wide THEN 2 ELSE 0)
Draw == <<Room, DrawRectangle(80, 170, 480, 30, <<70, 74, 120>>), DrawRectangle(320 - 4 * Wide, 170, 8 * Wide, 30, LIME), DrawRectangle(320 - 4 * Narrow, 170, 8 * Narrow, 30, GOLD), DrawRectangle(80 + 4 * t - 3, 160, 6, 50, WHITE), IF age < 40 THEN DrawTextCentered(said, 320, 110 - age \div 2, 30, WHITE) ELSE <<>>, DrawTextCentered(score, 320, 250, 40, GOLD), Say("space in the green, or in the gold")>>
```

## The brave way
Two ways to the same place, and the harder has more on it.

Put the reward where it can be seen from the easy way. Never put anything there that is needed later.

Also: risk and reward, optional challenge, risk route, high road.

```tla
Rocks == {Rectangle(0, 320, 640, 40), Rectangle(150, 240, 50, 10), Rectangle(290, 170, 40, 10), Rectangle(420, 120, 40, 10)}
Coins == {<<240, 190>>, <<310, 130>>, <<375, 110>>, <<440, 80>>, <<500, 140>>}
VARIABLES man, v, left, sum
Init == man = Man(20, 286) /\ v = 0 /\ left = Coins /\ sum = 0
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"space"}) :
    LET up == IF "space" \in taps /\ OnFloor(man, Rocks) THEN -15 ELSE Min(12, v + 1)  to == Move(man, <<4 * Axis(keys, "left", "right"), up>>, Rocks)  home == to.x > 610  got == {c \in left : Distance(c, <<man.x + 12, man.y + 17>>) < 30}
    IN  man' = (IF home THEN Man(20, 286) ELSE [to EXCEPT !.x = Max(0, @)]) /\ v' = (IF to.y = man.y + up THEN up ELSE 0) /\ left' = (IF home THEN Coins ELSE left \ got) /\ sum' = sum + Cardinality(got) + One(home)
Draw == <<Meadow, DrawSolids(Rocks), {DrawThing("coin", c[1], c[2], 4) : c \in left}, DrawThing("flag", 610, 270, 8), DrawMan(man, 1, v), Say("walk along below, or climb. coins: " \o ToString(sum))>>
```

## Up, and rest
After a hard minute there comes an easy one.

Draw the line of how hard it is before you build the level. It climbs in waves, and the rests get a little higher each time. Two peaks in a row are a wall.

Also: pacing, difficulty curve, tension and release.

```tla
VARIABLES t, x
Hard(a) == 2 + a \div 200 + ((a % 240) * (a % 240)) \div 9000 - (IF a % 240 > 180 THEN ((a % 240) - 180) \div 7 ELSE 0)
Init == t = 0 /\ x = 320
Next == \E keys \in KeysDown({"left", "right"}) : t' = (t + 1) % 960 /\ x' = Clamp(x + 5 * Axis(keys, "left", "right"), 20, 620)
Draw == <<Night, DrawSolids({Rectangle(0, 300, 640, 60)}), {DrawRectangle((2 * i) \div 3, 356 - 6 * Clamp(Hard(i), 0, 9), 7, 6 * Clamp(Hard(i), 0, 9), IF i < t THEN GOLD ELSE <<150, 110, 90>>) : i \in {10 * k : k \in 0..95}},
          {LET y == (Scatter(i) * 4 + t * 4) % 420 IN DrawThing("bomb", (Scatter(i * 7 + (Scatter(i) * 4 + t * 4) \div 420) * 6) + 20, y - 40, 3) : i \in 1..Clamp(Hard(t), 1, 9)}, DrawHero(x, 300, 1, "stand"), Say("the line below is how hard it is")>>
```

## See yourself get better
Your last self runs beside you.

Keep where you were at each tick of the best run, and draw it. Nobody else is as interesting to beat.

Also: personal best, progress, time trial.

```tla
Window == [title |-> "See yourself get better", width |-> 640, height |-> 360, tps |-> 30]
VARIABLES x, line, best, wait
Init == x = 20 /\ line = <<>> /\ best = <<>> /\ wait = 0
Next == \E taps \in KeysPressed({"left", "right"}) :
    LET ok == IF Len(line) % 2 = 0 THEN "left" \in taps ELSE "right" \in taps  to == x + (IF taps # {} THEN 14 ELSE 0)
    IN  IF wait > 0 THEN wait' = wait - 1 /\ UNCHANGED <<x, line, best>>
        ELSE IF to >= 600 THEN x' = 20 /\ line' = <<>> /\ best' = (IF best = <<>> \/ Len(line) < Len(best) THEN line ELSE best) /\ wait' = 20
        ELSE x' = to /\ line' = Append(line, to) /\ UNCHANGED <<best, wait>>
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawThing("flag", 610, 250, 10), IF Len(line) + 1 \in DOMAIN best THEN DrawHeroShape(best[Len(line) + 1], 300, 1, "run1", <<255, 255, 255, 130>>) ELSE <<>>, DrawHero(x, 300, 1, IF (x \div 14) % 2 = 0 THEN "run1" ELSE "run2"), Say("left, right, left, right. best: " \o (IF best = <<>> THEN "none" ELSE ToString(Len(best) \div 3)))>>
```

## Fetch it back
What you lost lies where you lost it.

Drop it there, and let him have one try to get it. Failing becomes the beginning of a small adventure. The checker keeps the books: no coin is ever made out of nothing.

Also: corpse run, recover what was lost.

```tla
VARIABLES x, coins, lost, wait
Init == x = 60 /\ coins = 5 /\ lost = [x |-> 0, n |-> 0] /\ wait = 0
Next == \E keys \in KeysDown({"left", "right"}) :
    LET to == Clamp(x + 5 * Axis(keys, "left", "right"), 20, 620)  dies == x \in 480..484 \/ x \in 500..504
        got == lost.n > 0 /\ Abs(lost.x - x) < 20 /\ wait = 0
    IN  /\ wait' = Max(0, IF dies THEN 40 ELSE wait - 1) /\ x' = (IF dies THEN 60 ELSE to)
        /\ coins' = (IF dies THEN 0 ELSE IF got THEN coins + lost.n ELSE coins) /\ lost' = IF dies THEN [x |-> x - 40, n |-> coins + 0] ELSE IF got THEN [lost EXCEPT !.n = 0] ELSE lost
Draw == <<Night, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawTriangle(<<476, 300>>, <<516, 300>>, <<496, 262>>, RED), IF lost.n > 0 THEN <<DrawThing("coin", lost.x, 280, 4), DrawText(lost.n, lost.x - 5, 240, 20, GOLD)>> ELSE <<>>, DrawHero(x, 300, 1, "stand"), Say("coins: " \o ToString(coins))>>
AlwaysAtMostFive == coins + lost.n <= 5
```

## Why it went wrong
A moment to see what it was.

Stop for half a second and point at the culprit. A failure that is understood is a lesson, and any other is an insult.

Also: death replay, readable failure, kill cam.

```tla
With == 1
VARIABLES x, t, who, stop
Foes == 3
At(i) == <<(97 * i + t * (2 + i)) % 700, 120 + 50 * i>>
Init == x = 320 /\ t = 0 /\ who = 0 /\ stop = 0
Next == \E keys \in KeysDown({"up", "down"}) :
    LET hit == {i \in 1..Foes : Distance(At(i), <<320, x>>) < 26}
    IN  IF stop > 1 THEN stop' = stop - 1 /\ UNCHANGED <<x, t, who>>
        ELSE IF stop = 1 THEN stop' = 0 /\ x' = 330 /\ who' = 0 /\ t' = (t + 60) % 4200
        ELSE x' = Clamp(x + 4 * Axis(keys, "up", "down"), 60, 330) /\ t' = (t + 1) % 4200 /\ who' = (IF hit = {} THEN 0 ELSE CHOOSE i \in hit : TRUE) /\ stop' = IF hit = {} THEN 0 ELSE IF With = 1 THEN 50 ELSE 2
Draw == <<Room, [i \in 1..Foes |-> DrawThing("bat", At(i)[1], At(i)[2], 4)], DrawHero(320, x + 18, 1, IF stop > 0 THEN "hurt" ELSE "stand"), IF who > 0 THEN <<DrawRing(At(who), 34, 900, 0, 360, 40, <<0, 0, 0, 150>>), DrawTextCentered("the bat", At(who)[1], At(who)[2] - 60, 20, RED)>> ELSE <<>>, Say("up and down, between the bats")>>
```

## Bronze, silver, gold
Three marks on the same clock.

Everybody can get the first. The last is a few ticks slower than the best that you know of, and the checker knows the very best.

Also: medals, par time, targets.

```tla
Marks == <<240, 150, 95>>
VARIABLES x, t, last
Init == x = 40 /\ t = 0 /\ last = 0
Next == \E keys \in KeysDown({"right"}), taps \in KeysPressed({"space"}) :
    LET to == x + 4 * One("right" \in keys) + 24 * One("space" \in taps) IN IF to >= 600 THEN x' = 40 /\ t' = 0 /\ last' = t ELSE x' = to /\ t' = (IF x = 40 /\ to = 40 THEN 0 ELSE t + 1) /\ UNCHANGED last
Medal(n) == IF n = 0 THEN 0 ELSE Cardinality({i \in DOMAIN Marks : n <= Marks[i]})
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawThing("flag", 610, 250, 10), DrawHero(x, 300, 1, IF (x \div 14) % 2 = 0 THEN "run1" ELSE "run2"), DrawText(t, 300, 60, 40, WHITE),
          [i \in 1..3 |-> <<DrawCircle(220 + 100 * (i - 1), 160, 26, IF Medal(last) >= i THEN <<<<190, 120, 60>>, <<200, 206, 216>>, GOLD>>[i] ELSE <<0, 0, 0, 50>>), DrawTextCentered(Marks[i], 220 + 100 * (i - 1), 194, 20, WHITE)>>], Say("run with right, and leap with space. last: " \o ToString(last))>>
```

## Slower, to learn it
Half as fast is the same game.

Take a step only in every second tick, or third. Nothing else changes, and so what the hands learn slowly is still true when it is quick.

Also: practice mode, game speed, slow.

```tla
Slow == 2      \* one step in so many ticks
VARIABLES t, clock, y, v
Init == t = 0 /\ clock = 0 /\ y = 0 /\ v = 0
Next == \E keys \in KeysDown({"space"}) :
    IF clock + 1 < Slow THEN clock' = clock + 1 /\ UNCHANGED <<t, y, v>>
    ELSE LET up == IF y = 0 THEN (IF "space" \in keys THEN 13 ELSE 0) ELSE v - 1 IN clock' = 0 /\ t' = (t + 1) % 560 /\ y' = Max(0, y + up) /\ v' = IF y + up <= 0 THEN 0 ELSE up
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), {LET x == 160 + 280 * k - 5 * (t % 56) IN DrawThing("slime", x, 284, 4) : k \in 0..2}, DrawHero(160, 300 - y, 1, IF y > 0 THEN "jump" ELSE IF (t \div 5) % 2 = 0 THEN "run1" ELSE "run2"), Say("jump over the slimes. set Slow to 1 when you can")>>
```

## Nearly there
Seeing how close you got turns a loss into another try.

On defeat, draw one bar with where you fell, your best run, and the goal, with retry right underneath. Never fake the progress; players notice at once.

Also: so close, near miss, progress bar, defeat screen, best attempt.

```tla
With == 1
Goal == 10
VARIABLES x, best, dead, shown
Init == x = 0 /\ best = 0 /\ dead = FALSE /\ shown = 0
Next == \E taps \in KeysPressed({"right", "space", "x"}) :
    IF dead THEN (IF "space" \in taps THEN x' = 0 /\ dead' = FALSE /\ shown' = 0 /\ UNCHANGED best ELSE UNCHANGED <<x, best, dead, shown>>)
    ELSE IF "x" \in taps THEN dead' = TRUE /\ shown' = (IF With = 1 THEN x ELSE Goal - 1) /\ best' = Max(best, x) /\ UNCHANGED x
    ELSE IF "right" \in taps /\ x < Goal THEN x' = x + 1 /\ best' = Max(best, x + 1) /\ dead' = (x + 1 = Goal) /\ shown' = (IF x + 1 = Goal THEN Goal ELSE shown)
    ELSE UNCHANGED <<x, best, dead, shown>>
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawThing("flag", 580, 250, 8), DrawHero(60 + 50 * x, 300, 1, "stand"),
          IF dead THEN <<DrawRectangle(110, 90, 420, 130, <<28, 30, 52, 230>>),
                         DrawBar(140, 135, 360, 20, shown, Goal, IF shown = Goal THEN GOLD ELSE RED),
                         DrawRectangle(140 + 36 * best - 2, 128, 4, 34, WHITE),
                         DrawTextCentered(IF shown = Goal THEN "made it! space again" ELSE ToString(10 * shown) \o "% there. space to retry", 320, 178, 22, WHITE)>> ELSE <<>>,
          Say("right runs, x fails here, space retries")>>
NeverFakeProgress == dead => shown = x
```

## Across the gap
A hinted leap cuts the level short for players who spot it and make it.

Place a small visual clue beside a faster route that asks for a little skill, and keep the safe road open underneath. Never hide the shortcut so deeply that nobody can find it.

Also: hidden shortcut, secret route, skip, speedrun, warp zone.

```tla
With == 1
VARIABLES me, won, entered, steps
Init == me = <<1, 1>> /\ won = FALSE /\ entered = FALSE /\ steps = 0
OnShortcut(p) == p[1] \in 3..6 /\ p[2] = 2
Next == \E taps \in KeysPressed({"left", "right", "up", "down", "space"}) :
    IF won THEN (IF "space" \in taps THEN me' = <<1, 1>> /\ won' = FALSE /\ entered' = FALSE /\ steps' = 0 ELSE UNCHANGED <<me, won, entered, steps>>)
    ELSE LET nx == Clamp(me[1] + Axis(taps, "left", "right"), 1, 8)
             ny == IF "up" \in taps /\ me[1] \in 2..6 THEN 2 ELSE IF "down" \in taps THEN 1 ELSE me[2]
             to == IF OnShortcut(<<nx, ny>>) /\ me[1] = 3 /\ "right" \in taps THEN <<7, 1>> ELSE <<nx, ny>>
         IN  /\ me' = to /\ won' = (to[1] = 8) /\ entered' = (entered \/ OnShortcut(to))
             /\ steps' = IF to # me THEN Min(steps + 1, 12) ELSE steps
Clue == With = 1
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60), Rectangle(160, 200, 280, 18)}),
          IF Clue THEN {DrawThing("coin", 180 + 70 * i, 176, 3) : i \in 0..3} ELSE <<>>,
          DrawThing("flag", 580, 250, 8), DrawHero(60 + 70 * (me[1] - 1), IF me[2] = 2 THEN 200 ELSE 300, 1, IF me[2] = 2 THEN "jump" ELSE "stand"),
          DrawText("steps: " \o ToString(steps), 20, 46, 20, DARKBLUE),
          Say(IF won THEN "won! space to reset" ELSE "arrows move, up takes the high gap")>>
NeverBlindShortcut == entered => Clue
```
