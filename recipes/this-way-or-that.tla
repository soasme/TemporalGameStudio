---- MODULE ThisWayOrThat ----
EXTENDS Kit

VARIABLES way, x, v
Init == way = 1 /\ x = 320 /\ v = 0
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"space"}) :
    LET go == Axis(keys, "left", "right") IN way' = (IF "space" \in taps THEN 3 - way ELSE way) /\ v' = (IF way' = 1 THEN 60 * go ELSE Approach(v, 60 * go, 4)) /\ x' = Wrap(x + v' \div 10, 0, 640)
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(x, 300, 1, IF v = 0 THEN "stand" ELSE IF (x \div 14) % 2 = 0 THEN "run1" ELSE "run2"), DrawTextCentered(<<"at once", "with weight">>[way], 320, 110, 40, WHITE), Say("space changes over. which is it?")>>
Window == [title |-> "This way or that?", width |-> 640, height |-> 360, tps |-> 60]
====
