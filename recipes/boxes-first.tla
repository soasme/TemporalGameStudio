---- MODULE BoxesFirst ----
EXTENDS Kit

Rocks == {Rectangle(0, 320, 640, 40), Rectangle(180, 250, 90, 16), Rectangle(340, 190, 90, 16), Rectangle(490, 130, 90, 16)}
VARIABLES man, v, won
Init == man = Man(60, 280) /\ v = 0 /\ won = 0
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"space"}) :
    LET stand == OnFloor(man, Rocks)  up == IF "space" \in taps /\ stand THEN -14 ELSE Min(12, v + 1)  to == Move(man, <<5 * Axis(keys, "left", "right"), up>>, Rocks)
        done == man.x > 500 /\ man.y < 110
    IN  man' = (IF done THEN Man(60, 280) ELSE [to EXCEPT !.x = Clamp(@, 0, 616)]) /\ v' = (IF to.y = man.y + up /\ ~done THEN up ELSE 0) /\ won' = (won + One(done)) % 100
Draw == <<ClearBackground(<<60, 64, 72>>), {DrawRectangleRec(r, GRAY) : r \in Rocks}, DrawRectangle(530, 100, 20, 30, GREEN), DrawRectangleRec(man, WHITE), DrawText(won, 600, 40, 20, WHITE), Say("no art, no sound. do you try it again?")>>
Window == [title |-> "Boxes first", width |-> 640, height |-> 360, tps |-> 60]
====
