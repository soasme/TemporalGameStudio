# Reward

Give people a reason to say "once more", and never a trap.

## Coins that come to you
Go near, and it is yours.

Within three steps, let it fly to him, quicker and quicker. It feels generous, and saves the player a hundred small corrections. Not for what he may want to leave alone.

Also: magnet, pickup radius, vacuum, attraction.

```tla
With == 1
Near == 110
VARIABLES me, coins
Init == me = <<60, 200>> /\ coins = {[id |-> i, at |-> <<120 + ((i * 362) % 480), 70 + ((i * 148) % 260)>>, v |-> 0] : i \in 1..16}
Next == \E keys \in KeysDown({"left", "right", "up", "down"}) :
    LET to == <<Clamp(me[1] + 5 * Axis(keys, "left", "right"), 20, 620), Clamp(me[2] + 5 * Axis(keys, "up", "down"), 60, 340)>>
    IN  me' = to /\ coins' = {LET pulled == With = 1 /\ (c.v > 0 \/ Distance(c.at, to) < Near) IN [c EXCEPT !.v = IF pulled THEN @ + 1 ELSE 0, !.at = IF pulled THEN StepTo(@, to, c.v) ELSE @] : c \in {c \in coins : Distance(c.at, me) > 16}}
Draw == <<Field, {DrawThing("coin", c.at[1], c.at[2], 3) : c \in coins}, DrawHero(me[1], me[2] + 18, 1, "stand"), IF coins = {} THEN DrawTextCentered("all of them!", 320, 160, 40, GOLD) ELSE <<>>, Say("walk among the coins")>>
Sound == IF Cardinality(coins') < Cardinality(coins) THEN PlayTone(MidiNote(84 - Cardinality(coins')), 70) ELSE <<>>
```

## Watch it add up
The number runs up to what it is already.

What is true changes at once, and what is shown goes after it, a tenth of the way in each tick. The checker holds you to the first half of that.

Also: count up, rolling number, score.

```tla
VARIABLES true, shown
Init == true = 0 /\ shown = 0
Next == \E taps \in KeysPressed({"space"}), win \in {50, 120, 777} :
    true' = (IF "space" \in taps THEN Min(true + win, 99999) ELSE true) /\ shown' = shown + (true - shown + 9) \div 10
Draw == <<Room, DrawTextCentered(shown, 320, 140 - Min(20, (true - shown) \div 8), 60 + Clamp((true - shown) \div 10, 0, 24), IF shown # true THEN GOLD ELSE WHITE), DrawThing("coin", 200, 170, 6), Say("space wins something")>>
Sound == IF shown' # shown /\ shown' % 3 = 0 THEN PlayToneEx("square", 900, 900, 20, 15) ELSE <<>>
AlwaysBehind == shown <= true
```

## As loud as it was great
Three sizes of joy: a blink, a second, and a feast.

If everything is a feast, nothing is. Decide which three things in the whole game get the largest.

Also: fanfare, celebration, level complete, scale of reward.

```tla
VARIABLES t, size
Init == t = 0 /\ size = 1
Next == \E taps \in KeysPressed({"1", "2", "3"}) :
    IF taps # {} THEN t' = 1 /\ size' = (IF "3" \in taps THEN 3 ELSE IF "2" \in taps THEN 2 ELSE 1) ELSE t' = (IF t = 0 \/ t >= 60 * size THEN 0 ELSE t + 1) /\ UNCHANGED size
Draw == <<IF t > 0 /\ size = 3 THEN Night ELSE Room, IF t > 0 /\ size = 3 THEN {DrawCircleSector(<<320, 180>>, 420, 30 * i + t, 30 * i + 14 + t, 4, <<255, 220, 120, 60>>) : i \in 0..11} ELSE <<>>,
          DrawThing(<<"coin", "gem", "star">>[size], 320, 190 - (IF t > 0 THEN EaseBack(0, 20 * size, t, 30) ELSE 0), IF t = 0 THEN 5 ELSE 5 + 2 * size), IF t > 0 /\ size > 1 THEN DrawTextCentered(<<"", "a gem!", "THE STAR">>[size], 320, 270, 14 * size + 6, GOLD) ELSE <<>>, Say("1, 2 or 3")>>
Effects == IF t' = 1 THEN Burst(<<320, 180>>, <<4, 20, 90>>[size'], GOLD, 100 + 150 * size', 300 * size') ELSE IF size = 3 /\ t % 40 = 20 THEN Burst(<<120 + 4 * Scatter(t), 100>>, 30, PINK, 250, 700) ELSE <<>>
Sound == IF t' = 1 THEN [i \in 1..(3 * size' - 2) |-> PlayToneEx("sine", MidiNote(60 + (<<12, 16, 19, 24, 19, 24, 28>>[i])), MidiNote(60 + (<<12, 16, 19, 24, 19, 24, 28>>[i])), 120 * i, 30)] ELSE <<>>
```

## What you came for, and a bit more
The prize is certain, and now and then there is another.

Never let chance take away what was earned. Let it add something, one time in eight. No money, and no children, or not at all.

Also: surprise reward, surprise, random bonus, variable reward, chest.

```tla
VARIABLES t, more, sum
Init == t = 0 /\ more = FALSE /\ sum = 0
Next == \E taps \in KeysPressed({"space"}), luck \in 1..8 :
    IF t = 0 /\ "space" \in taps THEN t' = 1 /\ more' = (luck = 1) /\ sum' = sum + (IF luck = 1 THEN 4 ELSE 1) ELSE t' = (IF t = 0 \/ t = 60 THEN 0 ELSE t + 1) /\ UNCHANGED <<more, sum>>
Draw == <<Room, DrawThing(IF t > 0 THEN "opened" ELSE "chest", 320, 250, 9), IF t > 0 THEN DrawThing("coin", 320, EaseOut(230, 130, t, 30), 6) ELSE <<>>, IF t > 20 /\ more THEN {DrawThing("gem", 320 + 90 * d, EaseOut(230, 150, t - 20, 30), 6) : d \in {-1, 0, 1}} ELSE <<>>, Say("space opens it. won: " \o ToString(sum))>>
Effects == IF t' = 21 /\ more THEN Burst(<<320, 180>>, 50, SKYBLUE, 350, 600) ELSE <<>>
```

## The odd wall was odd
Something for those who look where there is nothing.

One in each level, with a faint sign. An end without anything teaches people to stop looking.

Also: secret, hidden room, fake wall.

```tla
Rocks == {Rectangle(0, 300, 640, 60), Rectangle(420, 40, 20, 180), Rectangle(420, 40, 220, 20)}
False_ == Rectangle(420, 220, 20, 80)
VARIABLES x, found
Init == x = 100 /\ found = FALSE
Next == \E keys \in KeysDown({"left", "right"}) : x' = Clamp(x + 4 * Axis(keys, "left", "right"), 20, 600) /\ found' = (found \/ x > 540)
Draw == <<Room, DrawSolids(Rocks), IF x > 430 THEN <<DrawRectangle(440, 60, 200, 240, <<90, 80, 60>>), DrawThing(IF found THEN "opened" ELSE "chest", 560, 278, 5)>> ELSE DrawRectangle(440, 60, 200, 240, <<30, 30, 50>>), DrawRectangleRec(False_, <<112, 80, 68, IF x > 400 THEN 90 ELSE 255>>), DrawHero(x, 300, 1, IF (x \div 12) % 2 = 0 THEN "run1" ELSE "run2"), Say(IF found THEN "how did you know?" ELSE "there is nothing to see here")>>
```

## A power is a new verb
Not ten percent more, but something you could not do before.

Take one, and use it within three seconds. An upgrade that has to be explained is a number.

Also: tools that open the world, ability unlock, upgrade, double jump.

```tla
Rocks == {Rectangle(0, 300, 640, 60), Rectangle(300, 200, 40, 100)}
VARIABLES man, v, has, jumps
Init == man = Man(100, 266) /\ v = 0 /\ has = {} /\ jumps = 0
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"space"}) :
    LET stand == OnFloor(man, Rocks)  jump == "space" \in taps /\ (stand \/ ("wings" \in has /\ jumps < 2))
        up == IF jump THEN -12 ELSE Min(12, v + 1)  to == Move(man, <<4 * Axis(keys, "left", "right"), up>>, Rocks)
    IN  /\ man' = [to EXCEPT !.x = Clamp(@, 0, 616)] /\ v' = (IF to.y = man.y + up THEN up ELSE 0) /\ jumps' = (IF jump THEN jumps + 1 ELSE IF stand THEN 0 ELSE jumps)
        /\ has' = IF man.x < 20 THEN has \cup {"wings"} ELSE has
Draw == <<Meadow, DrawSolids(Rocks), IF has = {} THEN DrawThing("bird", 24, 270, 4) ELSE <<>>, DrawThing("flag", 560, 270, 8), IF "wings" \in has THEN DrawThing("bat", man.x + 12, man.y + 16, 5) ELSE <<>>, DrawMan(man, 1, v), Say(IF has = {} THEN "you cannot get over. but the bird..." ELSE "jump, and jump again")>>
```

## Unstoppable, for a while
Ten seconds in which everybody runs from you.

Loud, with music of its own, and taken away again. Warn before it ends, by blinking, or the last second is a death.

Also: power spike, power-up, star, invincible, rampage.

```tla
Long == 480
VARIABLES x, t, foes
Init == x = 320 /\ t = 0 /\ foes = {60, 580}
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"space"}) :
    LET near == {f \in foes : Abs(f - x) < 26}
    IN  /\ x' = Clamp(x + (IF t > 0 THEN 6 ELSE 4) * Axis(keys, "left", "right"), 20, 620) /\ t' = (IF "space" \in taps /\ t = 0 THEN Long ELSE Max(0, t - 1))
        /\ foes' = LET left == IF t > 0 THEN foes \ near ELSE foes IN IF left = {} THEN {40, 600} ELSE {f + (IF t > 0 THEN Sign(f - x) ELSE Sign(x - f)) * One(f \in 30..610) : f \in left}
Music == IF t > 0 THEN PlayTune([i \in 1..8 |-> MidiNote(<<72, 76, 79, 84, 79, 76, 74, 77>>[i])], 90, "square", 25) ELSE PlayTune(<<MidiNote(48), 0, MidiNote(51), 0>>, 250, "triangle", 40)
Draw == <<Night, DrawSolids({Rectangle(0, 300, 640, 60)}), {IF t > 0 THEN DrawShape("slime", f, 284, 4, SKYBLUE) ELSE DrawThing("slime", f, 284, 4) : f \in foes}, IF t > 100 \/ (t \div 8) % 2 = 1 THEN DrawHeroShape(x, 300, 1, "run1", <<RED, GOLD, LIME, SKYBLUE, VIOLET>>[1 + ((t \div 4) % 5)]) ELSE DrawHero(x, 300, 1, "stand"), DrawBar(12, 44, 200, 10, t, Long, GOLD), Say("space takes the star")>>
```

## One of three
Two you cannot have, and you will think of them.

Offer good things that cannot all be had, and that suit different plans. If one of them is always taken, it is not a choice.

Also: pick one of three, upgrade choice, roguelike draft, pick one.

```tla
All == << [name |-> "sword", say |-> "strike harder"], [name |-> "shield", say |-> "one more heart"], [name |-> "potion", say |-> "heal in peace"], [name |-> "bomb", say |-> "once, and all"], [name |-> "key", say |-> "a secret door"], [name |-> "star", say |-> "luck"] >>
VARIABLES offer, at, bag
Offers(b) == {<<i, j, k>> \in (1..6) \X (1..6) \X (1..6) : i < j /\ j < k /\ {i, j, k} \cap Range(b) = {}}
Init == offer \in Offers(<<>>) /\ at = 2 /\ bag = <<>>
Next == \E taps \in KeysPressed({"left", "right", "space"}) :
    /\ at' = Clamp(at + Axis(taps, "left", "right"), 1, 3)
    /\ IF "space" \notin taps THEN UNCHANGED <<offer, bag>> ELSE LET now == IF Len(bag) >= 3 THEN <<>> ELSE Append(bag, offer[at]) IN bag' = now /\ offer' \in Offers(IF Len(now) > 3 THEN <<>> ELSE now)
Draw == <<Room, [i \in 1..3 |-> LET it == All[offer[i]] IN <<DrawRectangleRounded(Rectangle(40 + 195 * (i - 1), IF i = at THEN 66 ELSE 80, 170, 190), 12, 6, IF i = at THEN GOLD ELSE <<90, 96, 150>>), DrawThing(it.name, 125 + 195 * (i - 1), 150, 8), DrawTextCentered(it.say, 125 + 195 * (i - 1), 220, 20, IF i = at THEN BLACK ELSE WHITE)>>],
          [i \in DOMAIN bag |-> DrawThing(All[bag[i]].name, 40 + 60 * (i - 1), 318, 4)], Say("left, right, space")>>
AlwaysNew == \A i, j \in DOMAIN bag : i # j => bag[i] # bag[j]
```

## A village that grows
What you did can be seen from the window.

Let the place change with each thing that is done, and leave the first hut standing. Do not let it fall down while you are away: that is work, and not play.

Also: visible progress, base building, town.

```tla
VARIABLES coins, houses, t
Init == coins = 0 /\ houses = 0 /\ t = 0
Next == \E taps \in KeysPressed({"space"}) :
    LET buy == "space" \in taps /\ coins >= 3 * (houses + 1) IN t' = (t + 1) % 40 /\ houses' = (IF buy THEN (houses + 1) % 9 ELSE houses) /\ coins' = (IF buy THEN 0 ELSE Min(99, coins + (IF t = 0 THEN 1 + houses ELSE 0) + One("space" \in taps)))
House(i) == LET x == 60 + 72 * ((i * 5) % 8)  h == 30 + 7 * (i % 4) IN <<DrawRectangle(x, 300 - h, 44, h, <<226, 200, 160>>), DrawTriangle(<<x - 6, 300 - h>>, <<x + 50, 300 - h>>, <<x + 22, 270 - h>>, IF i % 2 = 0 THEN RED ELSE BLUE), DrawRectangle(x + 16, 282, 12, 18, BROWN)>>
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), [i \in 1..houses |-> House(i)], DrawHero(20, 300, 1, "stand"), DrawThing("coin", 24, 56, 4), DrawText(<<coins, "of", 3 * (houses + 1)>>, 50, 46, 20, WHITE), Say("space works, and builds as soon as there is enough")>>
```

## Goals within goals
Something is always nearly done.

One that takes seconds, one of minutes, one for the evening, and each feeds the next. Leave a place between them where one can stop.

Also: goal layers, short and long loops.

```tla
VARIABLE n
Init == n = 0
Next == \E taps \in KeysPressed({"space"}) : n' = IF "space" \in taps THEN (n + 1) % 80 ELSE n
Row(y, name, v, most, color) == <<DrawText(name, 60, y, 20, WHITE), DrawBar(260, y + 4, 300, 14, v, most, color)>>
Draw == <<Room, Row(80, "this wave", n % 5, 5, LIME), Row(130, "this level", (n \div 5) % 4, 4, SKYBLUE), Row(180, "this world", n \div 20, 4, VIOLET), DrawThing("star", 320, 280, 5 + 3 * One(n % 5 = 0) + 3 * One(n % 20 = 0)), Say("space")>>
Sound == IF n' = n THEN <<>> ELSE IF n' % 20 = 0 THEN PlayToneEx("square", 500, 1500, 500, 35) ELSE IF n' % 5 = 0 THEN PlayToneEx("square", 500, 1000, 200, 30) ELSE PlayToneEx("sine", 500 + 60 * (n' % 5), 520 + 60 * (n' % 5), 60, 40)
```

## A little stronger each time
Points become levels, and each level asks for more points.

Let the need grow by a half each time. Fill the bar in front of the player, and let what is left over run into the next.

Also: experience, XP, level up, curve.

```tla
VARIABLES level, points, glow
Need(l) == 20 + 10 * l * l
Init == level = 1 /\ points = 0 /\ glow = 0
Next == \E taps \in KeysPressed({"space"}) :
    LET now == points + 15 * One("space" \in taps)  up == now >= Need(level)
    IN  points' = (IF ~up THEN now ELSE IF level = 9 THEN 0 ELSE now - Need(level)) /\ level' = (IF up THEN (level % 9) + 1 ELSE level) /\ glow' = IF up THEN 40 ELSE Max(0, glow - 1)
Draw == <<Room, DrawSolids({Rectangle(0, 300, 640, 60)}), IF glow > 0 THEN DrawRectangleGradientV(270, 60, 100, 240, <<255, 220, 120, 0>>, <<255, 220, 120, 6 * glow>>) ELSE <<>>, DrawHero(320, 300, 1, IF glow > 20 THEN "jump" ELSE "stand"), DrawTextCentered("level " \o ToString(level), 320, 90, 30 + glow \div 2, GOLD), DrawBar(220, 330, 200, 10, points, Need(level), LIME), Say("space earns fifteen")>>
AlwaysLess == points < Need(level)
```

## Common, rare, and what was that?
A colour tells you to be glad before you have read anything.

Give each rank its colour, its light and its sound, and keep the shares: here seventy, twenty-five and five in a hundred. Say them if they matter.

Also: loot, rarity tiers, drop table, weighted random.

```tla
Ranks == <<[name |-> "common", color |-> LIGHTGRAY, thing |-> "sword"], [name |-> "rare", color |-> SKYBLUE, thing |-> "shield"], [name |-> "legend", color |-> GOLD, thing |-> "star"]>>
VARIABLES rank, t, seen
Init == rank = 1 /\ t = 0 /\ seen = <<0, 0, 0>>
Next == \E taps \in KeysPressed({"space"}), d \in 1..20 :
    LET r == IF d = 1 THEN 3 ELSE IF d <= 6 THEN 2 ELSE 1
    IN  IF "space" \in taps THEN rank' = r /\ t' = 1 /\ seen' = [seen EXCEPT ![r] = (@ + 1) % 1000] ELSE t' = Min(60, t + One(t > 0)) /\ UNCHANGED <<rank, seen>>
Draw == LET r == Ranks[rank] IN <<Night, IF t > 0 THEN <<DrawRectangleGradientV(300 - 10 * rank, 0, 40 + 20 * rank, 250, <<255, 255, 255, 0>>, r.color), DrawThing(r.thing, 320, 240 - (Sin(6 * t) * 6) \div 1000, 4 + 2 * rank), DrawTextCentered(r.name, 320, 290, 20 + 6 * rank, r.color)>> ELSE <<>>, DrawText(<<seen[1], seen[2], seen[3]>>, 20, 330, 20, GRAY), Say("space draws one")>>
Sound == IF t' = 1 THEN PlayToneEx("sine", 300 * rank', 400 * rank', 200 * rank', 50) ELSE <<>>
```

## A shop
Money, a price, and a no that is polite.

What costs more than you have is shown, and dimmed. The checker makes sure that nobody ever owes anything.

Also: store, currency, buy, economy.

```tla
Goods == <<[name |-> "potion", cost |-> 3], [name |-> "sword", cost |-> 7], [name |-> "shield", cost |-> 9]>>
VARIABLES money, at, bag, no
Init == money = 20 /\ at = 1 /\ bag = <<0, 0, 0>> /\ no = 0
Next == \E taps \in KeysPressed({"left", "right", "space", "x"}) :
    LET buy == "space" \in taps  can == money >= Goods[at].cost
    IN  /\ at' = Clamp(at + Axis(taps, "left", "right"), 1, 3) /\ no' = (IF buy /\ ~can THEN 15 ELSE Max(0, no - 1))
        /\ money' = Min(40, money - (IF buy /\ can THEN Goods[at].cost ELSE 0) + 5 * One("x" \in taps)) /\ bag' = IF buy /\ can THEN [bag EXCEPT ![at] = Min(9, @ + 1)] ELSE bag
Draw == <<Room, [i \in 1..3 |-> LET g == Goods[i]  x == 130 + 190 * (i - 1) + (IF i = at /\ no > 0 THEN 6 * ((no % 3) - 1) ELSE 0) IN <<DrawRectangleRounded(Rectangle(x - 80, 90, 160, 170), 12, 6, IF i = at THEN <<120, 126, 190>> ELSE <<80, 84, 130>>), IF money >= g.cost THEN DrawThing(g.name, x, 150, 7) ELSE DrawShape(g.name, x, 150, 7, <<60, 64, 100>>), DrawTextCentered(g.cost, x, 200, 30, IF money >= g.cost THEN GOLD ELSE RED), DrawTextCentered("you have " \o ToString(bag[i]), x, 270, 20, GRAY)>>], DrawThing("coin", 30, 320, 4), DrawText(money, 56, 308, 30, GOLD), Say("space buys, x earns five")>>
AlwaysPaid == money >= 0
```

## Make one from two
Things that are poor alone are something together.

A recipe is a set of what is needed. Show those that can be made now, and one more that nearly can.

Also: crafting, recipes, combining.

```tla
Can == << [name |-> "torch", of |-> <<1, 0, 1>>], [name |-> "sword", of |-> <<1, 2, 0>>], [name |-> "bomb", of |-> <<0, 1, 3>>] >>      \* wood, iron, coal
VARIABLES has, made
Init == has = <<2, 2, 2>> /\ made = <<>>
Next == \E taps \in KeysPressed({"1", "2", "3", "space"}), i \in 1..3 :
    LET n == IF "1" \in taps THEN 1 ELSE IF "2" \in taps THEN 2 ELSE IF "3" \in taps THEN 3 ELSE 0
        can == n > 0 /\ \A k \in 1..3 : has[k] >= Can[n].of[k]
    IN  IF can THEN has' = [k \in 1..3 |-> has[k] - Can[n].of[k]] /\ made' = Append(IF Len(made) > 7 THEN Tail(made) ELSE made, Can[n].name)
        ELSE has' = (IF "space" \in taps THEN [has EXCEPT ![i] = Min(9, @ + 1)] ELSE has) /\ UNCHANGED made
Draw == <<Room, [i \in 1..3 |-> <<DrawThing(<<"tree", "sword", "bomb">>[i], 90 + 90 * i, 70, 3), DrawText(has[i], 84 + 90 * i, 90, 20, WHITE)>>], [n \in 1..3 |-> LET ok == \A k \in 1..3 : has[k] >= Can[n].of[k] IN <<DrawText(n, 130 + 150 * (n - 1), 200, 20, GRAY), IF ok THEN DrawThing(Can[n].name, 180 + 150 * (n - 1), 190, 7) ELSE DrawShape(Can[n].name, 180 + 150 * (n - 1), 190, 7, <<70, 74, 110>>), DrawTextCentered(Can[n].of, 180 + 150 * (n - 1), 236, 20, IF ok THEN LIME ELSE RED)>>],
          [i \in DOMAIN made |-> DrawThing(made[i], 40 + 60 * (i - 1), 320, 4)], Say("space finds something. 1, 2, 3 make")>>
AlwaysEnough == \A k \in 1..3 : has[k] >= 0
```

## It earns while you look
More makes more, and the numbers run away.

Each machine gives, and costs a little more than the last. The whole craft is in one ratio: when the next one costs as much as the present ones earn in ten seconds, there is always something to do.

Also: idle, incremental, clicker, passive income.

```tla
VARIABLES gold, mills, t
Cost(n) == 10 + 6 * n * n
Init == gold = 0 /\ mills = 0 /\ t = 0
Next == \E taps \in KeysPressed({"space", "x"}) :
    LET buy == "x" \in taps /\ gold >= Cost(mills) /\ mills < 12
    IN  t' = (t + 1) % 30 /\ mills' = (IF buy THEN mills + 1 ELSE mills) /\ gold' = Min(99999, gold - (IF buy THEN Cost(mills) ELSE 0) + One("space" \in taps) + (IF t = 0 THEN mills ELSE 0))
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), [i \in 1..mills |-> <<DrawRectangle(44 * i + 8, 250, 14, 50, BEIGE), {DrawLineEx(<<44 * i + 15, 252>>, Polar(<<44 * i + 15, 252>>, 90 * k + 3 * t, 24), 5, WHITE) : k \in 0..3}>>], DrawTextCentered(gold, 320, 70, 50, GOLD), DrawTextCentered("x: a mill for " \o ToString(Cost(mills)), 320, 140, 20, IF gold >= Cost(mills) THEN LIME ELSE GRAY), Say("space earns one")>>
```

## End well
What is remembered is the best moment and the last one.

Finish on something strong that can be won, then let the hands rest. No clock, and nothing for sale.

Also: ending, peak-end rule, last level, credits.

```tla
VARIABLE t
Init == t = 0
Next == \E taps \in KeysPressed({"space"}) : t' = IF t = 0 THEN One("space" \in taps) ELSE (t + 1) % 420
Draw == LET sky == Clamp(t, 0, 200) IN <<ClearBackground(<<Lerp(168, 250, sky \div 2), Lerp(220, 170, sky \div 2), Lerp(240, 140, sky \div 2)>>), DrawCircle(460, 120 + sky, 46, <<255, 236, 160>>), DrawEllipse(480, 380, 400, 130, <<124, 100, 140>>), DrawSolids({Rectangle(0, 300, 640, 60)}), DrawThing("flag", 420, 250, 10),
    DrawHero(IF t = 0 THEN 100 ELSE Min(380, 100 + 3 * t), 300, 1, IF t = 0 \/ t > 95 THEN "stand" ELSE IF (t \div 5) % 2 = 0 THEN "run1" ELSE "run2"), IF t > 150 THEN DrawTextCentered("home", 320, EaseOut(60, 110, t - 150, 60), 60, WHITE) ELSE <<>>, IF t = 0 THEN Say("space: the last few steps") ELSE <<>>>>
Effects == IF t' \in {100, 125, 150, 175, 200} THEN Burst(<<200 + 2 * t, 80>>, 40, <<PINK, GOLD, SKYBLUE, LIME, WHITE>>[(t \div 25) - 2], 280, 900) ELSE <<>>
Sound == IF t' = 100 THEN PlayToneEx("sine", 523, 523, 900, 40) ELSE IF t' = 112 THEN PlayToneEx("sine", 659, 659, 900, 40) ELSE IF t' = 124 THEN PlayToneEx("sine", 784, 1046, 1400, 40) ELSE <<>>
```

## Together they are more
Two modest upgrades combine into something far stronger than their sum.

Give items simple tags and let some react to others by multiplying rather than adding. Keep the wild combinations in instead of flattening everything to safe numbers.

Also: synergy, tags, multiplier, oil and fire, combo build.

```tla
With == 1
VARIABLES oil, fire, last, combo
Init == oil = FALSE /\ fire = FALSE /\ last = 0 /\ combo = FALSE
Next == \E taps \in KeysPressed({"1", "2", "space"}) :
    LET dmg == IF oil /\ fire THEN (IF With = 1 THEN 80 ELSE 25) ELSE IF fire THEN 15 ELSE IF oil THEN 10 ELSE 5
    IN  IF "space" \in taps THEN last' = dmg /\ combo' = (oil /\ fire) /\ UNCHANGED <<oil, fire>>
        ELSE IF "1" \in taps THEN oil' = ~oil /\ UNCHANGED <<fire, last, combo>>
        ELSE IF "2" \in taps THEN fire' = ~fire /\ UNCHANGED <<oil, last, combo>>
        ELSE UNCHANGED <<oil, fire, last, combo>>
Draw == <<Room, DrawRectangle(90, 120, 140, 90, IF oil THEN <<120, 90, 40>> ELSE <<60, 62, 84>>), DrawTextCentered("1: oil (10)", 160, 154, 22, WHITE),
          DrawRectangle(90, 230, 140, 90, IF fire THEN <<200, 70, 40>> ELSE <<60, 62, 84>>), DrawTextCentered("2: fire (15)", 160, 264, 22, WHITE),
          DrawThing("slime", 460, 240, 9), DrawBar(360, 160, 200, 22, last, 80, IF combo THEN GOLD ELSE SKYBLUE),
          DrawTextCentered(IF last = 0 THEN "press space" ELSE ToString(last) \o (IF combo THEN " synergy!" ELSE " dmg"), 460, 118, 28, IF combo THEN GOLD ELSE WHITE),
          Say("1 oil, 2 fire, space strikes")>>
Effects == IF last' = 80 /\ last # 80 THEN Burst(<<460, 230>>, 36, GOLD, 260, 500) ELSE <<>>
Sound == IF last' = 80 /\ last # 80 THEN PlayToneEx("square", 300, 900, 180, 45) ELSE IF last' > 0 /\ last' # last THEN PlayTone(260, 60) ELSE <<>>
NeverOnlySum == (combo /\ last > 0) => last > 25
```
