------------------------------ MODULE Defence -------------------------------
(* They walk the road. Build towers beside it with the coins you have.     *)
EXTENDS Studio, Grid

CONSTANTS Map, Waves     \* how many walkers come
VARIABLES towers, walkers,     \* <<how far along the road, health>> of each
          coins, left,         \* to come
          lives, hand, clock
vars == <<towers, walkers, coins, left, lives, hand, clock>>

\* The road goes from 1 to 9 and on through the letters. Towers go on the dots.
Big   == << "..........", ".123......", "...4..bcd.", "...5..a.e.", "...6789.fg", ".........." >>
Small == << ".....", "12345", "....." >>
Order == <<"1","2","3","4","5","6","7","8","9","a","b","c","d","e","f","g">>
Cols  == Len(Map[1])
Rows  == Len(Map)
Road  == LET cell(ch) == CellsWith(Map, {ch})
             n        == Cardinality({i \in DOMAIN Order : cell(Order[i]) # {}})
         IN  [i \in 1..n |-> CHOOSE c \in cell(Order[i]) : TRUE]
Px    == 56
Price == 3
Tough == 3      \* the health of a walker
Window == [title |-> "Defence", width |-> Cols * Px, height |-> Rows * Px + 40, tps |-> 20]
Won   == left = 0 /\ walkers = {} /\ lives > 0
Over  == Won \/ lives = 0

Init == /\ towers = {} /\ walkers = {} /\ coins = 2 * Price /\ left = Waves /\ lives = 3
        /\ hand = <<Cols \div 2, Rows>> /\ clock = 0

\* Every eighth tick they take a step, after each tower has shot at one that is beside it or touches its corner.
Hit(w)  == Cardinality({t \in towers : Road[w[1]] \in Around(t)})
March ==
    LET hurt  == {<<w[1], w[2] - Hit(w)>> : w \in walkers}
        alive == {w \in hurt : w[2] > 0}
        gone  == {w \in alive : w[1] = Len(Road)}
    IN  /\ walkers' = {<<w[1] + 1, w[2]>> : w \in alive \ gone} \cup (IF left > 0 /\ clock = 7 THEN {<<1, Tough>>} ELSE {})
        /\ left' = IF left > 0 /\ clock = 7 THEN left - 1 ELSE left
        /\ coins' = coins + Cardinality(walkers) - Cardinality(alive)
        /\ lives' = Max(0, lives - Cardinality(gone))
        /\ UNCHANGED <<towers, hand>>

Do(taps) ==
    /\ IF "space" \in taps /\ coins >= Price /\ hand \in CellsWith(Map, {"."}) \ towers
       THEN towers' = towers \cup {hand} /\ coins' = coins - Price
       ELSE UNCHANGED <<towers, coins>>
    /\ hand' = LET dx == (IF "right" \in taps THEN 1 ELSE 0) - (IF "left" \in taps THEN 1 ELSE 0)
                   dy == (IF "down" \in taps THEN 1 ELSE 0) - (IF "up" \in taps THEN 1 ELSE 0)
               IN  <<Clamp(hand[1] + dx, 1, Cols), Clamp(hand[2] + dy, 1, Rows)>>
    /\ UNCHANGED <<walkers, left, lives>>

Again == /\ towers' = {} /\ walkers' = {} /\ coins' = 2 * Price /\ left' = Waves /\ lives' = 3
         /\ hand' = <<Cols \div 2, Rows>> /\ clock' = 0

Next ==
    \E taps \in KeysPressed(DOMAIN Toward \cup {"space"}) :
        IF Over THEN "space" \in taps /\ Again
        ELSE /\ clock' = (clock + 1) % 8
             /\ IF clock = 7 THEN March ELSE Do(taps)

Middle(c) == <<(c[1] - 1) * Px + Px \div 2, (c[2] - 1) * Px + Px \div 2>>
Draw == <<
    ClearBackground(DARKGREEN),
    {DrawRectangleRec(CellRec(c, Px), BEIGE) : c \in Range(Road)},
    DrawRectangleLinesEx(CellRec(hand, Px), 3, IF coins >= Price THEN YELLOW ELSE GRAY),
    {<<DrawRectangleRounded(Rectangle(Middle(t)[1] - 18, Middle(t)[2] - 18, 36, 36), 30, 6, DARKBLUE), DrawCircleV(Middle(t), 9, SKYBLUE)>> : t \in towers},
    {<<DrawCircleV(Middle(Road[w[1]]), 13, MAROON), DrawRectangle(Middle(Road[w[1]])[1] - 15, Middle(Road[w[1]])[2] - 24, 10 * w[2], 5, LIME)>> : w \in walkers},
    {DrawLineEx(Middle(t), Middle(Road[w[1]]), 2, YELLOW) : <<t, w>> \in {<<t, w>> \in towers \X walkers : clock > 5 /\ Road[w[1]] \in Around(t)}},
    DrawText("coins " \o ToString(coins) \o "   lives " \o ToString(lives) \o "   to come " \o ToString(left), 10, Rows * Px + 10, 20, WHITE),
    IF Over THEN DrawTextCentered(IF Won THEN "held! space to go again" ELSE "they are through. space", (Cols * Px) \div 2, 20, 20, WHITE) ELSE <<>>
  >>
Sound   == IF lives' < lives THEN PlayToneEx("square", 200, 80, 250, 70) ELSE IF towers' # towers THEN PlayTone(330, 80)
           ELSE IF coins' > coins THEN PlayToneEx("noise", 1500, 300, 100, 50) ELSE <<>>
Effects == IF lives' < lives THEN Shake(8, 250) ELSE <<>>

NotOnTheRoad == towers \cap Range(Road) = {}
NoDebts      == coins >= 0
=============================================================================
