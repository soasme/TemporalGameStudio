---- MODULE FirstWithoutDanger ----
EXTENDS Kit

Safe  == Rectangle(0, 330, 1300, 60)
VARIABLES man, v, t
Lift == Rectangle(1080 + (Sin(t) * 70) \div 1000, 230, 90, 14)
Rocks == {Rectangle(0, 270, 160, 200), Safe, Rectangle(240, 230, 90, 14), Rectangle(420, 270, 200, 200), Rectangle(720, 230, 90, 14), Rectangle(900, 270, 100, 200), Lift, Rectangle(1230, 270, 300, 200)}
Init == man = Man(60, 236) /\ v = 0 /\ t = 0
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"space"}) :
    LET up == IF "space" \in taps /\ OnFloor(man, Rocks) THEN -14 ELSE Min(12, v + 1)  to == Move(man, <<4 * Axis(keys, "left", "right"), up>>, Rocks)
        burnt == to.y > 290 /\ to.x \in 600..1240
    IN  t' = (t + 1) % 360 /\ man' = (IF burnt THEN Man(560, 200) ELSE IF to.x > 1480 THEN Man(60, 236) ELSE to) /\ v' = IF burnt \/ to.y # man.y + up THEN 0 ELSE up
Draw == <<Meadow, Mode2D(Camera2D(<<320, 0>>, <<Max(320, man.x), 0>>, 0, 100), <<DrawSolids(Rocks \ {Safe}), DrawRectangle(0, 330, 600, 40, LIME), {DrawTriangle(<<620 + 20 * i, 360>>, <<640 + 20 * i, 360>>, <<630 + 20 * i, 326>>, LIGHTGRAY) : i \in 0..30}, DrawMan(man, 1, v)>>), Say("go on to the right")>>
Window == [title |-> "First without danger", width |-> 640, height |-> 360, tps |-> 60]
====
