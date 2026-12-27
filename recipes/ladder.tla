---- MODULE Ladder ----
EXTENDS Kit

Rocks == {Rectangle(0, 320, 640, 40), Rectangle(200, 140, 240, 16)}
Rail  == Rectangle(300, 106, 40, 214)
VARIABLES man, v, climbs
Init == man = Man(100, 286) /\ v = 0 /\ climbs = FALSE
Next == \E keys \in KeysDown({"left", "right", "up", "down"}), taps \in KeysPressed({"space"}) :
    LET go    == Axis(keys, "up", "down")
        there == CheckCollisionRecs([man EXCEPT !.y = @ + 3 * go], Rail)
        now   == there /\ "space" \notin taps /\ (climbs \/ go # 0)
        up    == IF now THEN 3 * go ELSE IF "space" \in taps /\ (climbs \/ OnFloor(man, Rocks)) THEN -12 ELSE v + 1
        to    == Move(man, <<(IF now THEN 1 ELSE 4) * Axis(keys, "left", "right"), up>>, IF now THEN {Rectangle(0, 320, 640, 40)} ELSE Rocks)
    IN  man' = [to EXCEPT !.x = Clamp(@, 0, 616)] /\ climbs' = now /\ v' = IF now \/ to.y # man.y + up THEN 0 ELSE up
Draw == <<Room, DrawSolids(Rocks), DrawRectangle(304, 106, 4, 214, GOLD), DrawRectangle(332, 106, 4, 214, GOLD), {DrawRectangle(304, 112 + 16 * i, 32, 3, GOLD) : i \in 0..12}, DrawMan(man, 1, v), Say("up at the ladder, space to let go")>>
Window == [title |-> "Ladder", width |-> 640, height |-> 360, tps |-> 60]
====
