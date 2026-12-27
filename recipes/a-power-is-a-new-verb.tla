---- MODULE APowerIsANewVerb ----
EXTENDS Kit

Rocks == {Rectangle(0, 300, 640, 60), Rectangle(300, 200, 40, 100)}
VARIABLES man, v, has, jumps
Init == man = Man(100, 266) /\ v = 0 /\ has = {} /\ jumps = 0
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"space"}) :
    LET stand == OnFloor(man, Rocks)  jump == "space" \in taps /\ (stand \/ ("wings" \in has /\ jumps < 2))
        up == IF jump THEN -12 ELSE Min(12, v + 1)  to == Move(man, <<4 * Axis(keys, "left", "right"), up>>, Rocks)
    IN  /\ man' = [to EXCEPT !.x = Clamp(@, 0, 616)] /\ v' = (IF to.y = man.y + up THEN up ELSE 0) /\ jumps' = (IF jump THEN jumps + 1 ELSE IF stand THEN 0 ELSE jumps)
        /\ has' = IF man.x < 20 THEN has \cup {"wings"} ELSE has
Draw == <<Meadow, DrawSolids(Rocks), IF has = {} THEN DrawThing("bird", 24, 270, 4) ELSE <<>>, DrawThing("flag", 560, 270, 8), IF "wings" \in has THEN DrawThing("bat", man.x + 12, man.y + 16, 5) ELSE <<>>, DrawMan(man, 1, v), Say(IF has = {} THEN "you cannot get over. but the bird..." ELSE "jump, and jump again")>>
Window == [title |-> "A power is a new verb", width |-> 640, height |-> 360, tps |-> 60]
====
