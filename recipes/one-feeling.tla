---- MODULE OneFeeling ----
EXTENDS Kit

VARIABLES x, t
Init == x = 320 /\ t = 0
Next == \E keys \in KeysDown({"left", "right"}) : LET go == Axis(keys, "left", "right") IN t' = (IF go = 0 THEN 0 ELSE (t + 1) % 40) /\ x' = Clamp(x + (IF t \in 10..25 THEN 3 * go ELSE 0), 60, 580)
Draw == <<ClearBackground(<<70, 60, 64>>), DrawRectangle(0, 300, 640, 60, <<40, 34, 38>>), DrawThing("brute", x, 236 - (IF t \in 10..25 THEN EaseOut(0, 14, t - 10, 8) - EaseIn(0, 14, Max(0, t - 18), 8) ELSE 0), 11), Say("heavy")>>
Effects == IF t = 25 /\ t' = 26 THEN <<Shake(14, 260), Burst(<<x, 300>>, 16, BROWN, 160, 500)>> ELSE <<>>
Sound == IF t = 25 /\ t' = 26 THEN PlayToneEx("sine", 90, 34, 260, 90) ELSE <<>>
Window == [title |-> "One feeling", width |-> 640, height |-> 360, tps |-> 60]
====
