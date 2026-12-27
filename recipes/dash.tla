---- MODULE Dash ----
EXTENDS Kit

Speed == 14
Long  == 10    \* ticks
Rocks == {Rectangle(0, 300, 200, 60), Rectangle(420, 300, 220, 60), Rectangle(200, 350, 220, 10)}
VARIABLES man, v, side, dash, has
Init == man = Man(60, 266) /\ v = 0 /\ side = 1 /\ dash = 0 /\ has = TRUE
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"space", "x"}) :
    LET go    == Axis(keys, "left", "right")
        stand == OnFloor(man, Rocks)
        begin == "x" \in taps /\ has
        now   == IF begin THEN Long ELSE Max(0, dash - 1)
        up    == IF now > 0 THEN 0 ELSE IF "space" \in taps /\ stand THEN -13 ELSE v + 1
        to    == Move(man, <<IF now > 0 THEN side * Speed ELSE 4 * go, up>>, Rocks)
    IN  /\ man' = [to EXCEPT !.x = Clamp(@, 0, 616)] /\ v' = (IF to.y = man.y + up THEN up ELSE 0) /\ side' = (IF go = 0 \/ now > 0 THEN side ELSE go)
        /\ dash' = now /\ has' = ((has \/ stand) /\ ~begin)
Draw == <<Meadow, DrawSolids(Rocks), {DrawHeroShape(man.x + 12 - side * 20 * i, man.y + 34, side, "run1", <<255, 255, 255, (20 * dash) \div i>>) : i \in 1..3}, DrawMan(man, side, v), Say("jump, and x to dash")>>
Window == [title |-> "Dash", width |-> 640, height |-> 360, tps |-> 60]
====
