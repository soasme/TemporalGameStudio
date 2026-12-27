---- MODULE LessShakingLessFlashing ----
EXTENDS Kit

Much == 100    \* percent of the shaking and flashing
VARIABLES n, wait
Init == n = 0 /\ wait = 0
Next == \E taps \in KeysPressed({"space"}) : n' = (IF "space" \in taps THEN (n + 1) % 100 ELSE n) /\ wait' = IF "space" \in taps /\ wait = 0 THEN 20 ELSE Max(0, wait - 1)
Quake(p, ms) == IF Much = 0 THEN <<>> ELSE Shake((p * Much) \div 100, ms)
Light(ms) == IF Much = 0 \/ wait > 0 THEN <<>> ELSE Flash(<<255, 255, 255, (120 * Much) \div 100>>, ms)
Draw == <<Room, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawThing("bomb", 320, 260, 8), DrawBar(220, 90, 200, 12, Much, 100, GOLD), DrawTextCentered(n, 320, 120, 40, WHITE), Say("space. then slide Much down to 0")>>
Effects == IF n' # n THEN <<Quake(16, 400), Light(150), Burst(<<320, 260>>, 30, ORANGE, 300, 500)>> ELSE <<>>
Window == [title |-> "Less shaking, less flashing", width |-> 640, height |-> 360, tps |-> 60]
====
