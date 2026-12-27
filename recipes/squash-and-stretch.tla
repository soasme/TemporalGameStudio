---- MODULE SquashAndStretch ----
EXTENDS Kit

With == 1
VARIABLES y, v, flat      \* flat: from -12, long, to 24, flat
Init == y = 0 /\ v = 0 /\ flat = 0
Next == \E taps \in KeysPressed({"space"}) :
    LET up == IF y = 0 THEN (IF "space" \in taps THEN 16 ELSE 0) ELSE v - 1  land == y > 0 /\ y + up <= 0
    IN  /\ y' = Max(0, y + up) /\ v' = (IF y + up <= 0 THEN 0 ELSE up)
        /\ flat' = IF land THEN 24 ELSE IF up = 16 THEN -12 ELSE Approach(flat, 0, 2)
Draw == LET w == 60 + 2 * With * flat  h == (60 * 60) \div w IN
    <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawRectangleRounded(Rectangle(320 - w \div 2, 300 - y - h, w, h), 40, 8, ORANGE), DrawCircle(330, 300 - y - (h * 2) \div 3, 5, WHITE), DrawCircle(346, 300 - y - (h * 2) \div 3, 5, WHITE), Say("space")>>
Window == [title |-> "Squash and stretch", width |-> 640, height |-> 360, tps |-> 60]
====
