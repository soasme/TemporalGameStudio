---- MODULE AMarbleOnATray ----
EXTENDS Kit

VARIABLES p, v, lean
Init == p = <<-200, 0>> /\ v = <<0, 0>> /\ lean = <<0, 0>>
Hole == <<180, 60>>
Next == \E keys \in KeysDown({"left", "right", "up", "down"}) :
    LET l == <<Approach(lean[1], 14 * Axis(keys, "left", "right"), 1), Approach(lean[2], 14 * Axis(keys, "up", "down"), 1)>>
        One_(i) == LET w == Clamp(v[i] + l[i], -240, 240)  q == p[i] + w \div 20  most == <<260, 170>>[i] IN IF Abs(q) > most THEN <<Sign(q) * most, -(w \div 3)>> ELSE <<q, w - Sign(w)>>
    IN  IF Distance(p, Hole) < 22 THEN p' = <<-200, 0>> /\ v' = <<0, 0>> /\ lean' = l ELSE lean' = l /\ p' = <<One_(1)[1], One_(2)[1]>> /\ v' = <<One_(1)[2], One_(2)[2]>>
Eye == Camera3D(<<0, 520, 420>>, <<0, 0, 0>>, <<0, 1, 0>>, 45, CAMERA_PERSPECTIVE)
Draw == <<ClearBackground(<<60, 64, 110>>), Mode3D(Eye, Turn3D(<<0, 0, 0>>, <<0, 0, 1>>, -lean[1], Turn3D(<<0, 0, 0>>, <<1, 0, 0>>, lean[2], <<DrawCube(<<0, -10, 0>>, 580, 20, 400, BEIGE), {DrawCube(<<s * 296, 10, 0>>, 14, 50, 420, BROWN) : s \in {-1, 1}}, {DrawCube(<<0, 10, s * 204>>, 600, 50, 14, BROWN) : s \in {-1, 1}}, DrawCylinder(<<Hole[1], 1, Hole[2]>>, 30, 30, 1, 20, BLACK), DrawSphere(<<p[1], 22, p[2]>>, 22, RED)>>))), Say("tilt it with the arrows, and get it into the hole")>>
AlwaysOnTheTray == Abs(p[1]) <= 260 /\ Abs(p[2]) <= 170
Window == [title |-> "A marble on a tray", width |-> 640, height |-> 360, tps |-> 60]
====
