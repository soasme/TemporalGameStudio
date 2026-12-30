# Making it good

How to find out by the evening whether the idea is any good.

## Boxes first
Is it fun when everything is grey?

If it is, pictures will make it better. If it is not, they will only hide that for a week. Decide with boxes.

Also: greybox, blockout, whitebox, level design.

```tla
Rocks == {Rectangle(0, 320, 640, 40), Rectangle(180, 250, 90, 16), Rectangle(340, 190, 90, 16), Rectangle(490, 130, 90, 16)}
VARIABLES man, v, won
Init == man = Man(60, 280) /\ v = 0 /\ won = 0
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"space"}) :
    LET stand == OnFloor(man, Rocks)  up == IF "space" \in taps /\ stand THEN -14 ELSE Min(12, v + 1)  to == Move(man, <<5 * Axis(keys, "left", "right"), up>>, Rocks)
        done == man.x > 500 /\ man.y < 110
    IN  man' = (IF done THEN Man(60, 280) ELSE [to EXCEPT !.x = Clamp(@, 0, 616)]) /\ v' = (IF to.y = man.y + up /\ ~done THEN up ELSE 0) /\ won' = (won + One(done)) % 100
Draw == <<ClearBackground(<<60, 64, 72>>), {DrawRectangleRec(r, GRAY) : r \in Rocks}, DrawRectangle(530, 100, 20, 30, GREEN), DrawRectangleRec(man, WHITE), DrawText(won, 600, 40, 20, WHITE), Say("no art, no sound. do you try it again?")>>
```

## Turn the knobs while it runs
Numbers are found by hand, and not by thinking.

Give each number that you doubt a name on a line of its own, and it gets a slider. First double it, then halve it, and only then go in small steps.

Also: tuning, live editing, sliders, tweak.

```tla
Speed    == 5
Jump     == 13
Falling  == 1
Bounces  == 0
VARIABLES x, y, v
Init == x = 320 /\ y = 0 /\ v = 0
Next == \E keys \in KeysDown({"left", "right", "space"}) :
    LET up == IF y = 0 THEN (IF "space" \in keys THEN Jump ELSE (Abs(v) * Bounces) \div 10) ELSE v - Max(1, Falling) IN
    x' = Wrap(x + Speed * Axis(keys, "left", "right"), 0, 640) /\ y' = Clamp(y + up, 0, 280) /\ v' = up
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(x, 300 - y, 1, IF y > 0 THEN "jump" ELSE "stand"), Say("arrows and space, and the sliders")>>
```

## One feeling
Write down one word, and take out whatever is not it.

Here it is "heavy". Everything answers to that: the speed, the sound, the shake, and what is not there.

Also: theme, mood, one word, tone.

```tla
VARIABLES x, t
Init == x = 320 /\ t = 0
Next == \E keys \in KeysDown({"left", "right"}) : LET go == Axis(keys, "left", "right") IN t' = (IF go = 0 THEN 0 ELSE (t + 1) % 40) /\ x' = Clamp(x + (IF t \in 10..25 THEN 3 * go ELSE 0), 60, 580)
Draw == <<ClearBackground(<<70, 60, 64>>), DrawRectangle(0, 300, 640, 60, <<40, 34, 38>>), DrawThing("brute", x, 236 - (IF t \in 10..25 THEN EaseOut(0, 14, t - 10, 8) - EaseIn(0, 14, Max(0, t - 18), 8) ELSE 0), 11), Say("heavy")>>
Effects == IF t = 25 /\ t' = 26 THEN <<Shake(14, 260), Burst(<<x, 300>>, 16, BROWN, 160, 500)>> ELSE <<>>
Sound == IF t = 25 /\ t' = 26 THEN PlayToneEx("sine", 90, 34, 260, 90) ELSE <<>>
```

## Count the verbs
What can be done, and what can it be done to?

Make a table of deeds against things. A game is good where most squares hold something, and you have found your next idea where one is empty.

Also: verbs and nouns, interaction matrix, design.

```tla
Window == [title |-> "Count the verbs", width |-> 640, height |-> 360, tps |-> 20]
Verbs == <<"push", "burn", "throw">>
On == <<"crate", "bush", "slime">>
What == <<<<"it slides", "?", "it slides far">>, <<"it burns", "it burns", "it runs">>, <<"it breaks", "it hides", "?">>>>
VARIABLES at, tried_
Init == at = <<1, 1>> /\ tried_ = {}
Next == \E taps \in KeysPressed(DOMAIN Toward \cup {"space"}) : at' = <<Clamp(at[1] + Axis(taps, "left", "right"), 1, 3), Clamp(at[2] + Axis(taps, "up", "down"), 1, 3)>> /\ tried_' = IF "space" \in taps THEN tried_ \cup {at} ELSE tried_
Draw == <<Room, [i \in 1..3 |-> <<DrawThing(On[i], 30 + 170 * i, 70, 4), DrawText(Verbs[i], 14, 70 + 75 * i, 30, WHITE)>>], {LET w == What[c[2]][c[1]] IN <<DrawRectangleRounded(Rectangle(-46 + 170 * c[1], 52 + 75 * c[2], 152, 62), 20, 6, IF c = at THEN GOLD ELSE IF c \in tried_ THEN (IF w = "?" THEN MAROON ELSE DARKGREEN) ELSE <<80, 84, 130>>), DrawTextCentered(IF c \in tried_ THEN w ELSE "", 30 + 170 * c[1], 73 + 75 * c[2], 20, IF c = at THEN BLACK ELSE WHITE)>> : c \in Cells(3, 3)}, Say("arrows and space. a red one is an idea")>>
```

## Slowly, with all the boxes on
See what the rules see.

One key for a tenth of the speed, and one that draws what is really compared. Half of all quarrels about a hit end here.

Also: debug view, hitboxes, slow motion, frame by frame.

```tla
VARIABLES t, part, slow, boxes, y, v
Init == t = 0 /\ part = 0 /\ slow = FALSE /\ boxes = TRUE /\ y = 0 /\ v = 0
Next == \E keys \in KeysDown({"space"}), taps \in KeysPressed({"z", "x"}) :
    LET up == IF y = 0 THEN (IF "space" \in keys THEN 13 ELSE 0) ELSE v - 1  go == ~slow \/ part = 0 IN
    /\ slow' = (IF "z" \in taps THEN ~slow ELSE slow) /\ boxes' = (IF "x" \in taps THEN ~boxes ELSE boxes) /\ part' = (part + 1) % 10
    /\ IF go THEN t' = (t + 1) % 130 /\ y' = Max(0, y + up) /\ v' = (IF y + up <= 0 THEN 0 ELSE up) ELSE UNCHANGED <<t, y, v>>
Foe == Rectangle(630 - 5 * t, 274, 30, 26)
Me == Rectangle(190, 270 - y, 20, 30)
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawThing("slime", Foe.x + 15, 284, 4), DrawHero(200, 300 - y, 1, IF y > 0 THEN "jump" ELSE "stand"), IF boxes THEN <<DrawRectangleLinesEx(Foe, 2, RED), DrawRectangleLinesEx(Me, 2, IF CheckCollisionRecs(Me, Foe) THEN RED ELSE BLUE)>> ELSE <<>>, Say("z slows it, x shows the boxes, space jumps")>>
```

## This way or that?
Change over while playing, and the hands decide.

Keep both, and one key between them. Not a list of reasons but the same jump twice, one after the other. Most of the recipes here are made just so.

Also: A/B comparison, variant, playtest.

```tla
VARIABLES way, x, v
Init == way = 1 /\ x = 320 /\ v = 0
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"space"}) :
    LET go == Axis(keys, "left", "right") IN way' = (IF "space" \in taps THEN 3 - way ELSE way) /\ v' = (IF way' = 1 THEN 60 * go ELSE Approach(v, 60 * go, 4)) /\ x' = Wrap(x + v' \div 10, 0, 640)
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(x, 300, 1, IF v = 0 THEN "stand" ELSE IF (x \div 14) % 2 = 0 THEN "run1" ELSE "run2"), DrawTextCentered(<<"at once", "with weight">>[way], 320, 110, 40, WHITE), Say("space changes over. which is it?")>>
```

## A monkey at the keys
Something that plays all night, and never gets bored.

Let it press at random and look how often it dies, and where. If all the graves are in one place, it is the level and not the player.

Also: bot, automated playtest, heat map, monkey testing.

```tla
Holes == {<<150, 210>>, <<330, 370>>, <<480, 580>>}
VARIABLES x, y, v, graves, n
Init == x = 20 /\ y = 0 /\ v = 0 /\ graves = <<0, 0, 0>> /\ n = 0
Over(a) == \E h \in Holes : a \in h[1]..h[2]
Next == \E luck \in 1..14 :
    LET up == IF y = 0 THEN (IF luck = 1 THEN 11 ELSE 0) ELSE v - 1  dead == y = 0 /\ Over(x) /\ v <= 0  end == x > 630
        g == IF x < 280 THEN 1 ELSE IF x < 430 THEN 2 ELSE 3
    IN  IF dead \/ end THEN x' = 20 /\ y' = 0 /\ v' = 0 /\ n' = (n + 1) % 1000 /\ graves' = (IF dead THEN [graves EXCEPT ![g] = Min(@ + 1, 99)] ELSE graves)
        ELSE x' = x + 5 /\ y' = Max(0, y + up) /\ v' = (IF y + up <= 0 THEN 0 ELSE up) /\ UNCHANGED <<n, graves>>
Draw == <<Night, DrawRectangle(0, 300, 640, 60, <<84, 90, 130>>), {DrawRectangle(h[1], 300, h[2] - h[1], 60, <<16, 16, 34>>) : h \in Holes}, DrawHero(x, 300 - y, 1, IF y > 0 THEN "jump" ELSE "run1"), [i \in 1..3 |-> <<DrawThing("skull", <<180, 350, 530>>[i], 150, 4), DrawTextCentered(graves[i], <<180, 350, 530>>[i], 180, 30, WHITE)>>], DrawText(<<"tries", n>>, 12, 40, 20, GRAY), Say("nobody is playing. look where it dies")>>
```

## Ask, do not hope
Can the player get stuck? There is an answer to that.

Say what must never happen, and the checker plays every game there is. The switch puts the mistake back, and it finds the way to it, press by press.

Also: softlock, model checking, proof, invariant.

```tla
Window == [title |-> "Ask, do not hope", width |-> 640, height |-> 360, tps |-> 20]
With == 1
VARIABLES keys_, doors, at
\* One key opens either door. Behind the first is another key. Behind the second is the gem.
Init == keys_ = 1 /\ doors = {} /\ at = 1
Next == \E taps \in KeysPressed({"left", "right", "space"}) :
    LET open == "space" \in taps /\ keys_ > 0 /\ at \notin doors /\ (With = 0 \/ at = 1 \/ 1 \in doors) IN
    /\ at' = Clamp(at + Axis(taps, "left", "right"), 1, 2)
    /\ IF open THEN doors' = doors \cup {at} /\ keys_' = keys_ - 1 + One(at = 1) ELSE UNCHANGED <<doors, keys_>>
Draw == <<Room, DrawSolids({Rectangle(0, 300, 640, 60)}), {<<DrawThing("door", 100 + 220 * i, 240, 14), IF i \in doors THEN <<DrawRectangle(66 + 220 * i, 180, 68, 120, <<20, 20, 40>>), DrawThing(<<"key", "gem">>[i], 100 + 220 * i, 240, 5)>> ELSE <<>>>> : i \in 1..2}, DrawHero(40 + 220 * at, 300, 1, "stand"), [i \in 1..keys_ |-> DrawThing("key", 30 + 50 * i, 60, 4)], Say(IF doors = {1, 2} THEN "all is open" ELSE IF keys_ = 0 THEN "and now you are stuck" ELSE "left, right, space")>>
NeverStuck == ~(keys_ = 0 /\ doors # {1, 2})
```

## A race with yourself
The last run goes along, pale.

Write down where he was at each tick, and draw that beside him. For you it is the best way to feel a change of numbers, and for players it is a reason to run again.

Also: race your ghost, ghost, replay, recording, time trial.

```tla
VARIABLES x, v, run, last
Init == x = 40 /\ v = 0 /\ run = <<>> /\ last = <<>>
Next == \E keys \in KeysDown({"right", "left"}) :
    LET w == IF v = 0 /\ x < 45 /\ "right" \notin keys THEN 0 ELSE Clamp(v + (IF "right" \in keys THEN 1 ELSE -1), 0, 40) IN
    IF x >= 600 \/ Len(run) > 600 THEN x' = 40 /\ v' = 0 /\ run' = <<>> /\ last' = (IF last = <<>> \/ Len(run) < Len(last) THEN run ELSE last)
    ELSE x' = x + w \div 5 /\ v' = w /\ run' = (IF x' = 40 THEN <<>> ELSE Append(run, x')) /\ UNCHANGED last
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawThing("flag", 610, 270, 8), IF last = <<>> THEN <<>> ELSE DrawHeroShape(IF run = <<>> THEN 40 ELSE last[Min(Len(run), Len(last))], 300, 1, "run1", <<255, 255, 255, 130>>), DrawHero(x, 300, 1, IF v = 0 THEN "stand" ELSE IF (x \div 14) % 2 = 0 THEN "run1" ELSE "run2"), DrawText(<<"best", Len(last)>>, 12, 40, 20, DARKBLUE), Say("hold right")>>
```

## Everything in a table
A new foe is a new line, and not a new rule.

Put into data what differs, and into rules what is the same. Then ten of them cost an afternoon, and the strange ones are found by mistyping.

Also: data-driven, parameters, stats table, enemies.

```tla
Kinds == [ slime |-> [speed |-> 1, hop |-> 8, life |-> 2, size |-> 4], bat |-> [speed |-> 3, hop |-> 60, life |-> 1, size |-> 3], brute |-> [speed |-> 1, hop |-> 0, life |-> 5, size |-> 7], ghost |-> [speed |-> 2, hop |-> 30, life |-> 1, size |-> 4] ]
VARIABLES foes, t
Init == foes = <<>> /\ t = 0
Names == <<"slime", "bat", "brute", "ghost">>
Next == \E taps \in KeysPressed({"1", "2", "3", "4"}) :
    LET new == {i \in 1..4 : ToString(i) \in taps}  walk == SelectSeq([i \in DOMAIN foes |-> [foes[i] EXCEPT !.x = @ - Kinds[foes[i].kind].speed]], LAMBDA f : f.x > -30) IN
    t' = (t + 1) % 3600 /\ foes' = IF new = {} \/ Len(walk) > 12 THEN walk ELSE Append(walk, [kind |-> Names[CHOOSE i \in new : TRUE], x |-> 660])
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), [i \in DOMAIN foes |-> LET f == foes[i]  k == Kinds[f.kind] IN <<DrawThing(f.kind, f.x, 300 - 5 * k.size - Abs((k.hop * Sin(3 * f.x)) \div 1000), k.size), DrawHearts(f.x - 9 * k.life, 306, k.life, k.life)>>], Say("1, 2, 3, 4 send one")>>
```

## The happy accident
It was a mistake, and it is the best thing in the game.

Here you jump again off whatever you hit, because somebody forgot a rule. Before you repair a thing, play with it for a minute.

Also: emergent, bug as feature, bounce.

```tla
VARIABLES man, v, foes, hops
Floor == {Rectangle(0, 320, 640, 40)}
Init == man = Man(60, 280) /\ v = 0 /\ foes = {<<160, 230>>, <<270, 200>>, <<380, 170>>, <<490, 140>>, <<590, 110>>} /\ hops = 0
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"space"}) :
    LET stand == OnFloor(man, Floor)  hit == {f \in foes : v > 0 /\ CheckCollisionRecs(man, Rectangle(f[1] - 22, f[2] - 14, 44, 28))}
        up == IF hit # {} THEN -12 ELSE IF "space" \in taps /\ stand THEN -15 ELSE Min(12, v + 1)  to == Move(man, <<4 * Axis(keys, "left", "right"), up>>, Floor)
    IN  man' = [to EXCEPT !.x = Clamp(@, 0, 616)] /\ v' = (IF to.y = man.y + up THEN up ELSE 0) /\ hops' = (IF stand THEN 0 ELSE hops + One(hit # {})) /\ UNCHANGED foes
Draw == <<Night, DrawSolids(Floor), {DrawThing("bat", f[1], f[2], 4) : f \in foes}, DrawMan(man, 1, v), IF hops > 1 THEN DrawText(<<hops, "!">>, man.x, man.y - 34, 30, GOLD) ELSE <<>>, Say("nobody planned that you can walk on bats")>>
Sound == IF hops' > hops THEN PlayTone(MidiNote(66 + 3 * Min(10, hops')), 90) ELSE <<>>
```

## Throw it away
The second one takes an hour, and it is better.

A prototype is a question. When it has answered, begin again with what you know, and with less. So let us end with nothing: a dot, a line, and a rule of yours.

Also: start over, minimal, empty project.

```tla
VARIABLES dot, line
Init == dot = <<320, 180>> /\ line = <<>>
Next == \E keys \in KeysDown({"left", "right", "up", "down"}) :
    LET to == <<Wrap(dot[1] + 4 * Axis(keys, "left", "right"), 0, 640), Wrap(dot[2] + 4 * Axis(keys, "up", "down"), 0, 360)>> IN
    dot' = to /\ line' = IF to = dot THEN line ELSE Append(IF Len(line) > 90 THEN Tail(line) ELSE line, dot)
Draw == <<ClearBackground(RAYWHITE), [i \in DOMAIN line |-> DrawCircle(line[i][1], line[i][2], 2 + i \div 20, <<200, 200, 220>>)], DrawCircleV(dot, 10, BLACK), Say("what happens when it meets its own line? you say.")>>
```
