---- MODULE DownThroughAThinFloor ----
EXTENDS Kit

With == 1
Rocks == {Rectangle(0, 320, 640, 40)}
Thin  == {Rectangle(200, 240, 240, 10), Rectangle(260, 160, 120, 10)}
VARIABLES man, v, drop
Init == man = Man(310, 126) /\ v = 0 /\ drop = 0
Next == \E keys \in KeysDown({"left", "right", "down"}), taps \in KeysPressed({"space"}) :
    LET holds == IF drop > 0 THEN Rocks ELSE Rocks \cup {t \in Thin : man.y + 34 <= t.y}
        stand == OnFloor(man, holds)
        fall  == "space" \in taps /\ "down" \in keys /\ stand
        up    == IF "space" \in taps /\ stand /\ ~fall THEN -14 ELSE Min(v + 1, 10)
        to    == Move(man, <<4 * Axis(keys, "left", "right"), up>>, holds)
    IN  /\ man' = [to EXCEPT !.x = Clamp(@, 0, 616)] /\ v' = IF to.y = man.y + up THEN up ELSE 0
        /\ drop' = IF fall THEN 12 * With ELSE Max(0, drop - 1)
Draw == <<Room, DrawSolids(Rocks), {DrawRectangleRec(t, GOLD) : t \in Thin}, DrawMan(man, 1, v), Say("hold down and press space")>>
Window == [title |-> "Down through a thin floor", width |-> 640, height |-> 360, tps |-> 60]
====
