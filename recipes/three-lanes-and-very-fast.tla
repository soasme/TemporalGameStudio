---- MODULE ThreeLanesAndVeryFast ----
EXTENDS Kit

Every == 45
VARIABLES lane, x, t, seed, hurt
Init == lane = 0 /\ x = 0 /\ t = 0 /\ seed = 1 /\ hurt = 0
Things_ == {[z |-> i, lane |-> (Scatter(i * 7 + 3) % 3) - 1] : i \in (t \div Every)..((t \div Every) + 6)}
Next == \E taps \in KeysPressed({"left", "right"}) :
    /\ lane' = Clamp(lane + Axis(taps, "left", "right"), -1, 1) /\ x' = Approach(x, 150 * lane, 20) /\ t' = (t + 1) % 90000 /\ UNCHANGED seed
    /\ hurt' = IF t % Every = 0 /\ t > 0 /\ \E o \in Things_ : o.z = t \div Every /\ Abs(150 * o.lane - x) < 80 THEN 25 ELSE Max(0, hurt - 1)
Eye == Camera3D(<<x \div 2, 260, 520>>, <<x \div 2, 60, -200>>, <<0, 1, 0>>, 55, CAMERA_PERSPECTIVE)
Draw == <<ClearBackground(IF hurt > 0 THEN <<250, 180, 160>> ELSE <<170, 210, 240>>), Mode3D(Eye, <<DrawPlane(<<0, 0, -900>>, <<470, 3000>>, <<90, 96, 120>>), {DrawCube(<<s * 80, 1, 400 - 300 * i + ((t * 12) % 300)>>, 10, 2, 120, WHITE) : s \in {-1, 1}, i \in 0..8},
          {IF o.z = 0 THEN <<>> ELSE DrawCube(<<150 * o.lane, 50, 12 * (t - o.z * Every)>>, 110, 100, 60, RED) : o \in Things_}, DrawCube(<<x, 45, 0>>, 70, 60, 110, GOLD), DrawCube(<<x, 85, 10>>, 54, 30, 60, SKYBLUE)>>), Say("left and right")>>
Effects == IF hurt' = 25 THEN Shake(12, 250) ELSE <<>>
Window == [title |-> "Three lanes, and very fast", width |-> 640, height |-> 360, tps |-> 60]
====
