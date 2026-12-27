# Turns, cards and dice

Nobody is in a hurry, and so every choice counts.

## A deck
There is no need to shuffle, if each draw is one of those that are left.

Keep what is in the deck, in the hand and on the heap apart. When the deck is empty, the heap becomes the deck. The checker counts the cards, for ever.

Also: draw pile, discard, shuffle, deck building.

```tla
Window == [title |-> "A deck", width |-> 640, height |-> 360, tps |-> 20]
All == 1..10
VARIABLES deck, hand, heap
Init == deck = All /\ hand = <<>> /\ heap = {}
Next == \E taps \in KeysPressed({"space", "x"}) :
    IF "x" \in taps /\ hand # <<>> THEN heap' = heap \cup {hand[1]} /\ hand' = Tail(hand) /\ UNCHANGED deck
    ELSE IF "space" \in taps /\ Len(hand) < 5
         THEN LET from == IF deck = {} THEN heap ELSE deck IN from # {} /\ \E c \in from : deck' = from \ {c} /\ hand' = Append(hand, c) /\ heap' = IF deck = {} THEN {} ELSE heap
         ELSE UNCHANGED <<deck, hand, heap>>
Card(x, y, c) == <<DrawRectangleRounded(Rectangle(x, y, 70, 100), 16, 6, RAYWHITE), DrawText(c, x + 10, y + 8, 30, IF c % 2 = 0 THEN RED ELSE BLACK)>>
Draw == <<ClearBackground(DARKGREEN), [i \in 1..Cardinality(deck) |-> DrawRectangleRounded(Rectangle(40 + 2 * i, 60 - i, 70, 100), 16, 6, IF i % 2 = 0 THEN MAROON ELSE RED)], [i \in 1..Cardinality(heap) |-> DrawRectangleRounded(Rectangle(520 + 2 * i, 60 - i, 70, 100), 16, 6, LIGHTGRAY)], [i \in DOMAIN hand |-> Smooth(<<"card", hand[i]>>, 200, Card(110 + 85 * (i - 1), 220, hand[i]))], Say("space draws, x throws away")>>
AlwaysTen == Cardinality(deck) + Len(hand) + Cardinality(heap) = 10
```

## A hand like a fan
Cards that lie in an arc, and the one that you mean comes up.

Turn each by its distance from the middle, and lift the middle a little. Room for the chosen one is made by the others.

Also: card hand, fan, hover.

```tla
VARIABLES n, at
Init == n = 6 /\ at = 3
Next == \E taps \in KeysPressed({"left", "right", "up", "down"}) : n' = Clamp(n + Axis(taps, "down", "up"), 1, 9) /\ at' = Clamp(at + Axis(taps, "left", "right"), 1, n')
Draw == <<ClearBackground(DARKGREEN), {LET far == 2 * i - n - 1  on == i = at  x == 320 + 28 * far + (IF on THEN 0 ELSE 22 * Sign(i - at))  y == IF on THEN 200 ELSE 270 + (far * far) \div 2 IN
          Smooth(<<"card", i>>, 120, <<DrawRectanglePro(Rectangle(x, y, 84, 120), <<42, 60>>, IF on THEN 0 ELSE 2 * far, BLACK), DrawRectanglePro(Rectangle(x, y, 80, 116), <<40, 58>>, IF on THEN 0 ELSE 2 * far, IF on THEN WHITE ELSE LIGHTGRAY), DrawThing(<<"heart", "gem", "sword", "star", "potion", "bomb", "key", "coin", "shield">>[i], x, y, IF on THEN 6 ELSE 4)>>) : i \in 1..n}, Say("left and right choose, up and down draw and drop")>>
```

## So much, and no more
A few points in each turn, and better ideas than points.

Every deed has a price, and what is left is gone at the end of the turn. Three points and five things to do is a whole genre.

Also: energy, action points, deck builder combat.

```tla
Window == [title |-> "So much, and no more", width |-> 640, height |-> 360, tps |-> 20]
Deeds == [z |-> [say |-> "strike: 6", cost |-> 1, hits |-> 6, guards |-> 0], x |-> [say |-> "guard: 5", cost |-> 1, hits |-> 0, guards |-> 5], c |-> [say |-> "smash: 15", cost |-> 2, hits |-> 15, guards |-> 0]]
VARIABLES power, foe, me, guard, turn
Init == power = 3 /\ foe = 60 /\ me = 30 /\ guard = 0 /\ turn = 1
Next == \E taps \in KeysPressed(DOMAIN Deeds \cup {"space"}) :
    LET can == {k \in taps \ {"space"} : Deeds[k].cost <= power} IN
    IF foe <= 0 \/ me <= 0 THEN "space" \in taps /\ power' = 3 /\ foe' = 60 /\ me' = 30 /\ guard' = 0 /\ turn' = 1
    ELSE IF "space" \in taps THEN power' = 3 /\ guard' = 0 /\ me' = me - Max(0, 5 + 2 * turn - guard) /\ turn' = turn + 1 /\ UNCHANGED foe
    ELSE IF can = {} THEN UNCHANGED <<power, foe, me, guard, turn>>
    ELSE LET d == Deeds[CHOOSE k \in can : TRUE] IN power' = power - d.cost /\ foe' = foe - d.hits /\ guard' = guard + d.guards /\ UNCHANGED <<me, turn>>
Won == foe <= 0
Draw == <<Room, DrawSolids({Rectangle(0, 260, 640, 100)}), DrawHero(160, 260, 1, "stand"), DrawBar(110, 210, 100, 10, me, 30, RED), DrawText(<<"guard", guard>>, 110, 180, 20, SKYBLUE), DrawThing("brute", 460, 224, -6), DrawBar(410, 170, 100, 10, foe, 60, RED), DrawText(<<"will hit for", 5 + 2 * turn>>, 390, 140, 20, ORANGE), [i \in 1..power |-> DrawCircle(30 + 30 * (i - 1), 60, 11, GOLD)],
          DrawText("z  strike 6        x  guard 5        c  smash 15 (two points)", 30, 290, 20, WHITE), Say(IF foe <= 0 THEN "won! space" ELSE IF me <= 0 THEN "lost. space" ELSE "space ends the turn")>>
AlwaysPaid == power \in 0..3
```

## Who is next?
The quick come more often, and all can see when.

Everybody has a time at which they come next. The smallest is now, and then waits as long as they are slow. Draw the coming ones in a row.

Also: initiative, turn order, timeline, speed.

```tla
Window == [title |-> "Who is next?", width |-> 640, height |-> 360, tps |-> 20]
Who == <<[name |-> "bird", wait |-> 3], [name |-> "slime", wait |-> 5], [name |-> "brute", wait |-> 8]>>
VARIABLE when
Init == when = <<3, 5, 8>>
First(w) == CHOOSE i \in DOMAIN w : \A j \in DOMAIN w : w[i] < w[j] \/ (w[i] = w[j] /\ i <= j)
After(w) == LET i == First(w) IN [j \in DOMAIN w |-> (IF j = i THEN w[j] + Who[j].wait ELSE w[j]) - w[i]]
RECURSIVE Row(_, _)
Row(w, n) == IF n = 0 THEN <<>> ELSE <<First(w)>> \o Row(After(w), n - 1)
Next == \E taps \in KeysPressed({"space", "x"}) :
    when' = IF "space" \in taps THEN After(when) ELSE IF "x" \in taps THEN [when EXCEPT ![First(when)] = @ + 6] ELSE when
Draw == <<Room, LET r == Row(when, 9) IN [i \in DOMAIN r |-> <<DrawRectangleRounded(Rectangle(20 + 68 * (i - 1), 60, 60, 60), 20, 6, IF i = 1 THEN GOLD ELSE <<80, 84, 130>>), DrawThing(Who[r[i]].name, 50 + 68 * (i - 1), 90, 3)>>], [i \in DOMAIN Who |-> DrawThing(Who[i].name, 160 * i, IF i = First(when) THEN 220 ELSE 250, 7)], Say("space: do it. x: wait, and come later")>>
```

## Six sides are better than four
On a board of six-sided cells, every neighbour is as far.

Two numbers for a place, six ways to step, and the distance is a sum. Every other row is moved by half a cell on the screen, and only there.

Also: hexagon grid, hex map, distance.

```tla
Window == [title |-> "Six sides are better than four", width |-> 640, height |-> 360, tps |-> 20]
Ways == {<<1, 0>>, <<-1, 0>>, <<0, 1>>, <<0, -1>>, <<1, -1>>, <<-1, 1>>}
Board == {<<q, r>> \in (-4..4) \X (-3..3) : Abs(q + r) <= 4}
Far(a, b) == (Abs(a[1] - b[1]) + Abs(a[2] - b[2]) + Abs((a[1] + a[2]) - (b[1] + b[2]))) \div 2
Spot(c) == <<320 + 52 * c[1] + 26 * c[2], 194 + 45 * c[2]>>
VARIABLES me, over
Init == me = <<0, 0>> /\ over = <<1, 0>>
Next == \E taps \in KeysPressed({"mouse_left"}), m \in MousePosition(640, 360) :
    LET c == CHOOSE c \in Board : \A d \in Board : Distance(Spot(c), m) <= Distance(Spot(d), m) IN over' = c /\ me' = IF "mouse_left" \in taps /\ Far(me, c) <= 2 THEN c ELSE me
Draw == <<Room, {DrawPoly(Spot(c), 6, 28, 30, IF c = over THEN GOLD ELSE IF Far(me, c) <= 2 THEN LIME ELSE <<90, 96, 150>>) : c \in Board}, DrawTextCentered(Far(me, over), Spot(over)[1], Spot(over)[2] - 10, 20, BLACK), Smooth("me", 150, DrawHero(Spot(me)[1], Spot(me)[2] + 14, 1, "stand")), Say("two steps at a time")>>
```

## Where can I go?
Show everything that can be reached, and what it costs.

Spread from the hero, cheapest first. Grass is one, wood is two, and water never. What is lit is what can be done, so nobody has to count.

Also: movement range, tactics, terrain cost, flood.

```tla
Window == [title |-> "Where can I go?", width |-> 640, height |-> 360, tps |-> 20]
Map == <<"................", "...tt......ww...", "...ttt....www...", "....tt....www...", "..........ww....", "...ww......tt...", "..www.....tttt..", "...w.......tt...", "................">>
Cost(c) == IF c \in CellsWith(Map, {"t"}) THEN 2 ELSE 1
Land == CellsWith(Map, {".", "t"})
Steps_ == 4
VARIABLES me, over, can      \* `can` is what is left on each cell, worked out once for each step
RECURSIVE Go(_, _)
Go(left, n) == IF n = 0 THEN left ELSE LET more == TLCEval({d \in (UNION {Beside(c) : c \in DOMAIN left}) \cap Land : \E c \in Beside(d) \cap DOMAIN left : left[c] >= Cost(d)})
                  Best(d) == LET ways == {left[c] - Cost(d) : c \in Beside(d) \cap DOMAIN left} \cup (IF d \in DOMAIN left THEN {left[d]} ELSE {}) IN CHOOSE v \in ways : \A u \in ways : u <= v
              IN  Go(TLCEval([d \in DOMAIN left \cup more |-> Best(d)]), n - 1)
Reach(c) == Go([d \in {c} |-> Steps_], Steps_)
Init == me = <<7, 5>> /\ over = <<7, 5>> /\ can = Reach(<<7, 5>>)
Next == \E taps \in KeysPressed({"mouse_left"}), m \in MousePosition(640, 360) : LET c == CellAt(m, 40)  go == "mouse_left" \in taps /\ c \in DOMAIN can IN over' = c /\ me' = (IF go THEN c ELSE me) /\ can' = IF go THEN Reach(c) ELSE can
Draw == <<ClearBackground(<<70, 140, 210>>), {DrawRectangleRec(CellRec(c, 40), IF Cost(c) = 2 THEN <<70, 140, 90>> ELSE <<130, 190, 130>>) : c \in Land}, {DrawThing("tree", c[1] * 40 - 20, c[2] * 40 - 22, 3) : c \in CellsWith(Map, {"t"})}, {DrawRectangleRec(CellRec(c, 40), <<255, 240, 140, 90>>) : c \in DOMAIN can}, IF over \in DOMAIN can THEN DrawTextCentered(can[over], over[1] * 40 - 20, over[2] * 40 - 32, 20, BLACK) ELSE <<>>, Smooth("me", 200, DrawHero(me[1] * 40 - 20, me[2] * 40 - 2, 1, "stand"))>>
```

## A handful of dice
Throw them all, keep the good ones, and throw again.

Three throws, and the choice between them is the game. The dice are honest here: each way that they can fall is as likely.

Also: dice, reroll, keep, poker dice.

```tla
Window == [title |-> "A handful of dice", width |-> 640, height |-> 360, tps |-> 20]
VARIABLES dice, kept, throws
Init == dice = <<1, 2, 3, 4, 5>> /\ kept = {} /\ throws = 0
Next == \E taps \in KeysPressed({"space", "1", "2", "3", "4", "5"}), a, b, c, d, e \in 1..6 :
    LET new == <<a, b, c, d, e>>  marks == {i \in 1..5 : ToString(i) \in taps}
    IN  IF "space" \in taps THEN (IF throws = 3 THEN throws' = 0 /\ kept' = {} /\ UNCHANGED dice ELSE throws' = throws + 1 /\ dice' = [i \in 1..5 |-> IF i \in kept THEN dice[i] ELSE new[i]] /\ UNCHANGED kept)
        ELSE kept' = (IF throws = 0 THEN {} ELSE (kept \ marks) \cup (marks \ kept)) /\ UNCHANGED <<dice, throws>>
Pips == <<{5}, {1, 9}, {1, 5, 9}, {1, 3, 7, 9}, {1, 3, 5, 7, 9}, {1, 3, 4, 6, 7, 9}>>
Count(v) == Cardinality({i \in 1..5 : dice[i] = v})
Draw == <<ClearBackground(DARKGREEN), [i \in 1..5 |-> LET x == 60 + 110 * (i - 1)  y == IF i \in kept THEN 190 ELSE 110 IN Smooth(<<"die", i>>, 120, <<DrawRectangleRounded(Rectangle(x, y, 80, 80), 20, 6, IF i \in kept THEN GOLD ELSE RAYWHITE), {DrawCircle(x + 18 + 22 * ((p - 1) % 3), y + 18 + 22 * ((p - 1) \div 3), 7, BLACK) : p \in Pips[dice[i]]}>>)],
          DrawTextCentered(IF throws = 0 THEN "" ELSE IF \E v \in 1..6 : Count(v) = 5 THEN "FIVE!" ELSE IF \E v \in 1..6 : Count(v) = 4 THEN "four alike" ELSE IF \E v, w \in 1..6 : Count(v) = 3 /\ Count(w) = 2 THEN "a full house" ELSE IF \E v \in 1..6 : Count(v) = 3 THEN "three alike" ELSE "", 320, 300, 30, WHITE), Say(IF throws = 3 THEN "space: begin again" ELSE "space throws, 1 to 5 keep")>>
Small == throws < 2
```

## Once more?
Take what you have, or go on and perhaps lose it all.

Two buttons, one die, and people will not leave the table. The bad side has to be rare enough to be forgotten.

Also: push your luck, press your luck, bust.

```tla
Window == [title |-> "Once more?", width |-> 640, height |-> 360, tps |-> 20]
VARIABLES pot, safe, last, turn
Init == pot = 0 /\ safe = 0 /\ last = 6 /\ turn = 0
Next == \E taps \in KeysPressed({"space", "x"}), d \in 1..6 :
    IF turn = 10 THEN (IF "space" \in taps THEN pot' = 0 /\ safe' = 0 /\ turn' = 0 /\ last' = 6 ELSE UNCHANGED <<pot, safe, last, turn>>)
    ELSE IF "x" \in taps /\ pot > 0 THEN safe' = safe + pot /\ pot' = 0 /\ turn' = turn + 1 /\ UNCHANGED last
    ELSE IF "space" \in taps THEN last' = d /\ pot' = (IF d = 1 THEN 0 ELSE pot + d) /\ turn' = (IF d = 1 THEN turn + 1 ELSE turn) /\ UNCHANGED safe ELSE UNCHANGED <<pot, safe, last, turn>>
Draw == <<ClearBackground(IF last = 1 /\ pot = 0 THEN <<90, 30, 40>> ELSE <<30, 70, 60>>), DrawRectangleRounded(Rectangle(270, 100, 100, 100), 20, 6, RAYWHITE), DrawTextCentered(last, 320, 120, 60, IF last = 1 THEN RED ELSE BLACK), DrawTextCentered(pot, 320, 220, 30 + Min(40, pot), GOLD), DrawText(<<"safe:", safe>>, 40, 320, 20, WHITE), DrawText(<<"turn", turn, "of 10">>, 480, 320, 20, WHITE), Say(IF turn = 10 THEN "the end. space" ELSE "space: once more. x: take it. a one takes all")>>
Effects == IF pot > 0 /\ pot' = 0 /\ safe' = safe THEN Shake(10, 300) ELSE <<>>
```

## Somebody to play against
Look at every answer to every answer, and take the best.

He wins if he can, stops you if he must, and otherwise plays every game to its end in his head. The checker plays them all as well, and has not beaten him. Leave a little chance in it, or nobody will play twice.

Also: minimax, AI opponent, tic-tac-toe, noughts and crosses.

```tla
Window == [title |-> "Somebody to play against", width |-> 640, height |-> 360, tps |-> 20]
Lines == {{1, 2, 3}, {4, 5, 6}, {7, 8, 9}, {1, 4, 7}, {2, 5, 8}, {3, 6, 9}, {1, 5, 9}, {3, 5, 7}}
Has(s) == \E l \in Lines : l \subseteq s
VARIABLES mine, his, wait, at
RECURSIVE Value(_, _)
\* How good it is for whoever has `me` and is to move: 1 wins, 0 is even, -1 loses.
Value(me, you) ==
    LET free == TLCEval(1..9 \ (me \cup you))  wins == TLCEval({c \in free : Has(me \cup {c})})  musts == TLCEval({c \in free : Has(you \cup {c})}) IN
    IF free = {} THEN 0 ELSE IF wins # {} THEN 1
    ELSE LET vs == TLCEval({-Value(you, TLCEval(me \cup {c})) : c \in IF musts = {} THEN free ELSE {CHOOSE c \in musts : TRUE}}) IN CHOOSE v \in vs : \A u \in vs : u <= v
Best ==
    LET free == 1..9 \ (mine \cup his)  wins == {c \in free : Has(his \cup {c})}  musts == {c \in free : Has(mine \cup {c})} IN
    IF wins # {} THEN wins ELSE IF musts # {} THEN musts ELSE IF Cardinality(free) = 8 THEN (IF 5 \in free THEN {5} ELSE {1, 3, 7, 9})
    ELSE LET worth == TLCEval([c \in free |-> Value(mine, his \cup {c})]) IN {c \in free : \A d \in free : worth[c] <= worth[d]}
Over == Has(mine) \/ Has(his) \/ mine \cup his = 1..9
Init == mine = {} /\ his = {} /\ wait = 0 /\ at = 5
Next == \E taps \in KeysPressed({"left", "right", "up", "down", "space"}) :
    IF wait > 1 THEN wait' = wait - 1 /\ UNCHANGED <<mine, his, at>>
    ELSE IF wait = 1 THEN wait' = 0 /\ UNCHANGED <<mine, at>> /\ \E b \in Best : his' = his \cup {b}
    ELSE IF "space" \notin taps THEN at' = 1 + Clamp(((at - 1) % 3) + Axis(taps, "left", "right"), 0, 2) + 3 * Clamp(((at - 1) \div 3) + Axis(taps, "up", "down"), 0, 2) /\ UNCHANGED <<mine, his, wait>>
    ELSE IF Over THEN mine' = {} /\ his' = {} /\ UNCHANGED <<wait, at>>
    ELSE IF at \in mine \cup his THEN UNCHANGED <<mine, his, wait, at>>
    ELSE mine' = mine \cup {at} /\ UNCHANGED <<his, at>> /\ wait' = IF Has(mine') \/ mine' \cup his = 1..9 THEN 0 ELSE 8
Draw == <<Room, {LET x == 220 + 100 * ((c - 1) % 3)  y == 95 + 100 * ((c - 1) \div 3) IN <<DrawRectangleRounded(Rectangle(x - 46, y - 46, 92, 92), 16, 6, IF c = at THEN <<120, 126, 190>> ELSE <<80, 84, 130>>), IF c \in mine THEN DrawThing("star", x, y, 8) ELSE IF c \in his THEN DrawThing("skull", x, y, 8) ELSE <<>>>> : c \in 1..9}, Say(IF Has(his) THEN "he has it. space" ELSE IF Over THEN "nobody. space" ELSE "arrows, and space. can you win?")>>
AlwaysTheEqual == ~Has(mine)
```

## Both at once
Each chooses without knowing, and then it is shown.

Stone, paper and scissors is a whole theory in three words. Let him remember what you like, and it is a mind that you play against.

Also: rock paper scissors, simultaneous, prediction.

```tla
Window == [title |-> "Both at once", width |-> 640, height |-> 360, tps |-> 20]
What == <<"shield", "potion", "sword">>      \* each beats the one after it, and the last the first
VARIABLES me, he, score, liked
Init == me = 0 /\ he = 0 /\ score = <<0, 0>> /\ liked = <<0, 0, 0>>
Often == CHOOSE i \in 1..3 : \A j \in 1..3 : liked[i] >= liked[j]
Beats(a, b) == b = (a % 3) + 1
Next == \E taps \in KeysPressed({"1", "2", "3"}), any \in 1..3, clever \in BOOLEAN :
    LET n == IF "1" \in taps THEN 1 ELSE IF "2" \in taps THEN 2 ELSE 3  h == IF clever THEN ((Often + 1) % 3) + 1 ELSE any IN
    IF taps = {} THEN UNCHANGED <<me, he, score, liked>> ELSE me' = n /\ he' = h /\ liked' = [liked EXCEPT ![n] = Min(@ + 1, 20)] /\ score' = IF Beats(n, h) THEN <<score[1] + 1, score[2]>> ELSE IF Beats(h, n) THEN <<score[1], score[2] + 1>> ELSE score
Draw == <<Room, DrawHero(100, 240, 1, "stand"), DrawThing("brute", 540, 210, -5), IF me = 0 THEN <<>> ELSE <<DrawThing(What[me], 220, 200, 10), DrawThing(What[he], 420, 200, 10), DrawTextCentered(IF Beats(me, he) THEN ">" ELSE IF Beats(he, me) THEN "<" ELSE "=", 320, 170, 60, GOLD)>>, DrawTextCentered(ToString(score[1]) \o " : " \o ToString(score[2]), 320, 60, 40, WHITE), DrawText("1 shield    2 potion    3 sword", 140, 310, 20, WHITE), Say("he remembers what you like")>>
Small == score[1] + score[2] < 4
```

## Take one, and pass them on
What you leave, the other gets.

Choosing is then two questions at once: what do I need, and what must he not have? The checker sees that nothing is had twice.

Also: drafting, set collection, opponent.

```tla
Window == [title |-> "Take one, and pass them on", width |-> 640, height |-> 360, tps |-> 20]
Worth == [coin |-> 1, gem |-> 3, star |-> 5, sword |-> 2, shield |-> 2, key |-> 1, potion |-> 2]      \* and a sword with a shield is worth 4 more
VARIABLES table, mine, his, at
All == <<"coin", "gem", "star", "sword", "shield", "key", "potion">>
Init == table = All /\ mine = <<>> /\ his = <<>> /\ at = 1
Without(s, i) == SubSeq(s, 1, i - 1) \o SubSeq(s, i + 1, Len(s))
RECURSIVE Sum(_)
Sum(s) == IF s = <<>> THEN 0 ELSE Worth[Head(s)] + Sum(Tail(s))
Score(s) == Sum(s) + 4 * One({"sword", "shield"} \subseteq Range(s))
Next == \E taps \in KeysPressed({"left", "right", "space"}) :
    IF table = <<>> THEN (IF "space" \in taps THEN table' = All /\ mine' = <<>> /\ his' = <<>> /\ at' = 1 ELSE UNCHANGED <<table, mine, his, at>>)
    ELSE IF "space" \notin taps THEN at' = Clamp(at + Axis(taps, "left", "right"), 1, Len(table)) /\ UNCHANGED <<table, mine, his>>
    ELSE LET left == Without(table, at)  best == {i \in DOMAIN left : \A j \in DOMAIN left : Score(Append(his, left[i])) >= Score(Append(his, left[j]))} IN
         mine' = Append(mine, table[at]) /\ at' = 1 /\ IF left = <<>> THEN table' = left /\ UNCHANGED his ELSE LET i == CHOOSE i \in best : TRUE IN table' = Without(left, i) /\ his' = Append(his, left[i])
Draw == <<Room, [i \in DOMAIN table |-> <<DrawRectangleRounded(Rectangle(28 + 86 * (i - 1), 130, 76, 90), 16, 6, IF i = at THEN GOLD ELSE <<80, 84, 130>>), DrawThing(table[i], 66 + 86 * (i - 1), 165, 5), DrawTextCentered(Worth[table[i]], 66 + 86 * (i - 1), 194, 20, WHITE)>>], [i \in DOMAIN mine |-> DrawThing(mine[i], 60 + 60 * i, 290, 4)], DrawText(<<"you", Score(mine)>>, 20, 320, 20, LIME), [i \in DOMAIN his |-> DrawThing(his[i], 60 + 60 * i, 80, 4)], DrawText(<<"he", Score(his)>>, 20, 100, 20, RED), Say(IF table = <<>> THEN "space: again" ELSE "sword and shield are worth four more together")>>
AlwaysOnce == Cardinality(Range(table) \cup Range(mine) \cup Range(his)) = Len(table) + Len(mine) + Len(his)
```

## Take the square
Where more of yours stand, it is yours.

Counting neighbours is all, and there are front lines, encirclements and regrets.

Also: area control, territory, flipping.

```tla
Window == [title |-> "Take the square", width |-> 640, height |-> 360, tps |-> 20]
N == 6
VARIABLES board, turn, at
Init == board = [c \in Cells(N, N) |-> 0] /\ turn = 1 /\ at = <<3, 3>>
Next == \E taps \in KeysPressed(DOMAIN Toward \cup {"space"}) :
    /\ at' = <<Clamp(at[1] + Axis(taps, "left", "right"), 1, N), Clamp(at[2] + Axis(taps, "up", "down"), 1, N)>>
    /\ IF "space" \notin taps \/ board[at] # 0 THEN UNCHANGED <<board, turn>>
       ELSE LET put == [board EXCEPT ![at] = turn]  Mine(c) == Cardinality({d \in Beside(c) \cap Cells(N, N) : put[d] = turn})
                taken == {c \in Beside(at) \cap Cells(N, N) : put[c] = 3 - turn /\ Mine(c) >= 2} IN board' = [c \in Cells(N, N) |-> IF c \in taken THEN turn ELSE put[c]] /\ turn' = 3 - turn
Count(p) == Cardinality({c \in Cells(N, N) : board[c] = p})
Draw == <<Room, {DrawRectangleRounded(Rectangle(136 + 50 * c[1], 50 * c[2] - 8, 46, 46), 20, 4, <<<<80, 84, 130>>, RED, SKYBLUE>>[board[c] + 1]) : c \in Cells(N, N)}, DrawRectangleLinesEx(Rectangle(133 + 50 * at[1], 50 * at[2] - 11, 52, 52), 3, IF turn = 1 THEN PINK ELSE WHITE), DrawText(Count(1), 80, 160, 50, RED), DrawText(Count(2), 540, 160, 50, SKYBLUE), Say("two at one keyboard: arrows and space. two beside it take it")>>
```
