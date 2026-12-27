---- MODULE SteerInTheAir ----
EXTENDS Kit

Air == 70      \* percent of the push that there is on the ground
VARIABLES x, y, v, dx
Init == x = 1000 /\ y = 0 /\ v = 0 /\ dx = 0
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"space"}) :
    LET go == Axis(keys, "left", "right")
        up == IF y = 0 THEN (IF "space" \in taps THEN 14 ELSE 0) ELSE v - 1
        by == IF y = 0 THEN 8 ELSE IF go = 0 THEN 0 ELSE (8 * Air) \div 100
    IN  /\ dx' = Approach(dx, 45 * go, by) /\ x' = Clamp(x + dx', 200, 6200)
        /\ y' = Max(0, y + up) /\ v' = IF y + up <= 0 THEN 0 ELSE up
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(x \div 10, 300 - y, IF dx < 0 THEN -1 ELSE 1, IF y > 0 THEN "jump" ELSE "stand"), Say("jump, and change your mind")>>
Window == [title |-> "Steer in the air", width |-> 640, height |-> 360, tps |-> 60]
====
