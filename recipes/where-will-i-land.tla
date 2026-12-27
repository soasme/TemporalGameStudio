---- MODULE WhereWillILand ----
EXTENDS Kit

With == 1
VARIABLES p, y, v
Init == p = <<0, 0>> /\ y = 0 /\ v = 0
Stones == {<<-200, -100, 60>>, <<0, -220, 120>>, <<200, -60, 180>>, <<60, 120, 40>>}
Ground(q) == LET s == {t \in Stones : Abs(q[1] - t[1]) < 60 /\ Abs(q[2] - t[2]) < 60} IN IF s = {} THEN 0 ELSE (CHOOSE t \in s : TRUE)[3]
Next == \E keys \in KeysDown({"left", "right", "up", "down", "space"}) :
    LET q == <<Clamp(p[1] + 5 * Axis(keys, "left", "right"), -330, 330), Clamp(p[2] + 5 * Axis(keys, "up", "down"), -280, 220)>>
        to == IF Ground(q) > y + 20 THEN p ELSE q  g == Ground(to)  up == IF y <= g THEN (IF "space" \in keys THEN 20 ELSE 0) ELSE v - 1
    IN  p' = to /\ y' = Max(g, y + up) /\ v' = IF y + up <= g THEN 0 ELSE up
Eye == Camera3D(<<0, 480, 640>>, <<0, 40, -20>>, <<0, 1, 0>>, 45, CAMERA_PERSPECTIVE)
Draw == <<ClearBackground(SKYBLUE), Mode3D(Eye, <<DrawPlane(<<0, 0, 0>>, <<800, 640>>, LIME), {<<DrawCube(<<s[1], s[3] \div 2, s[2]>>, 120, s[3], 120, BEIGE), DrawCubeWires(<<s[1], s[3] \div 2, s[2]>>, 120, s[3], 120, BROWN)>> : s \in Stones},
          IF With = 1 THEN DrawCylinder(<<p[1], Ground(p) + 1, p[2]>>, 34 - Min(20, (y - Ground(p)) \div 14), 34 - Min(20, (y - Ground(p)) \div 14), 2, 20, <<20, 60, 30>>) ELSE <<>>, DrawSphere(<<p[1], y + 30, p[2]>>, 30, ORANGE)>>), Say("arrows and space: to the top of the highest")>>
Window == [title |-> "Where will I land?", width |-> 640, height |-> 360, tps |-> 60]
====
