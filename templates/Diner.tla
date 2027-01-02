------------------------------- MODULE Diner --------------------------------
(* Take each order, cook it, and serve it before the guest loses patience. *)
EXTENDS Studio

CONSTANTS Seats, Guests, Patience, Cook, Gap, Stoves
VARIABLES seat,     \* for each stool: [stage, left, cook], the guest's patience left and the ticks to cook
          hand,     \* the stool that you stand at
          coming,   \* guests still to arrive today
          clock,    \* a guest arrives when it is 0
          money, served, walked, rep
vars == <<seat, hand, coming, clock, money, served, walked, rep>>

Price  == 5        \* for a dish
TipIn  == 3        \* one coin of tip for each so many ticks of patience left
BigTip == 2        \* a tip this big is good for the name of the place
Stars  == 3
Wide   == 120
Window == [title |-> "Diner", width |-> Seats * Wide + 40, height |-> 340, tps |-> 10]

Empty  == [stage |-> "empty", left |-> 0, cook |-> 0]
Fresh  == [stage |-> "waiting", left |-> Patience, cook |-> 0]
Stools == 1..Seats
Cooking == Cardinality({i \in Stools : seat[i].stage = "cooking"})
Done   == coming = 0 /\ \A i \in Stools : seat[i].stage = "empty"
Won    == Done /\ rep > 0
Lost   == rep = 0
Over   == Won \/ Lost

Init == /\ seat = [i \in Stools |-> Empty] /\ hand = 1 /\ coming = Guests /\ clock = 0
        /\ money = 0 /\ served = 0 /\ walked = 0 /\ rep = Stars

\* Time passes for every guest. A dish that has cooked is ready.
Age(s) == IF s.stage = "empty" THEN s
          ELSE [stage |-> IF s.stage = "cooking" /\ s.cook = 1 THEN "ready" ELSE s.stage,
                left |-> s.left - 1, cook |-> Max(0, s.cook - 1)]

Tick(taps) ==
    LET s     == seat[hand]
        take  == "space" \in taps /\ s.stage = "waiting" /\ Cooking < Stoves
        serve == "space" \in taps /\ s.stage = "ready"
        tip   == IF serve THEN s.left \div TipIn ELSE 0
        after == [i \in Stools |-> IF i # hand THEN seat[i]
                                   ELSE IF take THEN [stage |-> "cooking", left |-> s.left, cook |-> Cook]
                                   ELSE IF serve THEN Empty ELSE s]
        aged  == [i \in Stools |-> Age(after[i])]
        gone  == {i \in Stools : aged[i].stage # "empty" /\ aged[i].left = 0}
        kept  == [i \in Stools |-> IF i \in gone THEN Empty ELSE aged[i]]
        free  == {i \in Stools : kept[i].stage = "empty"}
        comes == clock = 0 /\ coming > 0
    IN  /\ seat' \in IF comes /\ free # {} THEN {[kept EXCEPT ![i] = Fresh] : i \in free} ELSE {kept}
        /\ coming' = IF comes THEN coming - 1 ELSE coming
        /\ clock' = IF coming > 0 THEN (clock + 1) % Gap ELSE 0
        /\ money' = money + (IF serve THEN Price + tip ELSE 0)
        /\ served' = served + (IF serve THEN 1 ELSE 0)
        /\ walked' = walked + Cardinality(gone)
        /\ rep' = Clamp(rep - Cardinality(gone) + (IF tip >= BigTip THEN 1 ELSE 0), 0, Stars)
        /\ hand' = Clamp(hand + (IF "right" \in taps THEN 1 ELSE 0) - (IF "left" \in taps THEN 1 ELSE 0), 1, Seats)

Again == /\ seat' = [i \in Stools |-> Empty] /\ hand' = 1 /\ coming' = Guests /\ clock' = 0
         /\ money' = 0 /\ served' = 0 /\ walked' = 0 /\ rep' = Stars

Next ==
    \E taps \in KeysPressed({"left", "right", "space"}) :
        IF Over THEN "space" \in taps /\ Again
        ELSE Tick(taps)

X(i) == 20 + (i - 1) * Wide + Wide \div 2
Shirt == <<MAROON, DARKBLUE, DARKGREEN, PURPLE>>
Mood(s) == IF s.left * 3 > Patience * 2 THEN LIME ELSE IF s.left * 3 > Patience THEN ORANGE ELSE RED
Guest(i) ==
    LET s == seat[i]  x == X(i)
    IN  IF s.stage = "empty" THEN <<>>
        ELSE << DrawRectangleRounded(Rectangle(x - 24, 130, 48, 70), 40, 6, Shirt[1 + ((i - 1) % 4)]),
                Smooth(<<"face", i>>, 100, DrawCircle(x, 112, 20, <<240, 200, 160>>)),
                DrawCircle(x - 7, 108, 3, BLACK), DrawCircle(x + 7, 108, 3, BLACK),
                DrawRectangle(x - 7, IF s.left * 3 > Patience THEN 118 ELSE 121, 14, 3, IF s.left * 3 > Patience THEN BLACK ELSE RED),
                DrawRectangle(x - 30, 72, (60 * s.left) \div Patience, 6, Mood(s)),
                IF s.stage = "waiting" THEN << DrawRectangleRounded(Rectangle(x + 16, 84, 34, 28), 40, 6, WHITE), DrawTextCentered("?", x + 33, 87, 22, RED) >> ELSE <<>> >>
Dish(i) ==
    LET s == seat[i]  x == X(i)
    IN  IF s.stage = "cooking" THEN << DrawRectangle(x - 22, 228, 44, 10, DARKGRAY), DrawRectangle(x - 22, 228, (44 * (Cook - s.cook)) \div Cook, 10, ORANGE) >>
        ELSE IF s.stage = "ready" THEN << DrawCircle(x, 226, 22, WHITE), DrawCircle(x, 222, 14, GOLD), DrawCircle(x - 4, 219, 4, RED) >>
        ELSE <<>>
Draw == <<
    ClearBackground(<<250, 236, 200>>),
    DrawRectangle(0, 0, Seats * Wide + 40, 50, DARKBROWN),
    [i \in 1..Stoves |-> DrawCircle(30 + 40 * (i - 1), 25, 14, IF Cooking >= i THEN ORANGE ELSE GRAY)],
    DrawRectangle(0, 205, Seats * Wide + 40, 40, BROWN), DrawRectangle(0, 205, Seats * Wide + 40, 6, <<200, 150, 100>>),
    [i \in Stools |-> << DrawRectangle(X(i) - 3, 262, 6, 22, DARKGRAY), DrawRectangleRounded(Rectangle(X(i) - 22, 250, 44, 14), 50, 6, MAROON) >>],
    Smooth("hand", 60, DrawRectangleLinesEx(Rectangle(X(hand) - 50, 60, 100, 190), 3, GOLD)),
    [i \in Stools |-> <<Guest(i), Dish(i)>>],
    DrawText(<<"coins", money, "   guests still to come", coming, "   walked out", walked>>, 20, 294, 20, DARKBROWN),
    [i \in 1..Stars |-> DrawCircle(30 + 30 * i, 325, 10, IF i <= rep THEN GOLD ELSE LIGHTGRAY)],
    IF Over THEN DrawTextCentered(IF Won THEN "a good day! space" ELSE "the doors close. space", (Seats * Wide + 40) \div 2, 12, 24, WHITE) ELSE <<>>
  >>
Sound   == IF served' > served THEN PlayTone(660 + 40 * (money' - money), 90) ELSE IF walked' > walked THEN PlayToneEx("square", 220, 80, 200, 70) ELSE <<>>
Effects == IF walked' > walked THEN Shake(6, 200) ELSE IF served' > served THEN Burst(<<X(hand), 200>>, 14, GOLD, 160, 500) ELSE <<>>

Honest   == money >= Price * served
Counted  == served + walked + Cardinality({i \in Stools : seat[i].stage # "empty"}) <= Guests - coming
=============================================================================
