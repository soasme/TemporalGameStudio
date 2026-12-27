---- MODULE ABagWithSquares ----
EXTENDS Kit

VARIABLES bag, hand, at
Init == bag = [i \in 1..15 |-> IF i \in {1, 4, 5, 9, 12} THEN <<"sword", "coin", "coin", "key", "gem", "bomb", "coin", "coin", "potion", "coin", "coin", "shield">>[i] ELSE ""] /\ hand = "" /\ at = 1
Next == \E taps \in KeysPressed({"left", "right", "up", "down", "space"}) :
    /\ at' = Clamp(at + Axis(taps, "left", "right") + 5 * Axis(taps, "up", "down"), 1, 15)
    /\ IF "space" \in taps THEN hand' = bag[at] /\ bag' = [bag EXCEPT ![at] = hand] ELSE UNCHANGED <<bag, hand>>
Square(i) == <<150 + 80 * ((i - 1) % 5), 90 + 80 * ((i - 1) \div 5)>>
Draw == <<Room, {<<DrawRectangleRounded(Rectangle(Square(i)[1] - 36, Square(i)[2] - 36, 72, 72), 20, 6, IF i = at THEN GOLD ELSE <<80, 84, 130>>), IF bag[i] = "" THEN <<>> ELSE DrawThing(bag[i], Square(i)[1], Square(i)[2], 5)>> : i \in 1..15}, IF hand = "" THEN <<>> ELSE Smooth("hand", 80, DrawThing(hand, Square(at)[1] + 16, Square(at)[2] - 20, 6)), Say("arrows, and space to take and to put")>>
AlwaysFive == Cardinality({i \in 1..15 : bag[i] # ""}) + One(hand # "") = 5
Window == [title |-> "A bag with squares", width |-> 640, height |-> 360, tps |-> 60]
====
