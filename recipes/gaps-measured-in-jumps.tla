---- MODULE GapsMeasuredInJumps ----
EXTENDS Kit

Up    == 14
Run   == 5
Far   == Run * (2 * Up)        \* how far a jump goes
Parts == <<60, 75, 90, 101>>
VARIABLES man, v, level
Rocks == {Rectangle(0, 300, 160, 60), Rectangle(160 + (Far * Parts[level]) \div 100 + 24, 300, 640, 60)}
Init == man = Man(40, 266) /\ v = 0 /\ level = 1
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"space"}) :
    LET up == IF "space" \in taps /\ OnFloor(man, Rocks) THEN -Up ELSE Min(14, v + 1)  to == Move(man, <<Run * Axis(keys, "left", "right"), up>>, Rocks)  won == to.x > 600
    IN  man' = (IF won \/ to.y > 380 THEN Man(40, 266) ELSE [to EXCEPT !.x = Max(0, @)]) /\ v' = (IF won \/ to.y > 380 \/ to.y # man.y + up THEN 0 ELSE up) /\ level' = IF won THEN (level % 4) + 1 ELSE level
Draw == <<Meadow, DrawSolids(Rocks), DrawRectangle(160, 340, (Far * Parts[level]) \div 100, 4, GOLD), DrawMan(man, 1, v), Say("a gap of " \o ToString(Parts[level]) \o " percent of a jump")>>
Window == [title |-> "Gaps measured in jumps", width |-> 640, height |-> 360, tps |-> 60]
====
