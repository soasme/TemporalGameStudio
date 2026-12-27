---- MODULE AnEngine ----
EXTENDS Kit

VARIABLES v, t
Init == v = 0 /\ t = 0
Gear == 1 + (v \div 50)
Turns == 50 + 3 * (v % 50) + 12 * Gear
Next == \E keys \in KeysDown({"space"}) : v' = Clamp(v + (IF "space" \in keys THEN 1 ELSE -2), 0, 199) /\ t' = (t + 1) % 4
Draw == <<ClearBackground(<<50, 54, 70>>), DrawRing(<<320, 210>>, 90, 104, 150, 390, 40, GRAY), DrawRing(<<320, 210>>, 90, 104, 150, 150 + (240 * v) \div 200, 40, ORANGE), DrawTextCentered(v, 320, 180, 50, WHITE), DrawTextCentered("gear " \o ToString(Gear), 320, 240, 20, GOLD), Say("hold space")>>
Sound == IF t' = 0 THEN PlayToneEx("square", Turns, Turns + 4, 75, 30) ELSE <<>>
Window == [title |-> "An engine", width |-> 640, height |-> 360, tps |-> 60]
====
