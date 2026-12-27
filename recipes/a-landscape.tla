---- MODULE ALandscape ----
EXTENDS Kit

VARIABLES turn, t
Init == turn = 20 /\ t = 0
Next == \E keys \in KeysDown({"left", "right"}) : turn' = (turn + 2 * Axis(keys, "left", "right")) % 360 /\ t' = (t + 1) % 360
High(x, y) == Max(0, 40 + ((60 * Sin(x * 40)) \div 1000) + ((50 * Cos((y * 34) + (x * 12))) \div 1000))
Color(h, d) == LET l == Clamp(d, -40, 40) IN IF h <= 4 THEN <<60, 130, 210>> ELSE IF h < 90 THEN <<90 + l, 170 + l, 90 + l>> ELSE <<190 + l, 190 + l, 190 + l>>
Eye == Camera3D(<<0, 460, 760>>, <<0, 20, 0>>, <<0, 1, 0>>, 45, CAMERA_PERSPECTIVE)
Draw == <<ClearBackground(<<210, 226, 240>>), Mode3D(Eye, Turn3D(<<0, 0, 0>>, <<0, 1, 0>>, turn, {LET a == <<c[1] * 50 - 400, High(c[1], c[2]), c[2] * 50 - 400>>  b == <<a[1] + 50, High(c[1] + 1, c[2]), a[3]>>  d == <<a[1], High(c[1], c[2] + 1), a[3] + 50>>  e == <<a[1] + 50, High(c[1] + 1, c[2] + 1), a[3] + 50>> IN
          <<DrawTriangle3D(a, d, b, Color(a[2], b[2] - a[2])), DrawTriangle3D(b, d, e, Color(a[2], e[2] - d[2]))>> : c \in Cells(14, 14)})), Say("left and right turn it")>>
Window == [title |-> "A landscape", width |-> 640, height |-> 360, tps |-> 60]
====
