---- MODULE SunsAndMoons ----
EXTENDS Kit

VARIABLES t, fast
Init == t = 0 /\ fast = 1
Next == \E taps \in KeysPressed({"space"}) : t' = (t + fast) % 7200 /\ fast' = IF "space" \in taps THEN (fast % 4) + 1 ELSE fast
On(c, a, r) == <<c[1] + (r * Sin(a)) \div 1000, 0, c[3] + (r * Cos(a)) \div 1000>>
Sun == <<0, 0, 0>>
Earth == On(Sun, t % 360, 230)
Eye == Camera3D(<<0, 380, 620>>, Sun, <<0, 1, 0>>, 45, CAMERA_PERSPECTIVE)
Draw == <<Space, SmoothMode3D("sky", 40, Eye, <<DrawSphere(Sun, 60, GOLD), DrawSphere(On(Sun, (t * 2) % 360, 120), 14, ORANGE), DrawSphere(Earth, 26, SKYBLUE), DrawSphere(On(Earth, (t * 5) % 360, 56), 9, LIGHTGRAY), DrawSphere(On(Sun, (t \div 2) % 360, 350), 36, BEIGE), {DrawCube(On(On(Sun, (t \div 2) % 360, 350), 15 * i, 60), 5, 2, 5, WHITE) : i \in 0..23}>>), Say("space: faster")>>
Window == [title |-> "Suns and moons", width |-> 640, height |-> 360, tps |-> 60]
====
