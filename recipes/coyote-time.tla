---- MODULE CoyoteTime ----
EXTENDS Kit

With == 1
Late == 6      \* ticks after the edge in which a jump still counts
Rocks == {Rectangle(0, 240, 280, 120), Rectangle(400, 240, 240, 120)}
VARIABLES man, v, air
Init == man = Man(60, 206) /\ v = 0 /\ air = 0
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"space"}) :
    LET jump == "space" \in taps /\ air <= With * Late
        up   == IF jump THEN -13 ELSE Min(v + 1, 12)
        to   == Move(man, <<4 * Axis(keys, "left", "right"), up>>, Rocks)
    IN  /\ man' = IF to.y > 400 THEN Man(60, 100) ELSE to
        /\ v' = IF to.y = man.y + up THEN up ELSE 0
        /\ air' = IF OnFloor(to, Rocks) THEN 0 ELSE IF jump THEN 99 ELSE Min(99, air + 1)
Draw == <<Meadow, DrawSolids(Rocks), DrawMan(man, 1, v), Say("run to the edge, and jump late")>>
Window == [title |-> "Coyote time", width |-> 640, height |-> 360, tps |-> 60]
====
