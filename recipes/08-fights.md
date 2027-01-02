# Fair fights

Nobody remembers the numbers of a fight. Everybody remembers whether it was fair.

## He says what he will do
When you are hit, you know what you should have done.

A pose, a colour and a sound for each attack, held for half a second, and then a quick blow. Always the same for the same attack: a sign that lies is worse than none.

Also: telegraph, telegraphed danger, attack warning, wind-up.

```tla
With == 1
Warn == 32
VARIABLES t, y, v, hits
Init == t = 0 /\ y = 0 /\ v = 0 /\ hits = 0
Next == \E taps \in KeysPressed({"space"}) :
    LET up == IF y = 0 THEN (IF "space" \in taps THEN 14 ELSE 0) ELSE v - 1  now == (t + 1) % 130
    IN  t' = now /\ y' = Max(0, y + up) /\ v' = (IF y + up <= 0 THEN 0 ELSE up) /\ hits' = IF now = 70 + Warn /\ y < 30 THEN hits + 1 ELSE hits
Draw == LET warns == t \in 70..(69 + Warn)  hits_ == t \in (70 + Warn)..(80 + Warn) IN
    <<Room, DrawSolids({Rectangle(0, 300, 640, 60)}), IF warns /\ With = 1 THEN <<DrawShape("brute", 430, 264, -6, <<255, 210, 110>>), DrawRectangle(170, 292, 230, 8, <<255, 90, 70, 60 + 5 * (t - 70)>>)>> ELSE DrawThing("brute", 430, 264, -6),
      IF hits_ THEN DrawRectangle(170, 276, 240, 24, ORANGE) ELSE <<>>, DrawHero(240, 300 - y, 1, IF hits_ /\ y < 30 THEN "hurt" ELSE IF y > 0 THEN "jump" ELSE "stand"), Say("jump over the fire. hit " \o ToString(hits) \o " times")>>
```

## The first shot goes by
An ambush should make you jump, and not kill you.

Let the first shot at somebody who did not know miss, close by and where it can be seen. Then he knows, and it is a fight.

Also: bullet miss, enemy accuracy, warning shot.

```tla
With == 1
VARIABLES t, y, hurt
Init == t = 0 /\ y = 200 /\ hurt = 0
Aim(n) == IF n = 0 /\ With = 1 THEN 60 ELSE 0       \* pixels off
Next == \E keys \in KeysDown({"up", "down"}) :
    LET x == 560 - 9 * (t % 80)  at == 200 - Aim(t \div 80)
    IN  t' = (t + 1) % 400 /\ y' = Clamp(y + 4 * Axis(keys, "up", "down"), 60, 330) /\ hurt' = IF Abs(x - 100) < 9 /\ Abs(at - y) < 24 THEN 20 ELSE Max(0, hurt - 1)
Draw == <<Room, DrawThing("turret", 590, 200, -5), LET x == 560 - 9 * (t % 80) IN IF x > -40 THEN <<DrawRectangleGradientH(x, 197 - Aim(t \div 80), 70, 6, YELLOW, <<255, 230, 100, 0>>), DrawCircle(x, 200 - Aim(t \div 80), 7, YELLOW)>> ELSE <<>>, DrawHero(100, y + 18, 1, IF hurt > 0 THEN "hurt" ELSE "stand"), Say("up and down. shot number " \o ToString(1 + (t \div 80)))>>
```

## The last drop is a large one
You get away with almost nothing left, more often than chance would have it.

Let the end of the bar hold more life than it shows. Here the last sixth of it is a third of the life. Leave it out where people play against each other.

Also: hidden health, last hit points, close call.

```tla
With == 1
VARIABLES life, hits      \* life is what is true, out of 120
Init == life = 120 /\ hits = 0
Next == \E taps \in KeysPressed({"space"}) :
    IF "space" \in taps THEN (IF life = 0 THEN life' = 120 /\ hits' = 0 ELSE life' = Max(0, life - 10) /\ hits' = hits + 1) ELSE UNCHANGED <<life, hits>>
Shown == IF With = 0 THEN life ELSE IF life <= 40 THEN life \div 2 ELSE 20 + ((life - 40) * 100) \div 80
Draw == <<Room, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(320, 300, 1, IF life = 0 THEN "hurt" ELSE "stand"), DrawText("what you see", 120, 80, 20, WHITE), DrawBar(120, 106, 400, 20, Shown, 120, IF Shown < 30 THEN RED ELSE LIME), DrawText("what is so", 120, 150, 20, GRAY), DrawBar(120, 176, 400, 8, life, 120, GRAY), Say("space takes ten. so far " \o ToString(hits) \o " hits")>>
AlwaysAliveTogether == (Shown = 0) = (life = 0)
```

## They take turns
Ten of them stand round you, and two attack.

Hand out tokens. Who has none circles, and waits for one. Fewer tokens when the hero is weak, and nobody ever notices. The checker knows that there are never more.

Also: attack tokens, kung fu circle, crowd.

```tla
With == 1
Tokens == 2
VARIABLES foes, t
Init == foes = [i \in 1..6 |-> 0] /\ t = 0      \* 0 waits, else the ticks of an attack
Busy == {i \in DOMAIN foes : foes[i] > 0}
Next == \E i \in DOMAIN foes :
    LET go == t % 15 = 0 /\ foes[i] = 0 /\ (With = 0 \/ Cardinality(Busy) < Tokens)
    IN  t' = (t + 1) % 360 /\ foes' = [j \in DOMAIN foes |-> IF j = i /\ go THEN 60 ELSE Max(0, foes[j] - 1)]
Draw == <<Field, DrawHero(320, 220, 1, "stand"), [i \in DOMAIN foes |-> LET f == foes[i]  near == IF f = 0 THEN 140 ELSE 140 - (Sin(3 * (60 - f)) * 100) \div 1000  p == Polar(<<320, 200>>, 60 * i + t, near) IN DrawThing(IF f > 0 THEN "brute" ELSE "slime", p[1], p[2], 4)], Say("two at a time")>>
NeverTooMany == Cardinality(Busy) <= Tokens
```

## Nobody shoots from outside
Whatever hits you, you could have seen.

Who is not in the picture holds his fire, and an arrow at the rim says where he is.

Also: off-screen enemies, fairness, indicator.

```tla
With == 1
VARIABLES x, shots, t
Foes == {-300, 260, 900}
Init == x = 0 /\ shots = {} /\ t = 0
Seen(f) == Abs(f - x) < 310
Next == \E keys \in KeysDown({"left", "right"}) :
    /\ x' = Clamp(x + 5 * Axis(keys, "left", "right"), -320, 920) /\ t' = (t + 1) % 60
    /\ shots' = {[s EXCEPT !.x = @ + 6 * s.d] : s \in {s \in shots : Abs(s.x - x) < 700}} \cup (IF t = 0 THEN {[x |-> f, d |-> IF f > x THEN -1 ELSE 1] : f \in {f \in Foes : With = 0 \/ Seen(f)}} ELSE {})
Draw == <<Room, Mode2D(Camera2D(<<320, 0>>, <<x, 0>>, 0, 100), <<DrawSolids({Rectangle(-700, 300, 2000, 60)}), {DrawThing("turret", f, 282, IF f > x THEN -4 ELSE 4) : f \in Foes}, {DrawCircle(s.x, 272, 6, YELLOW) : s \in shots}, DrawHero(x, 300, 1, "stand")>>),
          {IF Seen(f) THEN <<>> ELSE DrawPoly(<<IF f > x THEN 620 ELSE 20, 180>>, 3, 14, IF f > x THEN 0 ELSE 180, RED) : f \in Foes}, Say("go left and right")>>
```

## A little help with the aim
Your shots go where you meant them to go.

If a shot is only a few degrees off, turn it towards the one it nearly hit. Do it for sticks and thumbs, say so, and let it be turned off.

Also: aim assist, sticky aim, auto aim.

```tla
With == 1
Cone == 14     \* degrees
Foes == {<<520, 80>>, <<560, 190>>, <<500, 300>>}
Me == <<80, 200>>
VARIABLES way, shot, t
Init == way = 0 /\ shot = 0 /\ t = 99
Bearing(f) == CHOOSE a \in -60..60 : \A b \in -60..60 : Distance(Polar(Me, a, Distance(Me, f)), f) <= Distance(Polar(Me, b, Distance(Me, f)), f)
Where == [f \in Foes |-> Bearing(f)]
Next == \E keys \in KeysDown({"up", "down"}), taps \in KeysPressed({"space"}) :
    LET near == {f \in Foes : Abs(Where[f] - way) <= Cone}
        best == {f \in near : \A g \in near : Abs(Where[f] - way) <= Abs(Where[g] - way)}
    IN  /\ way' = Clamp(way + Axis(keys, "up", "down"), -50, 50)
        /\ IF "space" \in taps THEN t' = 0 /\ shot' = (IF With = 1 /\ best # {} THEN Where[CHOOSE f \in best : TRUE] ELSE way) ELSE t' = Min(99, t + 1) /\ UNCHANGED shot
Draw == <<Room, {DrawThing("ghost", f[1], f[2], 4) : f \in Foes}, DrawThing("turret", Me[1], Me[2], 5), DrawLineEx(Me, Polar(Me, way, 120), 1, WHITE), IF t < 60 THEN DrawCircleV(Polar(Me, shot, 40 + 10 * t), 7, YELLOW) ELSE <<>>, Say("aim roughly with up and down, and press space")>>
```

## The fist finds him
When you strike, you slide the last step.

Choose whoever is nearest in the direction of the stick, and go to him during the start of the blow. A step and a half, and never over an edge.

Also: attack magnetism, lunge, soft lock.

```tla
With == 1
Reach == 110
VARIABLES x, t, side, foes
Init == x = 160 /\ t = 0 /\ side = 1 /\ foes = {60, 300, 520}
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"space"}) :
    LET go   == Axis(keys, "left", "right")  s == IF go = 0 THEN side ELSE go
        near == {f \in foes : (f - x) * s > 0 /\ Abs(f - x) < Reach}
        goal == IF near = {} THEN x ELSE (CHOOSE f \in near : \A g \in near : Abs(f - x) <= Abs(g - x)) - 34 * s
    IN  /\ side' = s /\ t' = (IF t = 0 THEN 16 * One("space" \in taps) ELSE t - 1) /\ UNCHANGED foes
        /\ x' = IF t > 8 THEN (IF With = 1 THEN Approach(x, goal, 12) ELSE x) ELSE Clamp(x + 4 * go, 20, 620)
Draw == <<Room, DrawSolids({Rectangle(0, 300, 640, 60)}), {IF t \in 4..8 /\ Abs(f - x) < 50 THEN DrawShape("slime", f, 280, 5, WHITE) ELSE DrawThing("slime", f, 280, 5) : f \in foes}, DrawHero(x, 300, side, IF t > 0 THEN "run1" ELSE "stand"), IF t \in 1..9 THEN DrawThing("sword", x + 30 * side, 276, 4 * side) ELSE <<>>, Say("strike from a little too far away")>>
```

## Chance as people feel it
Nine out of ten should feel like nine out of ten.

True dice miss twice running far more often than anybody believes. Let each miss make the next hit more likely, or draw from a bag. Never hide the odds where there is money in it.

Also: pseudo-random, pity, bad luck protection, critical.

```tla
With == 1
Odds == 70     \* percent, as it is shown
VARIABLES past, bonus
Init == past = <<>> /\ bonus = 0
Next == \E taps \in KeysPressed({"space"}), roll \in {10 * i - 5 : i \in 1..10} :
    IF "space" \notin taps THEN UNCHANGED <<past, bonus>>
    ELSE LET hit == roll < Odds + With * bonus IN past' = Append(IF Len(past) = 24 THEN Tail(past) ELSE past, hit) /\ bonus' = IF hit THEN 0 ELSE bonus + 20
Draw == <<Room, DrawTextCentered(ToString(Odds) \o " percent", 320, 60, 40, WHITE), [i \in DOMAIN past |-> DrawRectangleRounded(Rectangle(62 + 44 * ((i - 1) % 12), 150 + 60 * ((i - 1) \div 12), 36, 44), 20, 4, IF past[i] THEN LIME ELSE RED)], Say("space: how many reds in a row?")>>
NeverThreeMisses == \A i \in 1..(Len(past) - 2) : past[i] \/ past[i + 1] \/ past[i + 2]
Small == Len(past) < 6
```

## It eases off
The game gives way a little when you struggle, and you do not see it.

Look at the last few fights, and change what drops or how well they aim, by a fifth at most and never in the middle of one. If it can be seen, it will be used.

Also: dynamic difficulty, adaptive difficulty.

```tla
With == 1
VARIABLES hard, falls, t, x
Init == hard = 5 /\ falls = 0 /\ t = 0 /\ x = 320
Rock(i) == <<(Scatter(i + 13 * (t \div 90)) * 6) + 20, (t % 90) * 4 - 20 * i>>
Next == \E keys \in KeysDown({"left", "right"}) :
    LET hit == \E i \in 1..hard : Abs(Rock(i)[1] - x) < 24 /\ Rock(i)[2] \in 270..300
    IN  x' = Clamp(x + 5 * Axis(keys, "left", "right"), 20, 620) /\ t' = (t + 1) % 9000 /\ falls' = (IF t % 90 = 89 THEN 0 ELSE IF hit THEN 1 ELSE falls)
        /\ hard' = IF t % 90 = 89 /\ With = 1 THEN Clamp(hard + (IF falls > 0 THEN -1 ELSE 1), 2, 9) ELSE hard
Draw == <<Room, DrawSolids({Rectangle(0, 300, 640, 60)}), {DrawThing("bomb", Rock(i)[1], Rock(i)[2], 3) : i \in 1..hard}, DrawHero(x, 300, 1, IF falls > 0 THEN "hurt" ELSE "stand"), Say("get out of the way. now " \o ToString(hard) \o " at a time")>>
AlwaysWithinReason == hard \in 2..9
```

## The brave move heals
Who goes near gets something for it.

Put life, bullets or time behind the dangerous thing: a blow from close by, a dodge at the last moment. And leave a slow, safe way for those who need it.

Also: risk and reward, rally, lifesteal.

```tla
VARIABLES x, life, t
Init == x = 100 /\ life = 40 /\ t = 0
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"space"}) :
    LET near == x > 380  bites == near /\ (t + 1) % 90 = 0
    IN  /\ x' = Clamp(x + 5 * Axis(keys, "left", "right"), 20, 430) /\ t' = (t + 1) % 90
        /\ life' = Clamp(life - (IF bites THEN 25 ELSE 0) + (IF "space" \in taps /\ near THEN 6 ELSE 0), 0, 100)
Draw == <<Room, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawRectangle(380, 300, 90, 8, IF t > 60 THEN RED ELSE GOLD), DrawThing("brute", 500 - (IF t < 8 THEN 30 ELSE 0), 264, -6), DrawHero(x, 300, 1, IF life = 0 THEN "hurt" ELSE "stand"), DrawBar(12, 44, 200, 12, life, 100, RED), Say("strike from the gold line, and step back when it is red")>>
Effects == IF life' > life THEN Burst(<<x, 260>>, 5, RED, 100, 300) ELSE <<>>
```

## Each asks another question
A foe is a job: one chases, one blocks, one shoots.

Give them one each, and mix them. Four that differ are more than twenty that are alike. If two have the same answer, take one out.

Also: enemy archetypes, chase, ambush, flee, AI.

```tla
Window == [title |-> "Each asks another question", width |-> 640, height |-> 360, tps |-> 30]
VARIABLES me, slime, bat, ghost, t
Init == me = <<320, 280>> /\ slime = <<60, 80>> /\ bat = <<600, 80>> /\ ghost = <<600, 300>> /\ t = 0
Next == \E keys \in KeysDown({"left", "right", "up", "down"}) :
    LET to == <<Clamp(me[1] + 6 * Axis(keys, "left", "right"), 20, 620), Clamp(me[2] + 6 * Axis(keys, "up", "down"), 60, 340)>>
    IN  /\ me' = to /\ t' = (t + 1) % 360
        /\ slime' = StepTo(slime, me, 3)                                                       \* always comes nearer
        /\ bat' = StepTo(bat, <<2 * to[1] - me[1] + 14 * (to[1] - me[1]), to[2] + 15 * (to[2] - me[2])>>, 4)     \* goes where you will be
        /\ ghost' = IF Distance(ghost, me) < 170 THEN StepTo(ghost, <<2 * ghost[1] - me[1], 2 * ghost[2] - me[2]>>, 3) ELSE StepTo(ghost, me, 2)     \* keeps its distance
Draw == <<Field, DrawHero(me[1], me[2] + 18, 1, "stand"), DrawThing("slime", slime[1], slime[2], 3), DrawThing("bat", bat[1], bat[2], 4), DrawCircleLines(ghost[1], ghost[2], 60, <<255, 255, 255, 90>>), DrawThing("ghost", ghost[1], ghost[2], 3), Say("one follows, one cuts you off, one keeps away")>>
```

## A race that stays close
Who is behind is a little faster.

Five percent, and not more, and none at all near the end. It is found out when a great lead is gone at once.

Also: rubber banding, catch-up, racing.

```tla
With == 1
VARIABLES me, he, t
Init == me = 0 /\ he = 0 /\ t = 0
Next == \E keys \in KeysDown({"right"}) :
    LET gap == me - he  help == IF With = 0 \/ me > 5000 THEN 0 ELSE Clamp(gap \div 100, -5, 5)
    IN  IF me >= 6000 \/ he >= 6000 THEN me' = 0 /\ he' = 0 /\ t' = 0
        ELSE me' = me + (IF "right" \in keys THEN 17 ELSE 4) /\ he' = he + 11 + help + ((t \div 20) % 2) /\ t' = (t + 1) % 400
Draw == <<ClearBackground(<<70, 74, 90>>), {DrawRectangle(100 * i, 200, 50, 4, WHITE) : i \in 0..6}, DrawRectangle(600, 100, 10, 200, WHITE), DrawThing("car", me \div 10, 250, 5), DrawShape("car", he \div 10, 150, 5, SKYBLUE), Say("hold right, and let go, and look at him")>>
```

## Parry
Raise the shield at the last moment, and the blow is his.

Holding it up keeps you safe. Raising it within six ticks of the blow does more. That is two games in one button.

Also: deflect, perfect block, counter.

```tla
Perfect == 6
VARIABLES t, up, said, open
Init == t = 0 /\ up = 0 /\ said = "" /\ open = 0
Next == \E keys \in KeysDown({"space"}) :
    LET now == (t + 1) % 90  held == IF "space" \in keys THEN Min(99, up + 1) ELSE 0
    IN  /\ up' = held /\ t' = (IF open > 0 THEN 0 ELSE now) /\ said' = (IF now = 60 THEN (IF held = 0 THEN "hit" ELSE IF held <= Perfect THEN "PARRY" ELSE "blocked") ELSE said)
        /\ open' = IF now = 60 /\ held \in 1..Perfect THEN 70 ELSE Max(0, open - 1)
Draw == <<Room, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(260, 300, 1, "stand"), IF up > 0 THEN DrawThing("shield", 296, 276, 5) ELSE <<>>, IF t \in 30..59 THEN DrawShape("brute", 400, 264, -6, <<255, 220 - 4 * (t - 30), 120>>) ELSE DrawThing("brute", IF t \in 60..70 THEN 360 ELSE 400, IF open > 0 THEN 280 ELSE 264, -6), DrawTextCentered(said, 330, 120, 40, IF said = "PARRY" THEN GOLD ELSE IF said = "hit" THEN RED ELSE WHITE), Say("raise the shield with space just before the blow")>>
Effects == IF open' = 70 THEN <<Burst(<<310, 270>>, 30, WHITE, 400, 300), Flash(<<255, 255, 255, 60>>, 120)>> ELSE <<>>
Sound == IF t' = 60 \/ open' = 70 THEN (IF open' = 70 THEN PlayToneEx("sine", 1800, 2600, 300, 60) ELSE PlayToneEx("noise", 500, 90, 140, 60)) ELSE <<>>
```

## Roll through it
For a third of a second you are not there.

A dodge moves you, and for part of it nothing can hit you. The rest of it is the price.

Also: dodge roll, invincibility, evade.

```tla
Safe == 12     \* ticks out of 24
VARIABLES x, roll, t, hits
Init == x = 160 /\ roll = 0 /\ t = 0 /\ hits = 0
Wave == 640 - 7 * t
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"space"}) :
    LET now == IF roll > 0 THEN roll - 1 ELSE IF "space" \in taps THEN 24 ELSE 0
    IN  roll' = now /\ t' = (t + 1) % 100 /\ x' = Clamp(x + (IF now > 0 THEN 7 ELSE 3 * Axis(keys, "left", "right")), 20, 500)
        /\ hits' = IF Abs(Wave - x) < 4 /\ roll <= 24 - Safe THEN hits + 1 ELSE hits
Draw == <<Room, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawRectangleGradientH(Wave, 220, 40, 80, ORANGE, <<255, 160, 60, 0>>), IF roll > 0 THEN DrawPoly(<<x, 282>>, 7, 18, 15 * roll, IF roll > 24 - Safe THEN SKYBLUE ELSE GRAY) ELSE DrawHero(x, 300, 1, "stand"), Say("roll through the fire with space. burnt " \o ToString(hits) \o " times")>>
```

## Until he staggers
A strong foe does not mind a blow, but he minds five.

A second bar that every blow fills, and that empties by itself. When it is full, he is open for a while. Then small blows matter too.

Also: stagger bar, posture, poise, guard break.

```tla
Most == 100
VARIABLES poise, down, hp
Init == poise = 0 /\ down = 0 /\ hp = 60
Next == \E taps \in KeysPressed({"space"}) :
    LET hit == "space" \in taps  now == IF hit THEN poise + 24 ELSE poise - One(poise > 0)
    IN  /\ down' = (IF down > 0 THEN down - 1 ELSE IF now >= Most THEN 100 ELSE 0) /\ poise' = (IF down > 0 \/ now >= Most THEN 0 ELSE now)
        /\ hp' = IF hp <= 0 THEN 60 ELSE IF hit THEN hp - (IF down > 0 THEN 6 ELSE 1) ELSE hp
Draw == <<Room, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(250, 300, 1, "stand"), IF down > 0 THEN DrawRectanglePro(Rectangle(370, 290, 70, 50), <<35, 25>>, 10, MAROON) ELSE DrawThing("brute", 370, 264, -6), DrawBar(300, 180, 140, 10, hp, 60, RED), DrawBar(300, 198, 140, 5, poise, Most, GOLD), Say(IF down > 0 THEN "now!" ELSE "press space, quickly")>>
```

## Get behind him
The shield is in front, and so you have to move.

Where a blow comes from decides whether it counts. It turns a thing that is hit into a thing that is walked round.

Also: backstab, flank, facing.

```tla
VARIABLES me, foe, way, hit
Init == me = <<200, 200>> /\ foe = <<360, 200>> /\ way = 180 /\ hit = 0
Next == \E keys \in KeysDown({"left", "right", "up", "down"}), taps \in KeysPressed({"space"}) :
    LET left == Distance(Polar(foe, way - 5, 60), me)  right == Distance(Polar(foe, way + 5, 60), me)
        open == Distance(Polar(foe, way, 60), me) > 105
    IN  /\ me' = <<Clamp(me[1] + 5 * Axis(keys, "left", "right"), 20, 620), Clamp(me[2] + 5 * Axis(keys, "up", "down"), 60, 340)>>
        /\ way' = (way + (IF left < right THEN 359 ELSE IF left > right THEN 1 ELSE 0)) % 360 /\ UNCHANGED foe
        /\ hit' = IF "space" \in taps /\ Distance(me, foe) < 80 THEN (IF open THEN 20 ELSE -20) ELSE hit - Sign(hit)
Draw == <<Field, IF hit > 0 THEN DrawShape("brute", foe[1], foe[2], 5, WHITE) ELSE DrawThing("brute", foe[1], foe[2], 5), DrawRing(foe, 42, 52, way - 50, way + 50, 20, IF hit < 0 THEN WHITE ELSE BLUE), DrawHero(me[1], me[2] + 18, 1, "stand"), Say("space from behind. he turns slowly")>>
Sound == IF hit' = 20 THEN PlayToneEx("noise", 700, 100, 150, 70) ELSE IF hit' = -20 THEN PlayToneEx("sine", 1600, 1500, 120, 50) ELSE <<>>
```

## A boss in three acts
With less life he learns something new.

At two thirds and at one third, stop, roar, and go on differently. The moment between is a rest, and a sign that you are winning.

Also: boss phases, health bar segments.

```tla
VARIABLES hp, roar, t
Init == hp = 60 /\ roar = 0 /\ t = 0
Act(h) == IF h > 40 THEN 1 ELSE IF h > 20 THEN 2 ELSE 3
Next == \E taps \in KeysPressed({"space"}) :
    LET now == IF roar = 0 /\ "space" \in taps THEN hp - 2 ELSE hp
    IN  hp' = (IF now <= 0 THEN 60 ELSE now) /\ roar' = (IF now > 0 /\ Act(now) # Act(hp) THEN 60 ELSE Max(0, roar - 1)) /\ t' = (t + 1) % 360
Draw == LET a == Act(hp) IN <<Night, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawThing("brute", 420 + (IF roar > 0 THEN (roar % 3) * 3 ELSE (Sin(t * a * 2) * 30 * a) \div 1000), 244, -7 - a),
      IF roar = 0 THEN {DrawCircle(400 - ((t * 5 + 120 * i) % 420), 280 - (IF a = 1 THEN 0 ELSE (Abs(Sin(t * 6 + 90 * i)) * 70) \div 1000), 8, <<YELLOW, ORANGE, RED>>[a]) : i \in 1..a} ELSE <<>>, DrawHero(120, 300, 1, "stand"), DrawBar(120, 44, 400, 12, hp, 60, <<LIME, ORANGE, RED>>[a]), {DrawRectangle(120 + (400 * i) \div 3, 42, 3, 16, BLACK) : i \in 1..2}, Say("space strikes")>>
Effects == IF roar' = 60 THEN <<Shake(12, 700)>> ELSE <<>>
Sound == IF roar' = 60 THEN PlayToneEx("noise", 300, 60, 900, 90) ELSE IF hp' < hp THEN PlayToneEx("square", 300, 200, 50, 30) ELSE <<>>
```

## A pattern of shots
A flower that opens, with a way through it.

Shots are angles that turn. All of them are worked out from the clock, so a hundred cost no state at all, and the checker can say whether there is a way.

Also: bullet hell, danmaku, spiral.

```tla
Arms == 5
VARIABLES me, t, hits
Init == me = <<320, 320>> /\ t = 0 /\ hits = 0
Shot(i, a) == Polar(<<320, 130>>, (360 * a) \div Arms + 11 * ((t \div 12) - i), 12 * i + (t % 12))
Next == \E keys \in KeysDown({"left", "right", "up", "down"}) :
    /\ t' = (t + 1) % 4320 /\ me' = <<Clamp(me[1] + 3 * Axis(keys, "left", "right"), 10, 630), Clamp(me[2] + 3 * Axis(keys, "up", "down"), 40, 350)>>
    /\ hits' = IF \E i \in 1..24, a \in 1..Arms : Abs(Shot(i, a)[1] - me[1]) < 5 /\ Abs(Shot(i, a)[2] - me[2]) < 5 THEN 30 ELSE Max(0, hits - 1)
Draw == <<Space, DrawThing("brute", 320, 130, 4), {DrawCircleV(Shot(i, a), 6, IF a % 2 = 0 THEN PINK ELSE SKYBLUE) : i \in 1..24, a \in 1..Arms}, DrawThing("ship", me[1], me[2], 2), DrawCircleV(me, 3, IF hits > 0 THEN RED ELSE WHITE), Say("only the dot can be hit")>>
```

## A shot that follows
It turns towards you, but not as quickly as you do.

Limit how far it can turn in a tick. That one number is the whole duel: run straight and it has you, turn hard and it goes by.

Also: homing missile, seeker.

```tla
Turn == 3      \* degrees a tick
VARIABLES me, at, way
Init == me = <<320, 300>> /\ at = <<40, 60>> /\ way = 0
Next == \E keys \in KeysDown({"left", "right", "up", "down"}) :
    LET a == Distance(Polar(at, way - 5, 50), me)  b == Distance(Polar(at, way + 5, 50), me)
        to == Polar(at, way, 6)
    IN  /\ me' = <<Clamp(me[1] + 5 * Axis(keys, "left", "right"), 20, 620), Clamp(me[2] + 5 * Axis(keys, "up", "down"), 50, 340)>>
        /\ way' = (way + (IF a < b THEN 360 - Turn ELSE Turn)) % 360 /\ at' = IF Distance(to, me) < 16 \/ to[1] \notin -100..740 \/ to[2] \notin -100..460 THEN <<40, 60>> ELSE to
Draw == <<Space, DrawThing("ship", me[1], me[2], 3), DrawRectanglePro(Rectangle(at[1], at[2], 26, 10), <<13, 5>>, way, RED), DrawCircleV(Polar(at, way + 180, 16), 5, ORANGE), Say("lead it past you")>>
Effects == IF at' = <<40, 60>> /\ at # <<40, 60>> THEN <<Burst(me, 30, ORANGE, 300, 400), Shake(6, 200)>> ELSE Burst(Polar(at, way + 180, 14), 1, GRAY, 20, 500)
```

## He sees as far as his lamp
A cone of light, and what is behind a wall is not seen.

Is it near enough, is it in the angle, is nothing between? Draw the cone, for a rule that cannot be seen is unfair.

Also: vision cone, stealth, line of sight.

```tla
Far == 210
Wall == Rectangle(300, 150, 40, 100)
VARIABLES me, t
Init == me = <<560, 300>> /\ t = 0
Eye == <<160, 200>>
Way == (Sin(t) * 50) \div 1000
Clear(a, b) == \A k \in 1..9 : ~CheckCollisionPointRec(<<Lerp(a[1], b[1], 10 * k), Lerp(a[2], b[2], 10 * k)>>, Wall)
Sees == Distance(Eye, me) < Far /\ (\E d \in -22..22 : Distance(Polar(Eye, Way + d, Distance(Eye, me)), me) < 10) /\ Clear(Eye, me)
Next == \E keys \in KeysDown({"left", "right", "up", "down"}) : t' = (t + 1) % 360 /\ me' = <<Clamp(me[1] + 3 * Axis(keys, "left", "right"), 20, 620), Clamp(me[2] + 3 * Axis(keys, "up", "down"), 60, 340)>>
Draw == <<Room, DrawCircleSector(Eye, Far, Way - 22, Way + 22, 20, IF Sees THEN <<255, 90, 70, 150>> ELSE <<255, 230, 130, 110>>), DrawRectangleRec(Wall, <<120, 84, 70>>), DrawThing("ghost", Eye[1], Eye[2], 4), DrawHero(me[1], me[2] + 18, -1, "stand"), IF Sees THEN DrawText("!", 150, 130, 40, RED) ELSE <<>>, Say("go past him, behind the wall")>>
```

## A swarm
Three wishes, and it looks like birds.

Go where the others go, stay near them, and do not touch. Each looks only at its neighbours, and nobody leads.

Also: flocking, boids, birds.

```tla
Window == [title |-> "A swarm", width |-> 640, height |-> 360, tps |-> 30]
N == 14
VARIABLES at, v      \* in tenths
Init == at = [i \in 1..N |-> <<(i * 1370) % 6400, (i * 890) % 3600>>] /\ v = [i \in 1..N |-> <<30 - ((i * 17) % 60), 30 - ((i * 23) % 60)>>]
SumOf(S, f(_)) == LET RECURSIVE G(_) G(T) == IF T = {} THEN 0 ELSE LET x == CHOOSE x \in T : TRUE IN f(x) + G(T \ {x}) IN G(S)
Next == \E m \in MousePosition(640, 360) :
    LET near(i) == {j \in 1..N \ {i} : Distance(at[i], at[j]) < 900}
        Wish(i, k) == LET S == near(i)  n == Max(1, Cardinality(S)) IN
            IF S = {} THEN 0 ELSE LET mean(j) == at[j][k]  speed(j) == v[j][k]  push(j) == IF Distance(at[i], at[j]) < 260 THEN Sign(at[i][k] - at[j][k]) * 9 ELSE 0 IN
                (SumOf(S, mean) \div n - at[i][k]) \div 110 + (SumOf(S, speed) \div n - v[i][k]) \div 6 + SumOf(S, push)
        New(i, k) == Clamp(v[i][k] + Wish(i, k) + (10 * m[k] - at[i][k]) \div 300, -75, 75)
    IN  v' = [i \in 1..N |-> <<New(i, 1), New(i, 2)>>] /\ at' = [i \in 1..N |-> <<at[i][1] + v[i][1], at[i][2] + v[i][2]>>]
Draw == <<Meadow, [i \in 1..N |-> DrawThing("bird", at[i][1] \div 10, at[i][2] \div 10, IF v[i][1] < 0 THEN -2 ELSE 2)], Say("they like the mouse")>>
```

## So far, and then home
He runs after you, but not to the end of the world.

Give each a home and a length of rope. Beyond it he gives up and goes back. It keeps fights where they were made for, and lets people run away.

Also: leash, aggro radius, return home.

```tla
Rope == 210
Home == <<460, 190>>
VARIABLES me, foe, mad
Init == me = <<80, 200>> /\ foe = Home /\ mad = FALSE
Next == \E keys \in KeysDown({"left", "right", "up", "down"}) :
    LET now == IF mad THEN Distance(foe, Home) < Rope ELSE Distance(foe, me) < 130 /\ Distance(foe, Home) < 40
    IN  me' = <<Clamp(me[1] + 4 * Axis(keys, "left", "right"), 20, 620), Clamp(me[2] + 4 * Axis(keys, "up", "down"), 60, 340)>> /\ mad' = now /\ foe' = StepTo(foe, IF now THEN me ELSE Home, 3)
Draw == <<Field, DrawCircleLines(Home[1], Home[2], Rope, <<255, 255, 255, 120>>), DrawThing(IF mad THEN "brute" ELSE "slime", foe[1], foe[2], 4), DrawHero(me[1], me[2] + 18, 1, "stand"), Say("wake him, and run")>>
```

## A path round the walls
He comes by the shortest way, wherever you go.

Count the steps from the hero to every cell, once for each of his moves. Then all foes can use the same numbers, and need only step down.

Also: pathfinding, breadth first search, chase, A*.

```tla
Window == [title |-> "A path round the walls", width |-> 640, height |-> 360, tps |-> 8]
Map == <<"................", "..####...####...", "..#.........#...", "..#..####...#...", ".....#......#...", "..#..#..#####...", "..#..#..........", "..####..####....", "................">>
Open == CellsWith(Map, {"."})
VARIABLES me, foes
RECURSIVE Spread(_, _, _)
Spread(edge, seen, n) == IF edge = {} THEN <<>> ELSE LET next == ((UNION {Beside(c) : c \in edge}) \cap Open) \ seen IN [c \in edge |-> n] @@ Spread(next, seen \cup next, n + 1)
Init == me = <<8, 5>> /\ foes = <<<<1, 1>>, <<16, 9>>>>
Next == \E keys \in KeysDown(DOMAIN Toward) :
    LET go == <<me[1] + Axis(keys, "left", "right"), me[2]>>  by == <<me[1], me[2] + Axis(keys, "up", "down")>>  to == IF go \in Open /\ go # me THEN go ELSE IF by \in Open THEN by ELSE me
        far == Spread({to}, {to}, 0)
    IN  me' = to /\ foes' = [i \in DOMAIN foes |-> LET near == {c \in Beside(foes[i]) \cap Open : far[c] < far[foes[i]]} IN IF near = {} \/ Scatter(me[1] * 9 + me[2] + i) < 30 THEN foes[i] ELSE CHOOSE c \in near : TRUE]
Draw == <<ClearBackground(<<28, 30, 52>>), {DrawRectangleRec(CellRec(c, 40), <<60, 64, 104>>) : c \in Open}, [i \in DOMAIN foes |-> Smooth(<<"foe", i>>, 125, DrawThing("slime", foes[i][1] * 40 - 20, foes[i][2] * 40 - 20, 3))], Smooth("me", 125, DrawHero(me[1] * 40 - 20, me[2] * 40 - 2, 1, "stand"))>>
AlwaysOnTheFloor == me \in Open /\ \A i \in DOMAIN foes : foes[i] \in Open
```

## Poison
It is not the blow that hurts, but the while after it.

A state that does something in every so many ticks, until it runs out. Show it on the one who has it, and let a second dose make it longer and not stronger.

Also: damage over time, status effect, burn.

```tla
VARIABLES life, sick
Init == life = 100 /\ sick = 0
Next == \E taps \in KeysPressed({"space", "x"}) :
    /\ sick' = (IF "x" \in taps THEN 0 ELSE IF "space" \in taps THEN Min(300, sick + 120) ELSE Max(0, sick - 1))
    /\ life' = IF life = 0 THEN 100 ELSE IF sick % 20 = 1 THEN Max(0, life - 4) ELSE life
Draw == <<Room, DrawSolids({Rectangle(0, 300, 640, 60)}), IF (sick \div 6) % 2 = 1 THEN DrawHeroShape(320, 300, 1, "stand", <<150, 220, 90>>) ELSE DrawHero(320, 300, 1, "stand"), IF sick > 0 THEN {DrawCircle(320 + 12 * i, 250 - ((sick * 2 + 20 * i) % 40), 4, LIME) : i \in -1..1} ELSE <<>>, DrawBar(270, 210, 100, 8, life, 100, RED), DrawBar(270, 222, 100, 4, sick, 300, LIME), Say("space is a dose, x is the cure")>>
```

## Load again, and well
A second press at the right moment, and it is done at once.

Something dull becomes something to be good at. Missing it must cost less than waiting, or nobody tries.

Also: active reload, timing bonus.

```tla
VARIABLES shots, t, said      \* t: ticks of loading, 0 is none
Init == shots = 6 /\ t = 0 /\ said = ""
Next == \E taps \in KeysPressed({"space", "r"}) :
    LET r == "r" \in taps
    IN  IF t = 0 THEN /\ shots' = Max(0, shots - One("space" \in taps)) /\ t' = One(r \/ shots = 0) /\ UNCHANGED said
        ELSE IF r /\ t \in 40..52 THEN shots' = 6 /\ t' = 0 /\ said' = "quick!"
        ELSE IF t >= 100 THEN shots' = 6 /\ t' = 0 /\ said' = "" ELSE t' = t + 1 /\ said' = (IF r THEN "too soon" ELSE said) /\ UNCHANGED shots
Draw == <<Room, DrawThing("turret", 320, 170, 9), {DrawRectangle(230 + 28 * i, 250, 16, 34, IF i <= shots THEN GOLD ELSE DARKGRAY) : i \in 1..6}, IF t > 0 THEN <<DrawBar(220, 310, 200, 12, t, 100, WHITE), DrawRectangle(300, 308, 24, 16, <<100, 230, 130, 170>>)>> ELSE <<>>, DrawTextCentered(said, 320, 80, 30, LIME), Say("space shoots, r loads: and r again in the green")>>
```

## Here one will come
A mark on the ground, before there is anybody.

Half a second of warning at the place itself. Without it, somebody appears where you stand, and that was nobody's plan.

Also: spawn warning, spawner, portal.

```tla
With == 1
VARIABLES me, at, t
Init == me = <<320, 200>> /\ at = <<200, 200>> /\ t = 0
Next == \E keys \in KeysDown({"left", "right", "up", "down"}) :
    /\ me' = <<Clamp(me[1] + 4 * Axis(keys, "left", "right"), 20, 620), Clamp(me[2] + 4 * Axis(keys, "up", "down"), 60, 340)>>
    /\ t' = (t + 1) % 130 /\ at' = IF t = 129 THEN <<Clamp(me[1] + Scatter(me[1] + me[2]) - 50, 30, 610), Clamp(me[2] + Scatter(me[2]) - 50, 70, 330)>> ELSE at
Draw == <<Field, IF t < 45 /\ With = 1 THEN <<DrawEllipse(at[1], at[2] + 10, t \div 2 + 4, t \div 5 + 2, <<0, 0, 0, 90>>), DrawRing(at, 30 - t \div 3, 33 - t \div 3, 0, 360, 24, RED)>> ELSE <<>>, IF t >= 45 THEN DrawThing("brute", at[1], at[2] - Max(0, 60 - 8 * (t - 45)), 4) ELSE <<>>, DrawHero(me[1], me[2] + 18, 1, "stand"), Say("walk about")>>
Effects == IF t' = 53 THEN <<Shake(5, 150), Burst(at, 12, BEIGE, 150, 300)>> ELSE <<>>
```

## Each beats one, and fears one
No single tool solves every enemy, so you read the group and switch.

Give three weapons and three enemy types arranged in a loop where each beats one and loses to one. Show each type with its own shape, and mix them so the player keeps adapting.

Also: hard counters, combat triangle, weapon triangle, matchups.

```tla
With == 1
Weapons == <<"sword", "arrow", "shield">>
Foes == <<"slime", "turret", "brute">>
Strong(w, e) == (w % 3) + 1 = e
Weak(w, e) == (e % 3) + 1 = w
Dmg(w, e) == IF With = 0 /\ w = 1 THEN 3 ELSE IF Strong(w, e) THEN 3 ELSE IF Weak(w, e) THEN 1 ELSE 2
VARIABLES pick, foe, hp, last, swept
Init == pick = 1 /\ foe = 2 /\ hp = 6 /\ last = 0 /\ swept = {}
Next == \E taps \in KeysPressed({"1", "2", "3", "space"}) :
    LET w == IF "1" \in taps THEN 1 ELSE IF "2" \in taps THEN 2 ELSE IF "3" \in taps THEN 3 ELSE pick
        d == IF "space" \in taps THEN Dmg(w, foe) ELSE 0
        next_hp == hp - d
    IN  /\ pick' = w /\ last' = IF "space" \in taps THEN d ELSE last
        /\ swept' = IF "space" \in taps /\ w = 1 /\ d = 3 THEN swept \cup {foe} ELSE swept
        /\ IF next_hp <= 0 THEN foe' = (foe % 3) + 1 /\ hp' = 6 ELSE hp' = next_hp /\ UNCHANGED foe
Draw == <<Room, DrawThing(Foes[foe], 440, 190, 9), DrawBar(380, 120, 120, 12, hp, 6, RED),
          {<<DrawRectangle(110 + 70 * (i - 1), 240, 56, 56, IF pick = i THEN GOLD ELSE <<70, 74, 100>>), DrawThing(Weapons[i], 138 + 70 * (i - 1), 268, 4)>> : i \in 1..3},
          DrawTextCentered(IF last = 3 THEN "strong! 3" ELSE IF last = 1 THEN "weak: 1" ELSE IF last = 2 THEN "2" ELSE "pick 1, 2 or 3", 320, 74, 24, IF last = 3 THEN GOLD ELSE WHITE),
          Say("1 sword, 2 arrow, 3 shield, space attacks")>>
Sound == IF last' = 3 /\ last' # last THEN PlayTone(660, 80) ELSE IF last' = 1 THEN PlayTone(180, 80) ELSE <<>>
NeverOneDominates == Cardinality(swept) < 3
```

## One tank for two needs
Healing and power pull from the same scarce bar, so every choice hurts.

Earn energy by landing hits, never by waiting in a corner. Tune the cost so the player can usually afford to mend or to strike hard, rarely both.

Also: one resource two uses, shared meter, soul, heal or cast.

```tla
With == 1
MaxBar == 6
Cost == 3
VARIABLES bar, hp, foe, t, free
Init == bar = 0 /\ hp = 3 /\ foe = 6 /\ t = 0 /\ free = FALSE
Next == \E taps \in KeysPressed({"space", "z", "x"}) :
    LET refill == With = 0 /\ t = 3
        gain == IF "space" \in taps THEN 1 ELSE IF refill THEN 1 ELSE 0
    IN  /\ t' = (t + 1) % 4 /\ free' = (free \/ refill)
        /\ IF "z" \in taps /\ bar >= Cost /\ hp < 4 THEN bar' = bar - Cost /\ hp' = hp + 1 /\ UNCHANGED foe
           ELSE IF "x" \in taps /\ bar >= Cost THEN bar' = bar - Cost /\ foe' = (IF foe <= 3 THEN 6 ELSE foe - 3) /\ UNCHANGED hp
           ELSE bar' = Min(MaxBar, bar + gain) /\ foe' = (IF "space" \in taps THEN (IF foe <= 1 THEN 6 ELSE foe - 1) ELSE foe) /\ UNCHANGED hp
Draw == <<Room, DrawHearts(30, 56, hp, 4), DrawBar(30, 96, 180, 18, bar, MaxBar, SKYBLUE), DrawText("energy", 220, 95, 18, WHITE),
          DrawHero(180, 270, 1, "stand"), DrawThing("brute", 450, 240, 8), DrawBar(390, 175, 120, 12, foe, 6, RED),
          Say("space hits (+1), z heals (-3), x blasts (-3)")>>
Sound == IF bar' < bar THEN PlayToneEx("sine", 360, 720, 120, 40) ELSE IF bar' > bar THEN PlayTone(220, 40) ELSE <<>>
NeverFreeBar == ~free
```

## Better luck from behind
The further back you are, the better your next item, and the leader stays honest.

Measure the gap to first place, hand out a chance rather than a free win, and let the bonus fade as you catch up. Never secretly slow the leader down.

Also: comeback, catch-up items, trailing bonus, item table.

```tla
With == 1
Items == <<"banana", "shield", "boost", "rocket">>
VARIABLES me, lead, item, slowed
Init == me = 0 /\ lead = 2 /\ item = 1 /\ slowed = FALSE
Tier(gap) == IF gap >= 5 THEN 4 ELSE IF gap >= 3 THEN 3 ELSE IF gap >= 1 THEN 2 ELSE 1
Next == \E taps \in KeysPressed({"right", "space"}) :
    LET gap == lead - me
        stall == With = 0 /\ gap >= 4
        next_lead == IF stall THEN lead ELSE (IF lead >= 12 THEN 0 ELSE lead + 1)
        boost == IF "space" \in taps THEN item ELSE 0
        next_me == IF next_lead = 0 THEN 0 ELSE Clamp(me + (IF "right" \in taps THEN 1 ELSE 0) + boost, 0, 12)
    IN  /\ lead' = next_lead /\ me' = next_me /\ slowed' = (slowed \/ stall)
        /\ item' = IF "space" \in taps THEN Tier(gap) ELSE item
Draw == <<Field, DrawRectangle(40, 140, 560, 60, <<60, 64, 80>>), DrawRectangle(40, 220, 560, 60, <<60, 64, 80>>),
          DrawThing("car", 60 + 42 * lead, 170, 4), DrawThing("car", 60 + 42 * me, 250, 4),
          DrawTextCentered("item: " \o Items[item], 320, 80, 28, GOLD),
          DrawText("gap: " \o ToString(Max(0, lead - me)), 260, 305, 22, WHITE),
          Say("right runs, space uses item and draws by gap")>>
NeverSlowsLeader == ~slowed
```

## Less room each minute
The safe circle shrinks in steps, pushing everybody together before the end.

Start wide so players can move around, preview the next inner circle before it closes, and hurt anyone caught outside. Never shrink without warning first.

Also: closing space, shrinking zone, storm, battle royale, safe ring.

```tla
With == 1
Radii == <<150, 120, 90, 60, 35>>
VARIABLES step, phase, me, hp, unwarned
Init == step = 1 /\ phase = 0 /\ me = <<5, 5>> /\ hp = 4 /\ unwarned = FALSE
Center == <<320, 195>>
Px(c) == <<170 + 30 * c[1], 45 + 30 * c[2]>>
Out(c, r) == Distance(Px(c), Center) > r
Next == \E taps \in KeysPressed({"left", "right", "up", "down", "space"}) :
    LET to == <<Clamp(me[1] + Axis(taps, "left", "right"), 0, 10), Clamp(me[2] + Axis(taps, "up", "down"), 0, 10)>>
        tick == "space" \in taps
        skip == tick /\ With = 0 /\ phase = 0 /\ step < 5
        next_step == IF tick /\ step < 5 /\ (phase = 1 \/ With = 0) THEN step + 1 ELSE step
        next_phase == IF ~tick THEN phase ELSE IF step = 5 THEN 0 ELSE IF With = 1 THEN 1 - phase ELSE 0
        hurt == Out(to, Radii[next_step])
    IN  /\ me' = to /\ step' = next_step /\ phase' = next_phase /\ unwarned' = (unwarned \/ skip)
        /\ hp' = IF hurt THEN (IF hp <= 1 THEN 4 ELSE hp - 1) ELSE hp
Draw == <<Field, DrawRing(Center, Radii[step], 400, 0, 360, 48, <<130, 60, 180, 120>>),
          IF phase = 1 /\ step < 5 THEN DrawRingLines(Center, Radii[step + 1], Radii[step + 1] + 2, 0, 360, 48, YELLOW) ELSE <<>>,
          DrawHero(Px(me)[1], Px(me)[2] + 10, 1, "stand"), DrawHearts(24, 48, hp, 4),
          Say("arrows move, space advances the ring")>>
NeverUnwarnedShrink == ~unwarned
```
