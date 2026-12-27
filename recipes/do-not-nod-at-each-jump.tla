---- MODULE DoNotNodAtEachJump ----
EXTENDS Kit

With == 1
Rocks == {Rectangle(0, 300, 260, 400), Rectangle(300, 230, 120, 400), Rectangle(460, 150, 120, 500), Rectangle(620, 70, 200, 600)}
VARIABLES man, v, cam
Init == man = Man(60, 266) /\ v = 0 /\ cam = 200
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"space"}) :
    LET stand == OnFloor(man, Rocks)
        up    == IF "space" \in taps /\ stand THEN -15 ELSE Min(12, v + 1)
        to    == Move(man, <<4 * Axis(keys, "left", "right"), up>>, Rocks)
        want  == IF stand \/ With = 0 \/ man.y > cam + 130 THEN man.y - 60 ELSE cam
    IN  man' = (IF to.y > 700 THEN Man(60, 266) ELSE [to EXCEPT !.x = Clamp(@, 0, 790)]) /\ v' = (IF to.y = man.y + up THEN up ELSE 0) /\ cam' = IF With = 0 THEN want ELSE cam + (want - cam) \div 8
Draw == <<Meadow, Mode2D(Camera2D(<<320, 180>>, <<Max(320, man.x), cam>>, 0, 100), <<DrawSolids(Rocks), DrawMan(man, 1, v)>>), Say("climb the steps")>>
Window == [title |-> "Do not nod at each jump", width |-> 640, height |-> 360, tps |-> 60]
====
