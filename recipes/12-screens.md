# Screens

Take away whatever stands between wanting to play and playing.

## The bar that empties twice
You see how much that blow has cost.

What is left goes down at once. What was lost stays for a moment, paler, and then runs out. A new blow makes it wait again, so a row of blows is one great piece.

Also: health bar, damage lag, double bar, boss bar.

```tla
With == 1
VARIABLES hp, pale, wait
Init == hp = 100 /\ pale = 100 /\ wait = 0
Next == \E taps \in KeysPressed({"space"}), d \in {8, 14, 22} :
    IF "space" \in taps THEN hp' = (IF hp = 0 THEN 100 ELSE Max(0, hp - d)) /\ pale' = (IF hp = 0 THEN 100 ELSE pale) /\ wait' = 24
    ELSE UNCHANGED hp /\ wait' = Max(0, wait - 1) /\ pale' = IF wait > 0 THEN pale ELSE Max(hp, pale - 2)
Draw == <<Room, DrawThing("brute", 320, 220, 9), DrawBar(170, 90, 300, 20, 0, 100, RED), IF With = 1 THEN DrawRectangle(170, 90, 3 * pale, 20, <<255, 220, 200>>) ELSE <<>>, DrawRectangle(170, 90, 3 * hp, 20, RED), Say("space strikes, more or less hard")>>
AlwaysBehind == pale >= hp
```

## It is written on him
You never look away from the fight.

How much is left, how far it is loaded: on the hero or at his feet, and not in a corner. Whatever is looked at more than once in ten seconds belongs there.

Also: diegetic interface, HUD, charge ring.

```tla
VARIABLES x, heat
Init == x = 320 /\ heat = 0
Next == \E keys \in KeysDown({"left", "right", "space"}) : x' = Clamp(x + 4 * Axis(keys, "left", "right"), 30, 610) /\ heat' = Clamp(heat + (IF "space" \in keys THEN 2 ELSE -1), 0, 200)
Draw == <<Room, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawRing(<<x, 280>>, 34, 39, -90, -90 + (360 * heat) \div 200, 30, <<255, 220 - heat, 60>>), DrawHero(x + (IF heat > 150 THEN (heat % 3) - 1 ELSE 0), 300, 1, "stand"), IF heat > 150 THEN DrawHeroShape(x, 300, 1, "stand", <<255, 60, 40, heat - 60>>) ELSE <<>>, DrawText("heat", 570, 40, 10, GRAY), DrawBar(570, 54, 50, 5, heat, 200, GRAY), Say("hold space. which of the two do you look at?")>>
```

## Known by its shadow
What it is can be told from its outline.

Fill everything with black. If two of them are the same, draw one of them again. Round for friends, pointed for foes, and square for things.

Also: silhouette, readability, character design.

```tla
VARIABLE dark
Init == dark = TRUE
Next == \E taps \in KeysPressed({"space"}) : dark' = IF "space" \in taps THEN ~dark ELSE dark
Names == <<"slime", "bat", "brute", "ghost", "bird", "fish", "heart", "key", "potion", "sword", "bomb", "chest">>
Draw == <<ClearBackground(RAYWHITE), [i \in DOMAIN Names |-> IF dark THEN DrawShape(Names[i], 80 + 96 * ((i - 1) % 6), 120 + 120 * ((i - 1) \div 6), 5, BLACK) ELSE DrawThing(Names[i], 80 + 96 * ((i - 1) % 6), 120 + 120 * ((i - 1) \div 6), 5)], Say("space puts on the light")>>
```

## Loud, soft and still
The eye goes first to what matters.

Three steps of strength: what is played with, what helps, and what is only there. The switch gives everything the same, and then look for the hero.

Also: contrast, visual hierarchy, saturation.

```tla
With == 1
VARIABLE x
Init == x = 200
Next == \E keys \in KeysDown({"left", "right"}) : x' = Clamp(x + 4 * Axis(keys, "left", "right"), 20, 620)
Soft(name, a, b, s) == IF With = 1 THEN DrawShape(name, a, b, s, <<132, 196, 196>>) ELSE DrawThing(name, a, b, s)
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), {Soft(<<"tree", "bush", "crate", "flag", "torch">>[1 + (i % 5)], 45 * i, 262 + 4 * (i % 5), 6) : i \in 1..14}, DrawThing("slime", 460, 284, 4), DrawHero(x, 300, 1, "stand"), Say("where are you, and who is dangerous?")>>
```

## He tells you his plan
You see what will happen, and what your move would do.

Over each foe, what he does next and how much. Then losing is your decision and not bad luck. Keep one thing hidden, or it is arithmetic.

Also: intent, enemy preview, turn-based, deterministic combat.

```tla
VARIABLES hp, plan, block, foe
Init == hp = 30 /\ foe = 40 /\ block = 0 /\ plan \in {-8, -14, 6}
Next == \E taps \in KeysPressed({"z", "x"}), n \in {-8, -14, 6} :
    IF taps = {} THEN UNCHANGED <<hp, plan, block, foe>>
    ELSE LET strikes == "z" \in taps  guard == IF strikes THEN 0 ELSE 12 IN
         foe' = (IF foe <= 0 \/ hp <= 0 THEN 40 ELSE Min(40, foe - (IF strikes THEN 9 ELSE 0) + (IF plan > 0 THEN plan ELSE 0))) /\ hp' = (IF foe <= 0 \/ hp <= 0 THEN 30 ELSE hp + Min(0, plan + guard)) /\ block' = guard /\ plan' = n
Draw == <<Room, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(180, 300, 1, IF hp <= 0 THEN "hurt" ELSE "stand"), DrawBar(130, 320, 100, 10, hp, 30, RED), DrawThing("brute", 460, 264, -6), DrawBar(410, 320, 100, 10, foe, 40, RED),
          IF plan < 0 THEN <<DrawThing("sword", 440, 180, 5), DrawText(-plan, 470, 165, 30, RED)>> ELSE <<DrawThing("heart", 440, 180, 5), DrawText(plan, 470, 165, 30, LIME)>>, Say("z strikes for 9, x blocks 12")>>
Effects == IF hp' < hp THEN Shake(hp - hp', 200) ELSE <<>>
```

## Take it back
A mistake costs nothing, and so you dare.

Keep every state in a sequence, and go back along it. In puzzles without end, in battles once. Never after something hidden has been shown.

Also: undo, rewind, puzzle, tower of Hanoi.

```tla
VARIABLES board, past
Init == board = <<<<3, 2, 1>>, <<>>, <<>>>> /\ past = <<>>
Held == {<<a, b>> \in (1..3) \X (1..3) : a # b}
Keys == [q |-> <<1, 2>>, w |-> <<1, 3>>, a |-> <<2, 1>>, s |-> <<2, 3>>, z |-> <<3, 1>>, x |-> <<3, 2>>]
Can(m) == board[m[1]] # <<>> /\ (board[m[2]] = <<>> \/ board[m[2]][Len(board[m[2]])] > board[m[1]][Len(board[m[1]])])
Next == \E taps \in KeysPressed(DOMAIN Keys \cup {"space"}) :
    IF "space" \in taps /\ past # <<>> THEN board' = past[Len(past)] /\ past' = SubSeq(past, 1, Len(past) - 1)
    ELSE LET ways == {k \in taps \ {"space"} : Can(Keys[k])} IN IF ways = {} THEN UNCHANGED <<board, past>>
         ELSE LET m == Keys[CHOOSE k \in ways : TRUE]  top == board[m[1]][Len(board[m[1]])] IN
              past' = Append(past, board) /\ board' = [board EXCEPT ![m[1]] = SubSeq(@, 1, Len(@) - 1), ![m[2]] = Append(@, top)]
Won == Len(board[3]) = 3
Draw == <<Room, {<<DrawRectangle(120 + 200 * (p - 1) - 4, 120, 8, 160, BROWN), [i \in DOMAIN board[p] |-> DrawRectangleRounded(Rectangle(120 + 200 * (p - 1) - 24 * board[p][i], 280 - 30 * i, 48 * board[p][i], 28), 50, 6, <<RED, GOLD, LIME>>[board[p][i]])]>> : p \in 1..3}, DrawRectangle(20, 280, 600, 10, BROWN), {DrawTextCentered(<<"q  w", "a  s", "z  x">>[p], 200 * p - 80, 300, 20, GRAY) : p \in 1..3}, DrawText(<<"moves", Len(past)>>, 520, 334, 20, WHITE), Say("all to the right. space takes it back")>>
AlwaysInOrder == \A p \in 1..3 : \A i \in 1..(Len(board[p]) - 1) : board[p][i] > board[p][i + 1]
Small == Len(past) < 8
```

## A menu that is nice to touch
Even the pause is a part of the game.

What is chosen comes forward, with a small sound, and the last choice is remembered. Under a sixth of a second, for whoever knows the way.

Also: main menu, pause menu, focus, buttons.

```tla
Items == <<"go on", "sound", "controls", "leave">>
VARIABLES at, push
Init == at = 1 /\ push = 0
Next == \E taps \in KeysPressed({"up", "down", "space"}) : at' = Wrap(at + Axis(taps, "up", "down"), 1, 5) /\ push' = IF "space" \in taps THEN 14 ELSE Max(0, push - 1)
Draw == <<Night, [i \in DOMAIN Items |-> Smooth(<<"item", i>>, 110, <<DrawRectangleRounded(Rectangle(IF i = at THEN 90 + push ELSE 60, 44 + 72 * i - 60 + 20, IF i = at THEN 330 ELSE 280, 54), 30, 6, IF i = at THEN GOLD ELSE <<60, 64, 110>>), DrawText(Items[i], IF i = at THEN 120 + push ELSE 84, 58 + 72 * i - 60 + 20, 30, IF i = at THEN BLACK ELSE WHITE)>>)], DrawHero(520, 260, -1, IF push > 0 THEN "jump" ELSE "stand"), Say("up, down, space")>>
Sound == IF at' # at THEN PlayToneEx("sine", 500 + 60 * at', 520 + 60 * at', 40, 40) ELSE IF push' = 14 THEN PlayToneEx("square", 500, 900, 110, 30) ELSE <<>>
```

## Words above the head
A talk with answers, and it remembers what you said.

A conversation is a graph: each line has answers, and each answer goes on to a line. Then the checker can tell you which lines nobody will ever hear.

Also: dialogue tree, conversation, branching, speech bubble.

```tla
Talk == [ hello |-> [say |-> "Are you here for the dragon?", to |-> <<<<"yes", "brave">>, <<"which dragon?", "which">>>>],
          which |-> [say |-> "The one behind you.", to |-> <<<<"oh.", "brave">>, <<"very funny", "bye">>>>],
          brave |-> [say |-> "Then take this. You will need it.", to |-> <<<<"thank you", "bye">>, <<"what is it?", "what">>>>],
          what  |-> [say |-> "Nobody knows. It hums.", to |-> <<<<"...", "bye">>>>], bye |-> [say |-> "Good luck.", to |-> <<<<"(again)", "hello">>>>] ]
VARIABLES line, at, has
Init == line = "hello" /\ at = 1 /\ has = FALSE
Next == \E taps \in KeysPressed({"up", "down", "space"}) :
    IF "space" \in taps THEN line' = Talk[line].to[at][2] /\ at' = 1 /\ has' = (has \/ line = "brave")
    ELSE at' = Clamp(at + Axis(taps, "up", "down"), 1, Len(Talk[line].to)) /\ UNCHANGED <<line, has>>
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(160, 300, 1, "stand"), DrawThing("ghost", 460, 270, 6), DrawRectangleRounded(Rectangle(220, 50, 400, 60), 30, 6, WHITE), DrawText(Talk[line].say, 236, 70, 20, BLACK), DrawTriangle(<<440, 108>>, <<470, 108>>, <<456, 136>>, WHITE),
          [i \in DOMAIN Talk[line].to |-> DrawText(Talk[line].to[i][1], 40, 140 + 30 * i, 20, IF i = at THEN MAROON ELSE DARKGRAY)], IF has THEN DrawThing("gem", 160, 240, 4) ELSE <<>>, Say("up, down, space")>>
```

## A bag with squares
Things have a place, and can be moved.

Take one up, put it down, and what was there comes into the hand. A swap needs no empty square, and nothing can be lost. The checker counts.

Also: inventory grid, slots, swap.

```tla
VARIABLES bag, hand, at
Init == bag = [i \in 1..15 |-> IF i \in {1, 4, 5, 9, 12} THEN <<"sword", "coin", "coin", "key", "gem", "bomb", "coin", "coin", "potion", "coin", "coin", "shield">>[i] ELSE ""] /\ hand = "" /\ at = 1
Next == \E taps \in KeysPressed({"left", "right", "up", "down", "space"}) :
    /\ at' = Clamp(at + Axis(taps, "left", "right") + 5 * Axis(taps, "up", "down"), 1, 15)
    /\ IF "space" \in taps THEN hand' = bag[at] /\ bag' = [bag EXCEPT ![at] = hand] ELSE UNCHANGED <<bag, hand>>
Square(i) == <<150 + 80 * ((i - 1) % 5), 90 + 80 * ((i - 1) \div 5)>>
Draw == <<Room, {<<DrawRectangleRounded(Rectangle(Square(i)[1] - 36, Square(i)[2] - 36, 72, 72), 20, 6, IF i = at THEN GOLD ELSE <<80, 84, 130>>), IF bag[i] = "" THEN <<>> ELSE DrawThing(bag[i], Square(i)[1], Square(i)[2], 5)>> : i \in 1..15}, IF hand = "" THEN <<>> ELSE Smooth("hand", 80, DrawThing(hand, Square(at)[1] + 16, Square(at)[2] - 20, 6)), Say("arrows, and space to take and to put")>>
AlwaysFive == Cardinality({i \in 1..15 : bag[i] # ""}) + One(hand # "") = 5
```

## A wheel of choices
Eight things, one hand, and no looking.

Hold a key, point somewhere, and let go. A direction is learnt by the hand in a day, and a list never is. Let time go slowly meanwhile.

Also: radial menu, weapon wheel.

```tla
What == <<"sword", "shield", "bomb", "potion", "key", "star">>
VARIABLES open, has, aim
Init == open = FALSE /\ has = 1 /\ aim = 0
Next == \E keys \in KeysDown({"space"}), m \in MousePosition(640, 360) :
    LET near == {i \in 1..6 : \A j \in 1..6 : Distance(Polar(<<320, 190>>, 60 * i - 150, 100), m) <= Distance(Polar(<<320, 190>>, 60 * j - 150, 100), m)}
        on == "space" \in keys
    IN  open' = on /\ aim' = (IF on THEN CHOOSE i \in near : TRUE ELSE 0) /\ has' = IF open /\ ~on /\ aim > 0 THEN aim ELSE has
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(100, 300, 1, "stand"), DrawThing(What[has], 140, 276, 4), IF open THEN <<DrawRectangle(0, 0, 640, 360, <<0, 0, 0, 120>>), {<<DrawCircleSector(<<320, 190>>, IF i = aim THEN 150 ELSE 135, 60 * i - 178, 60 * i - 122, 12, IF i = aim THEN GOLD ELSE <<80, 84, 130>>), DrawThing(What[i], Polar(<<320, 190>>, 60 * i - 150, 96)[1], Polar(<<320, 190>>, 60 * i - 150, 96)[2], 5)>> : i \in 1..6}>> ELSE <<>>, Say("hold space, point with the mouse, let go")>>
```

## A shadow that goes round
How long until it can be used again, without a number.

A dark slice over the picture, getting smaller, and a flash when it is gone. The eye reads it from the corner.

Also: cooldown sweep, ability icons, hotbar.

```tla
Wait == <<60, 180, 400>>
Keys == <<"z", "x", "c">>
VARIABLE left
Init == left = <<0, 0, 0>>
Next == \E taps \in KeysPressed({"z", "x", "c"}) : left' = [i \in 1..3 |-> IF left[i] = 0 /\ Keys[i] \in taps THEN Wait[i] + 6 ELSE Max(0, left[i] - 1)]
Draw == <<Room, [i \in 1..3 |-> LET x == 170 + 150 * (i - 1) IN <<DrawCircle(x, 190, 52, IF left[i] \in 1..6 THEN WHITE ELSE <<90, 96, 150>>), DrawThing(<<"sword", "bomb", "star">>[i], x, 190, 7), IF left[i] > 6 THEN DrawCircleSector(<<x, 190>>, 52, -90, -90 + (360 * (left[i] - 6)) \div Wait[i], 36, <<0, 0, 0, 170>>) ELSE <<>>, DrawTextCentered(Keys[i], x, 256, 20, GOLD)>>], Say("z, x, c")>>
```

## News in the corner
It comes, it can be read, and it goes, and it asks for nothing.

Keep a line of messages, show three at most, and let each go by itself. Whatever needs an answer does not belong here.

Also: toast, notification, log.

```tla
Texts == <<"You found a key", "Saved", "The bridge is open", "It begins to rain", "Somebody is watching you">>
VARIABLES news, n
Init == news = <<>> /\ n = 0
Next == \E taps \in KeysPressed({"space"}) :
    LET old == SelectSeq([i \in DOMAIN news |-> [news[i] EXCEPT !.t = IF i <= 3 THEN @ + 1 ELSE @]], LAMBDA a : a.t < 150)
    IN  IF "space" \in taps /\ Len(old) < 8 THEN news' = Append(old, [id |-> n, say |-> Texts[1 + (n % 5)], t |-> 0]) /\ n' = (n + 1) % 1000 ELSE news' = old /\ UNCHANGED n
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(120, 300, 1, "stand"), [i \in 1..Min(3, Len(news)) |-> LET a == news[i]  x == IF a.t < 12 THEN EaseOut(640, 330, a.t, 12) ELSE IF a.t > 135 THEN EaseIn(330, 640, a.t - 135, 15) ELSE 330 IN Smooth(<<"news", a.id>>, 120, <<DrawRectangleRounded(Rectangle(x, 4 + 46 * i, 300, 38), 30, 6, <<28, 30, 52, 230>>), DrawText(a.say, x + 16, 13 + 46 * i, 20, WHITE)>>)], Say("space sends one")>>
```

## The map that you have seen
Dark where you never were, pale where you were, bright where you are.

Two sets: what can be seen now, and what has ever been. The second only grows.

Also: fog of war, exploration, map reveal.

```tla
Window == [title |-> "The map that you have seen", width |-> 640, height |-> 360, tps |-> 10]
VARIABLES me, seen
Near(c) == {d \in Cells(16, 9) : Distance(c, d) <= 2}
Init == me = <<3, 5>> /\ seen = Near(<<3, 5>>)
Next == \E keys \in KeysDown(DOMAIN Toward) :
    LET to == <<Clamp(me[1] + Axis(keys, "left", "right"), 1, 16), Clamp(me[2] + Axis(keys, "up", "down"), 1, 9)>> IN me' = to /\ seen' = seen \cup Near(to)
What(c) == LET n == Scatter(c[1] * 17 + c[2] * 5) IN IF n < 12 THEN "tree" ELSE IF n < 16 THEN "chest" ELSE IF n < 24 THEN "bush" ELSE ""
Draw == <<ClearBackground(<<18, 18, 34>>), {LET now == c \in Near(me) IN <<DrawRectangleRec(CellRec(c, 40), IF now THEN <<112, 176, 120>> ELSE <<58, 84, 82>>), IF What(c) = "" THEN <<>> ELSE IF now THEN DrawThing(What(c), c[1] * 40 - 20, c[2] * 40 - 20, 3) ELSE DrawShape(What(c), c[1] * 40 - 20, c[2] * 40 - 20, 3, <<40, 62, 62>>)>> : c \in seen}, Smooth("me", 100, DrawHero(me[1] * 40 - 20, me[2] * 40 - 2, 1, "stand"))>>
AlwaysSeesItself == me \in seen
```

## Three, two, one
A moment to put your hands in place.

Before a race and after a pause. Let each number come large and shrink, and let the last word be longer.

Also: countdown, ready set go, race start.

```tla
VARIABLES t, x
Init == t = 0 /\ x = 60
Next == \E keys \in KeysDown({"right"}), taps \in KeysPressed({"space"}) :
    IF "space" \in taps THEN t' = 0 /\ x' = 60 ELSE t' = Min(400, t + 1) /\ x' = IF t > 180 /\ "right" \in keys THEN Min(600, x + 6) ELSE x
Draw == LET n == t \div 60  a == t % 60 IN <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawThing("car", x, 286, 5), IF n < 3 THEN DrawTextCentered(3 - n, 320, 150 - (90 - a) \div 2, 150 - a, <<255, 255, 255, 255 - 3 * a>>) ELSE IF t < 230 THEN DrawTextCentered("go!", 320, 110, 90, GOLD) ELSE <<>>, Say("right drives, space again")>>
Sound == IF t' \in {1, 61, 121} THEN PlayToneEx("square", 440, 440, 120, 30) ELSE IF t' = 181 THEN PlayToneEx("square", 880, 880, 450, 35) ELSE <<>>
```

## How loud?
A slider answers with what it changes.

Play the sound at the loudness that was chosen, at once. The best setting is the one that needs no number.

Also: settings, volume slider, options.

```tla
VARIABLES at, level
Init == at = 1 /\ level = <<60, 40, 80>>
Next == \E taps \in KeysPressed({"up", "down", "left", "right"}) : at' = Clamp(at + Axis(taps, "up", "down"), 1, 3) /\ level' = [level EXCEPT ![at] = Clamp(@ + 10 * Axis(taps, "left", "right"), 0, 100)]
Draw == <<Room, [i \in 1..3 |-> <<DrawText(<<"voices", "music", "blows">>[i], 80, 40 + 70 * i, 30, IF i = at THEN GOLD ELSE WHITE), DrawBar(240, 48 + 70 * i, 300, 12, level[i], 100, IF i = at THEN GOLD ELSE GRAY), DrawCircle(240 + 3 * level[i], 54 + 70 * i, 14, WHITE)>>], Say("arrows")>>
Sound == IF level' = level THEN <<>> ELSE CASE at = 1 -> PlayToneEx("square", 380, 320, 160, level'[1]) [] at = 2 -> PlayToneEx("triangle", 523, 523, 300, level'[2]) [] OTHER -> PlayToneEx("noise", 600, 90, 180, level'[3])
```
