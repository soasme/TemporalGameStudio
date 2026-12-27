---- MODULE Wind ----
EXTENDS Kit

VARIABLES x, y, v, dx, t
Init == x = 3200 /\ y = 0 /\ v = 0 /\ dx = 0 /\ t = 0
Blow == IF t < 60 THEN 0 ELSE IF t < 90 THEN 1 ELSE IF t < 240 THEN 3 ELSE 0
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"space"}) :
    LET up == IF y = 0 THEN (IF "space" \in taps THEN 14 ELSE 0) ELSE v - 1
    IN  /\ t' = (t + 1) % 300 /\ y' = Max(0, y + up) /\ v' = (IF y + up <= 0 THEN 0 ELSE up)
        /\ dx' = Approach(dx, 40 * Axis(keys, "left", "right") + Blow * (IF y > 0 THEN 18 ELSE 4), 4) /\ x' = Wrap(x + dx, 0, 6400)
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), IF Blow > 0 THEN {DrawRectangle((Scatter(i) * 7 + 9 * Blow * t) % 700, 60 + 23 * i, 10 * Blow, 2, WHITE) : i \in 1..9} ELSE <<>>,
          {DrawLineEx(<<30 * i, 300>>, <<30 * i + 4 * Blow, 286>>, 2, DARKGREEN) : i \in 1..20}, DrawHero(x \div 10, 300 - y, 1, IF y > 0 THEN "jump" ELSE "stand"), Say("jump with the wind, and against it")>>
Window == [title |-> "Wind", width |-> 640, height |-> 360, tps |-> 60]
====
