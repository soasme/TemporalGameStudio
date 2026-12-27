---- MODULE AWallNeedNotBeTouched ----
EXTENDS Kit

With == 1
Reach == 8     \* pixels
Rocks == {Rectangle(0, 340, 640, 20), Rectangle(200, 0, 30, 300), Rectangle(330, 60, 30, 300)}
VARIABLES man, v, dx
Init == man = Man(260, 306) /\ v = 0 /\ dx = 0
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"space"}) :
    LET near == 1 + With * Reach
        Wall(d) == Overlaps([man EXCEPT !.x = @ + d], Rocks)
        kick == IF "space" \notin taps \/ OnFloor(man, Rocks) THEN 0 ELSE IF Wall(-near) THEN 5 ELSE IF Wall(near) THEN -5 ELSE 0
        up   == IF kick # 0 \/ ("space" \in taps /\ OnFloor(man, Rocks)) THEN -12 ELSE Min(8, v + 1)
        go   == IF kick # 0 THEN kick ELSE Approach(dx, 4 * Axis(keys, "left", "right"), 1)
        to   == Move(man, <<go, up>>, Rocks)
    IN  /\ man' = [to EXCEPT !.x = Clamp(@, 0, 616), !.y = Max(-60, @)] /\ v' = (IF to.y = man.y + up THEN up ELSE 0) /\ dx' = go
Draw == <<Room, DrawSolids(Rocks), DrawMan(man, IF dx < 0 THEN -1 ELSE 1, v), Say("climb the shaft: jump from wall to wall")>>
Window == [title |-> "A wall need not be touched", width |-> 640, height |-> 360, tps |-> 60]
====
