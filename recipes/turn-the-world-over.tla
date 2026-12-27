---- MODULE TurnTheWorldOver ----
EXTENDS Kit

Rocks == {Rectangle(0, 320, 640, 40), Rectangle(0, 32, 640, 28), Rectangle(200, 260, 60, 60), Rectangle(400, 60, 60, 70)}
VARIABLES man, v, down
Init == man = Man(60, 286) /\ v = 0 /\ down = 1
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"space"}) :
    LET stand == Overlaps([man EXCEPT !.y = @ + down], Rocks)
        way   == IF "space" \in taps /\ stand THEN -down ELSE down
        up    == Clamp(v + way, -12, 12)
        to    == Move(man, <<4 * Axis(keys, "left", "right"), up>>, Rocks)
    IN  man' = [to EXCEPT !.x = Clamp(@, 0, 616)] /\ down' = way /\ v' = IF to.y = man.y + up THEN up ELSE 0
Draw == <<Room, DrawSolids(Rocks), IF down = 1 THEN DrawMan(man, 1, v) ELSE <<DrawRectangleRounded(man, 60, 6, <<86, 197, 150>>), DrawRectangle(man.x + 3, man.y + 14, 18, 10, <<28, 30, 52>>), DrawRectangle(man.x + 12, man.y + 16, 3, 6, WHITE), DrawRectangle(man.x + 17, man.y + 16, 3, 6, WHITE)>>, Say("space, with the feet on something")>>
Window == [title |-> "Turn the world over", width |-> 640, height |-> 360, tps |-> 60]
====
