---- MODULE ATapHopsAHoldLeaps ----
EXTENDS Kit

With == 1
VARIABLES y, v
Init == y = 0 /\ v = 0
Next == \E keys \in KeysDown({"space"}), taps \in KeysPressed({"space"}) :
    LET up == IF y = 0 THEN (IF "space" \in taps THEN 16 ELSE 0)
              ELSE IF With = 1 /\ v > 4 /\ "space" \notin keys THEN (v * 2) \div 5 ELSE v - 1
    IN  y' = Max(0, y + up) /\ v' = IF y + up <= 0 THEN 0 ELSE up
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), {DrawRectangle(400, 300 - 40 * i, 80, 6, GOLD) : i \in 1..3}, DrawHero(320, 300 - y, 1, IF y > 0 THEN "jump" ELSE "stand"), Say("tap space, then hold it")>>
Window == [title |-> "A tap hops, a hold leaps", width |-> 640, height |-> 360, tps |-> 60]
====
