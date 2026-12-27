---- MODULE SlideDownAWallAndKickOff ----
EXTENDS Kit

Slow == 2      \* pixels a tick, down a wall
Rocks == {Rectangle(0, 340, 640, 20), Rectangle(120, 60, 40, 240), Rectangle(300, 0, 40, 220), Rectangle(480, 60, 40, 240)}
VARIABLES man, v, dx, lock
Init == man = Man(200, 306) /\ v = 0 /\ dx = 0 /\ lock = 0
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"space"}) :
    LET go    == Axis(keys, "left", "right")
        stand == OnFloor(man, Rocks)
        wall  == IF go # 0 /\ ~stand /\ Overlaps([man EXCEPT !.x = @ + go], Rocks) THEN go ELSE 0
        kick  == wall # 0 /\ "space" \in taps
        up    == IF kick THEN -12 ELSE IF "space" \in taps /\ stand THEN -13 ELSE IF wall # 0 THEN Min(Slow, v + 1) ELSE Min(10, v + 1)
        side  == IF kick THEN -5 * wall ELSE IF lock > 0 THEN dx ELSE 4 * go
        to    == Move(man, <<side, up>>, Rocks)
    IN  man' = [to EXCEPT !.x = Clamp(@, 0, 616), !.y = Max(@, -40)] /\ v' = (IF to.y = man.y + up THEN up ELSE 0) /\ dx' = side /\ lock' = IF kick THEN 10 ELSE Max(0, lock - 1)
Draw == <<Room, DrawSolids(Rocks), DrawMan(man, IF dx < 0 THEN -1 ELSE 1, v), Say("lean on a wall, and jump")>>
Window == [title |-> "Slide down a wall, and kick off", width |-> 640, height |-> 360, tps |-> 60]
====
