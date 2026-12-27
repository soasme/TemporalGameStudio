---- MODULE TheEdgeWillNotTakeYou ----
EXTENDS Kit

With == 1
Rocks == {Rectangle(160, 240, 320, 120)}
VARIABLES man, v
Init == man = Man(300, 206) /\ v = 0
Next == \E keys \in KeysDown({"left", "right", "x"}) :
    LET runs == "x" \in keys
        dx   == Axis(keys, "left", "right") * (IF runs THEN 6 ELSE 2)
        safe == With = 0 \/ runs \/ ~OnFloor(man, Rocks) \/ OnFloor([man EXCEPT !.x = @ + dx], Rocks)
        to   == Move(man, <<IF safe THEN dx ELSE 0, Min(v + 1, 12)>>, Rocks)
    IN  man' = (IF to.y > 380 THEN Man(300, 100) ELSE to) /\ v' = IF to.y = man.y + Min(v + 1, 12) THEN Min(v + 1, 12) ELSE 0
Draw == <<Meadow, DrawSolids(Rocks), DrawMan(man, 1, v), Say("walk to the edge. hold x to run")>>
Window == [title |-> "The edge will not take you", width |-> 640, height |-> 360, tps |-> 60]
====
