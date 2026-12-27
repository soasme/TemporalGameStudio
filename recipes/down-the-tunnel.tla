---- MODULE DownTheTunnel ----
EXTENDS Kit

VARIABLES t, a, hits
Init == t = 0 /\ a = 0 /\ hits = 0
Gap(i) == (Scatter(i * 3) * 36) % 360
Next == \E keys \in KeysDown({"left", "right"}) :
    LET i == t \div 60  far == Abs(((a - Gap(i) + 540) % 360) - 180) IN
    a' = (a + 4 * Axis(keys, "right", "left")) % 360 /\ t' = (t + 1) % 60000 /\ hits' = IF t % 60 = 0 /\ t > 60 /\ far > 50 THEN (hits + 1) % 100 ELSE hits
Eye == Camera3D(<<0, 0, 300>>, <<0, 0, 0>>, <<0, 1, 0>>, 70, CAMERA_PERSPECTIVE)
Draw == <<ClearBackground(<<14, 14, 30>>), Mode3D(Eye, <<{LET z == 14 * (t - 60 * i) IN {IF Abs(((30 * k - Gap(i) + 540) % 360) - 180) < 45 THEN <<>> ELSE Turn3D(<<0, 0, 0>>, <<0, 0, 1>>, 30 * k, DrawCube(<<150, 0, z>>, 40, 74, 30, IF i % 2 = 0 THEN SKYBLUE ELSE VIOLET)) : k \in 0..11} : i \in ((t \div 60) + 1)..((t \div 60) + 5)}, Turn3D(<<0, 0, 0>>, <<0, 0, 1>>, a, DrawSphere(<<140, 0, 0>>, 16, GOLD))>>), DrawText(<<"hits", hits>>, 12, 40, 20, RED), Say("go round to where the ring is open")>>
Effects == IF hits' # hits THEN Shake(10, 200) ELSE <<>>
Window == [title |-> "Down the tunnel", width |-> 640, height |-> 360, tps |-> 60]
====
