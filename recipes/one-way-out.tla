---- MODULE OneWayOut ----
EXTENDS Kit

Rocks == {Rectangle(0, 300, 640, 60), Rectangle(300, 250, 50, 50), Rectangle(-10, 0, 10, 400)}
VARIABLES man, v, tried
Init == man = Man(60, 266) /\ v = 0 /\ tried = 0
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"space"}) :
    LET up == IF "space" \in taps /\ OnFloor(man, Rocks) THEN -14 ELSE v + 1  to == Move(man, <<4 * Axis(keys, "left", "right"), up>>, Rocks)
    IN  man' = (IF to.x > 610 THEN Man(60, 266) ELSE to) /\ v' = (IF to.y = man.y + up THEN up ELSE 0) /\ tried' = IF to.x = 276 THEN tried + 1 ELSE 0
Draw == <<Meadow, DrawSolids(Rocks), DrawThing("flag", 590, 250, 10), DrawMan(man, 1, v), IF tried > 120 THEN <<DrawRectangleRounded(Rectangle(210, 170, 90, 34), 40, 6, WHITE), DrawTextCentered("space", 255, 177, 20, BLACK)>> ELSE <<>>, Say("get to the flag")>>
Window == [title |-> "One way out", width |-> 640, height |-> 360, tps |-> 60]
====
