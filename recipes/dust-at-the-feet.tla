---- MODULE DustAtTheFeet ----
EXTENDS Kit

VARIABLES x, y, v, side
Init == x = 320 /\ y = 0 /\ v = 0 /\ side = 1
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"space"}) :
    LET go == Axis(keys, "left", "right")  up == IF y = 0 THEN (IF "space" \in taps THEN 15 ELSE 0) ELSE v - 1
    IN  x' = Clamp(x + 5 * go, 20, 620) /\ side' = (IF go = 0 THEN side ELSE go) /\ y' = Max(0, y + up) /\ v' = IF y + up <= 0 THEN 0 ELSE up
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(x, 300 - y, side, IF y > 0 THEN "jump" ELSE IF (x \div 14) % 2 = 0 THEN "run1" ELSE "run2"), Say("jump, land, and turn")>>
Effects == IF y > 0 /\ y' = 0 THEN Burst(<<x, 298>>, 4 + Abs(v), BEIGE, 130, 320) ELSE IF y = 0 /\ (y' > 0 \/ side' # side) THEN Burst(<<x, 298>>, 5, BEIGE, 80, 260) ELSE <<>>
Window == [title |-> "Dust at the feet", width |-> 640, height |-> 360, tps |-> 60]
====
