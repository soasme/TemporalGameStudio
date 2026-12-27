---- MODULE Glide ----
EXTENDS Kit

Rocks == {Rectangle(0, 120, 120, 240), Rectangle(520, 300, 120, 60)}
VARIABLES man, v, sails
Init == man = Man(60, 86) /\ v = 0 /\ sails = FALSE
Next == \E keys \in KeysDown({"left", "right", "space"}), taps \in KeysPressed({"space"}) :
    LET stand == OnFloor(man, Rocks)
        sail  == ~stand /\ v > 0 /\ "space" \in keys
        up    == IF stand /\ "space" \in taps THEN -12 ELSE IF sail THEN 2 ELSE v + 1
        to    == Move(man, <<(IF sail THEN 5 ELSE 4) * Axis(keys, "left", "right"), up>>, Rocks)
    IN  man' = (IF to.y > 380 \/ to.x > 610 THEN Man(60, 40) ELSE [to EXCEPT !.x = Max(0, @)]) /\ v' = (IF to.y = man.y + up THEN up ELSE 0) /\ sails' = sail
Draw == <<Meadow, DrawSolids(Rocks), IF sails THEN DrawCircleSector(<<man.x + 12, man.y>>, 34, 180, 360, 16, ORANGE) ELSE <<>>, DrawMan(man, 1, v), Say("sail over to the other side")>>
Window == [title |-> "Glide", width |-> 640, height |-> 360, tps |-> 60]
====
