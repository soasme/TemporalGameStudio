---- MODULE RoundTheThingAndNearer ----
EXTENDS Kit

VARIABLES turn, tilt, far
Init == turn = 30 /\ tilt = 30 /\ far = 700
Next == \E keys \in KeysDown({"left", "right", "up", "down", "z", "x"}) :
    turn' = (turn + 2 * Axis(keys, "left", "right")) % 360 /\ tilt' = Clamp(tilt + Axis(keys, "down", "up"), 5, 80) /\ far' = Clamp(far + 10 * Axis(keys, "z", "x"), 300, 1200)
Eye == LET flat == (far * Cos(tilt)) \div 1000 IN Camera3D(<<(flat * Sin(turn)) \div 1000, 60 + (far * Sin(tilt)) \div 1000, (flat * Cos(turn)) \div 1000>>, <<0, 60, 0>>, <<0, 1, 0>>, 45, CAMERA_PERSPECTIVE)
Draw == <<ClearBackground(<<200, 220, 240>>), Mode3D(Eye, <<DrawGrid(12, 60), DrawCube(<<0, 70, 0>>, 160, 140, 120, BEIGE), DrawCubeWires(<<0, 70, 0>>, 160, 140, 120, BROWN), DrawCylinder(<<0, 140, 0>>, 0, 120, 90, 4, RED), DrawCube(<<0, 35, 62>>, 36, 70, 4, BROWN), DrawCylinder(<<170, 0, 40>>, 12, 12, 60, 8, BROWN), DrawSphere(<<170, 100, 40>>, 54, DARKGREEN)>>), Say("arrows swing, z and x go nearer and away")>>
Window == [title |-> "Round the thing, and nearer", width |-> 640, height |-> 360, tps |-> 60]
====
