# For everybody

Comfort is good feel for those whom the first version forgot.

## Your own keys
The game fits your hands, whatever they are.

Ask for deeds and not for keys: a table says which key does what, and the table is a part of the state. When two want the same key, let them change places.

Also: remapping, rebinding, controls, accessibility.

```tla
Deeds == <<"left", "right", "jump">>
Keys == {"a", "d", "j", "k", "space", "left", "right", "up"}
VARIABLES map, ask, x, y, v
Init == map = <<"left", "right", "space">> /\ ask = 0 /\ x = 320 /\ y = 0 /\ v = 0
Next == \E keys \in KeysDown(Keys), taps \in KeysPressed(Keys \cup {"enter"}) :
    IF ask > 0
    THEN /\ UNCHANGED <<x, y, v>>
         /\ IF taps \cap Keys = {} THEN UNCHANGED <<map, ask>> ELSE LET k == CHOOSE k \in taps \cap Keys : TRUE IN map' = [i \in 1..3 |-> IF i = ask THEN k ELSE IF map[i] = k THEN map[ask] ELSE map[i]] /\ ask' = (ask + 1) % 4
    ELSE LET up == IF y = 0 THEN (IF map[3] \in taps THEN 14 ELSE 0) ELSE v - 1 IN
         /\ ask' = One("enter" \in taps) /\ UNCHANGED map /\ x' = Clamp(x + 5 * Axis(keys, map[1], map[2]), 20, 620) /\ y' = Max(0, y + up) /\ v' = IF y + up <= 0 THEN 0 ELSE up
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(x, 300 - y, 1, IF y > 0 THEN "jump" ELSE "stand"), [i \in 1..3 |-> <<DrawText(Deeds[i], 40, 30 + 30 * i, 20, DARKBLUE), DrawText(IF ask = i THEN "press a key" ELSE map[i], 120, 30 + 30 * i, 20, IF ask = i THEN RED ELSE BLACK)>>], Say(IF ask > 0 THEN "which key is it to be?" ELSE "enter: choose the keys")>>
AlwaysThreeKeys == Cardinality(Range(map)) = 3
```

## Hold it, or press it once
No hand has to be tired by a game.

For whatever is held for long, offer a switch: press to begin, and press to end. It is one variable.

Also: toggle, sprint, crouch, accessibility.

```tla
Toggle == 1    \* 1: press once, 0: hold
VARIABLES x, runs
Init == x = 60 /\ runs = FALSE
Next == \E keys \in KeysDown({"left", "right", "x"}), taps \in KeysPressed({"x"}) :
    LET now == IF Toggle = 1 THEN (IF taps # {} THEN ~runs ELSE runs) ELSE "x" \in keys IN runs' = now /\ x' = Wrap(x + Axis(keys, "left", "right") * (IF now THEN 8 ELSE 3), 0, 640)
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(x, 300, 1, IF (x \div 14) % 2 = 0 THEN "run1" ELSE "run2"), DrawTextCentered(IF runs THEN "running" ELSE "walking", 320, 120, 30, WHITE), Say(IF Toggle = 1 THEN "press x once" ELSE "hold x")>>
```

## Never by colour alone
It can be played in grey.

One in twelve men sees red and green as one. Give each colour a shape as well, or a sign, or a word. Look at it in grey: can you still play?

Also: colour blind, shapes, symbols.

```tla
With == 1
VARIABLES board, grey, at
Init == board = [c \in Cells(8, 4) |-> 1 + ((c[1] * 7 + c[2] * 5 + (c[1] * c[2]) \div 3) % 4)] /\ grey = FALSE /\ at = <<1, 1>>
Next == \E taps \in KeysPressed(DOMAIN Toward \cup {"space", "x"}) :
    /\ grey' = (IF "x" \in taps THEN ~grey ELSE grey) /\ at' = <<Clamp(at[1] + Axis(taps, "left", "right"), 1, 8), Clamp(at[2] + Axis(taps, "up", "down"), 1, 4)>>
    /\ board' = IF "space" \in taps THEN [board EXCEPT ![at] = (@ % 4) + 1] ELSE board
Tone == <<RED, LIME, SKYBLUE, GOLD>>
Draw == <<Room, {LET n == board[c]  p == <<70 * c[1] + 5, 70 * c[2]>>  color == IF grey THEN <<150, 150, 150>> ELSE Tone[n] IN
          IF With = 0 THEN DrawCircleV(p, 26, color) ELSE CASE n = 1 -> DrawCircleV(p, 24, color) [] n = 2 -> DrawRectangle(p[1] - 21, p[2] - 21, 42, 42, color) [] n = 3 -> DrawPoly(p, 3, 30, 30, color) [] OTHER -> DrawPoly(p, 4, 30, 0, color) : c \in Cells(8, 4)}, DrawRectangleLines(70 * at[1] - 27, 70 * at[2] - 32, 64, 64, WHITE), Say("x takes the colours away. space changes one")>>
```

## Less shaking, less flashing
One number that goes down to nothing.

Put the limit where the effects are made and not into each of them. No more than three flashes in a second, ever.

Also: reduce motion, photosensitivity, flashes.

```tla
Much == 100    \* percent of the shaking and flashing
VARIABLES n, wait
Init == n = 0 /\ wait = 0
Next == \E taps \in KeysPressed({"space"}) : n' = (IF "space" \in taps THEN (n + 1) % 100 ELSE n) /\ wait' = IF "space" \in taps /\ wait = 0 THEN 20 ELSE Max(0, wait - 1)
Quake(p, ms) == IF Much = 0 THEN <<>> ELSE Shake((p * Much) \div 100, ms)
Light(ms) == IF Much = 0 \/ wait > 0 THEN <<>> ELSE Flash(<<255, 255, 255, (120 * Much) \div 100>>, ms)
Draw == <<Room, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawThing("bomb", 320, 260, 8), DrawBar(220, 90, 200, 12, Much, 100, GOLD), DrawTextCentered(n, 320, 120, 40, WHITE), Say("space. then slide Much down to 0")>>
Effects == IF n' # n THEN <<Quake(16, 400), Light(150), Burst(<<320, 260>>, 30, ORANGE, 300, 500)>> ELSE <<>>
```

## Help without a word about it
Slower, more hearts, or nothing that hurts: as you like.

Name what it does, and not who it is for. Take nothing away from anybody who uses it.

Also: assist mode, difficulty options, invincibility.

```tla
Speed  == 100   \* percent
Hearts == 3
Hurts  == 1     \* 0: nothing does
VARIABLES t, part, y, v, life
Init == t = 0 /\ part = 0 /\ y = 0 /\ v = 0 /\ life = Hearts
Next == \E keys \in KeysDown({"space"}) :
    IF part + Speed < 100 THEN part' = part + Speed /\ UNCHANGED <<t, y, v, life>>
    ELSE LET up == IF y = 0 THEN (IF "space" \in keys THEN 13 ELSE 0) ELSE v - 1  x == 500 - ((t * 5) % 560) IN
         part' = (part + Speed) % 100 /\ t' = (t + 1) % 1120 /\ y' = Max(0, y + up) /\ v' = (IF y + up <= 0 THEN 0 ELSE up) /\ life' = IF Hurts = 1 /\ x = 150 /\ y < 30 THEN (IF life <= 1 THEN Hearts ELSE life - 1) ELSE Min(life, Max(1, Hearts))
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawThing("slime", 500 - ((t * 5) % 560), 284, 4), DrawHero(150, 300 - y, 1, IF y > 0 THEN "jump" ELSE "stand"), DrawHearts(12, 44, life, Max(1, Hearts)), Say("jump with space. set the numbers as you like")>>
```

## Sounds that can be read
Who made it, and from where.

A line for each sound that matters, with an arrow, on a ground of its own. Many people play without sound, and not only those who cannot hear.

Also: captions, subtitles, sound cues.

```tla
VARIABLES t, last, side
Init == t = 0 /\ last = "" /\ side = 1
What == <<"a door creaks", "steps", "a growl", "glass breaks">>
Next == \E keys \in KeysDown({"space"}), i \in 1..4, s \in {-1, 1} : IF t = 0 THEN t' = 120 /\ last' = What[i] /\ side' = s ELSE t' = t - 1 /\ UNCHANGED <<last, side>>
Draw == <<ClearBackground(<<16, 16, 28>>), DrawCircleGradient(320, 200, 160, <<70, 66, 90>>, <<16, 16, 28>>), DrawHero(320, 220, 1, "stand"), IF t > 30 THEN <<DrawRectangle(170, 290, 300, 40, <<0, 0, 0, 200>>), DrawTextCentered("[" \o last \o "]", 320, 300, 20, WHITE), DrawPoly(<<IF side = 1 THEN 490 ELSE 150, 310>>, 3, 14, IF side = 1 THEN 0 ELSE 180, GOLD)>> ELSE <<>>, Say("something is out there")>>
Sound == IF t' = 120 THEN PlayToneEx("noise", IF last' = "glass breaks" THEN 4000 ELSE 300, 80, 250, 50) ELSE <<>>
```

## Large enough
It can be read from a sofa, and by whoever left their glasses upstairs.

Work out every size from one number. Keep what matters away from the rim, and cut a line before you shrink it.

Also: text size, legibility, safe area.

```tla
Text == 100    \* percent: 100 to 200
VARIABLE t
Init == t = 0
Next == t' = (t + 1) % 600
S(n) == (n * Text) \div 100
Draw == <<Room, DrawHearts(40, 50, 3, 4), DrawRectangleRounded(Rectangle(40, 330 - S(70), 560, S(60)), 20, 6, <<28, 30, 52>>), DrawText(IF t < 300 THEN "The well is dry." ELSE "Look in the old mill.", 60, 330 - S(70) + S(18), S(20), WHITE), DrawText("Find water", 600 - S(110), 50, S(20), GOLD)>>
```

## One button
The whole game, for one finger, or one switch.

Let the choice go round by itself, and the button takes it. Slow enough to think, and the speed is a setting. Many more people can play than you had in mind.

Also: switch access, scanning, single button.

```tla
Every == 45    \* ticks for each choice
VARIABLES t, at
Way == <<"right", "down", "left", "up">>
Init == t = 0 /\ at = <<5, 5>>
Next == \E taps \in KeysPressed({"space"}) :
    LET k == Way[1 + (t \div Every)] IN IF "space" \in taps THEN t' = 0 /\ at' = <<Clamp(at[1] + Toward[k][1], 1, 16), Clamp(at[2] + Toward[k][2], 2, 9)>> ELSE t' = (t + 1) % (4 * Every) /\ UNCHANGED at
Draw == LET k == Way[1 + (t \div Every)]  p == <<at[1] * 40 - 20, at[2] * 40 - 20>> IN <<Field, DrawThing("gem", 580, 100, 4), DrawCircleV(<<p[1] + 40 * Toward[k][1], p[2] + 40 * Toward[k][2]>>, 14, GOLD), Smooth("me", 120, DrawHero(p[1], p[2] + 18, 1, "stand")), Say("space goes where the light is")>>
```

## A line round everything
What matters stands out on any ground.

Draw it once a little larger in black or white, and then itself. A switch for it helps on a phone in the sun as well.

Also: outline, high contrast, rim.

```tla
With == 1
VARIABLE x
Init == x = 200
Next == \E keys \in KeysDown({"left", "right"}) : x' = Clamp(x + 4 * Axis(keys, "left", "right"), 20, 620)
Out(name, a, b, s) == <<IF With = 1 THEN {DrawShape(name, a + 3 * d[1], b + 3 * d[2], s, WHITE) : d \in Around(<<0, 0>>)} ELSE <<>>, DrawThing(name, a, b, s)>>
Draw == <<Night, DrawSolids({Rectangle(0, 300, 640, 60)}), {DrawThing("tree", 80 * i, 262, 8) : i \in 0..8}, Out("bat", 420, 180, 5), Out("bomb", 520, 276, 5), IF With = 1 THEN {DrawHeroShape(x + 3 * d[1], 300 + 3 * d[2], 1, "stand", WHITE) : d \in Around(<<0, 0>>)} ELSE <<>>, DrawHero(x, 300, 1, "stand"), Say("walk through the wood")>>
```

## Stop whenever you like
The world waits for you, exactly as it was.

Let one key stop everything, and say what you were about when you come back. With all of the game in a few variables, nothing can go on by mistake.

Also: pause, resume, save anywhere.

```tla
VARIABLES on, x, dx
Init == on = TRUE /\ x = 100 /\ dx = 4
Next == \E taps \in KeysPressed({"p"}) :
    /\ on' = (IF "p" \in taps THEN ~on ELSE on) /\ (IF on THEN x' = x + dx /\ dx' = (IF x + dx \in 40..600 THEN dx ELSE -dx) ELSE UNCHANGED <<x, dx>>)
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(x, 300, Sign(dx), IF (x \div 12) % 2 = 0 THEN "run1" ELSE "run2"), IF on THEN <<>> ELSE <<DrawRectangle(0, 0, 640, 360, <<20, 22, 40, 190>>), DrawTextCentered("you were on your way to the mill", 320, 150, 20, WHITE), DrawTextCentered("p: go on", 320, 190, 20, GOLD)>>, Say("p stops the world")>>
```
