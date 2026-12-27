---- MODULE ABreathAtTheTop ----
EXTENDS Kit

With == 1
VARIABLES x, y, v      \* in tenths
Init == x = 3200 /\ y = 0 /\ v = 0
Next == \E keys \in KeysDown({"left", "right", "space"}), taps \in KeysPressed({"space"}) :
    LET hangs == With = 1 /\ Abs(v) < 28 /\ "space" \in keys
        up == IF y = 0 THEN (IF "space" \in taps THEN 130 ELSE 0) ELSE Max(-150, v - (IF hangs THEN 2 ELSE 7))
    IN  y' = Max(0, y + up) /\ v' = (IF y + up <= 0 THEN 0 ELSE up) /\ x' = Clamp(x + 40 * Axis(keys, "left", "right"), 200, 6200)
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(x \div 10, 300 - y \div 10, 1, IF y > 0 THEN "jump" ELSE "stand"), Say("hold space, and steer at the top")>>
Window == [title |-> "A breath at the top", width |-> 640, height |-> 360, tps |-> 60]
====
