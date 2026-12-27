---- MODULE TheBarThatEmptiesTwice ----
EXTENDS Kit

With == 1
VARIABLES hp, pale, wait
Init == hp = 100 /\ pale = 100 /\ wait = 0
Next == \E taps \in KeysPressed({"space"}), d \in {8, 14, 22} :
    IF "space" \in taps THEN hp' = (IF hp = 0 THEN 100 ELSE Max(0, hp - d)) /\ pale' = (IF hp = 0 THEN 100 ELSE pale) /\ wait' = 24
    ELSE UNCHANGED hp /\ wait' = Max(0, wait - 1) /\ pale' = IF wait > 0 THEN pale ELSE Max(hp, pale - 2)
Draw == <<Room, DrawThing("brute", 320, 220, 9), DrawBar(170, 90, 300, 20, 0, 100, RED), IF With = 1 THEN DrawRectangle(170, 90, 3 * pale, 20, <<255, 220, 200>>) ELSE <<>>, DrawRectangle(170, 90, 3 * hp, 20, RED), Say("space strikes, more or less hard")>>
AlwaysBehind == pale >= hp
Window == [title |-> "The bar that empties twice", width |-> 640, height |-> 360, tps |-> 60]
====
