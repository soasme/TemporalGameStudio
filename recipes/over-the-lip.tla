---- MODULE OverTheLip ----
EXTENDS Kit

With == 1
Lift == 10     \* pixels
Rocks == {Rectangle(0, 300, 640, 60), Rectangle(330, 292, 90, 8), Rectangle(420, 262, 220, 38)}
VARIABLES man, dash
Init == man = Man(40, 266) /\ dash = 0
Next == \E taps \in KeysPressed({"space"}) :
    LET go   == IF "space" \in taps THEN 30 ELSE Max(0, dash - 1)
        step == [man EXCEPT !.x = @ + 9, !.y = @ - Lift]
        way  == Move(man, <<IF go > 0 THEN 9 ELSE 0, 0>>, Rocks)
        over == With = 1 /\ go > 0 /\ way.x < man.x + 9 /\ ~Overlaps(step, Rocks)
        to   == Move(IF over THEN step ELSE way, <<0, 12>>, Rocks)
    IN  man' = (IF "space" \in taps /\ man.x > 300 THEN Man(40, 266) ELSE to) /\ dash' = go
Draw == <<Meadow, DrawSolids(Rocks), DrawMan(man, 1, 0), IF dash > 0 THEN DrawRectangleGradientH(man.x - 60, man.y + 8, 60, 18, <<255, 255, 255, 0>>, WHITE) ELSE <<>>, Say("space dashes to the right")>>
Window == [title |-> "Over the lip", width |-> 640, height |-> 360, tps |-> 60]
====
