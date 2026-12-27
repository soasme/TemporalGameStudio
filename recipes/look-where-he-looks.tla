---- MODULE LookWhereHeLooks ----
EXTENDS Kit

With == 1
Ahead == 130   \* pixels
VARIABLES x, side, off
Init == x = 1200 /\ side = 1 /\ off = 0
Next == \E keys \in KeysDown({"left", "right"}) :
    LET go == Axis(keys, "left", "right")
    IN  x' = Clamp(x + 6 * go, 330, 2900) /\ side' = (IF go = 0 THEN side ELSE go) /\ off' = Approach(off, IF go = 0 THEN off ELSE With * Ahead * go, 4)
Draw == <<Meadow, Mode2D(Camera2D(<<320, 0>>, <<x + off, 0>>, 0, 100), <<DrawSolids({Rectangle(0, 300, 3300, 60)}), {DrawThing(IF i % 3 = 0 THEN "tree" ELSE "bush", 150 * i + Scatter(i), IF i % 3 = 0 THEN 262 ELSE 288, IF i % 3 = 0 THEN 8 ELSE 5) : i \in 0..21}, DrawHero(x, 300, side, IF (x \div 14) % 2 = 0 THEN "run1" ELSE "run2")>>), Say("run, and turn round")>>
Window == [title |-> "Look where he looks", width |-> 640, height |-> 360, tps |-> 60]
====
