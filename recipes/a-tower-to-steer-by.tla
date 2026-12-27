---- MODULE ATowerToSteerBy ----
EXTENDS Kit

VARIABLES at, way
Tower == <<0, -900>>
Init == at = <<0, 600>> /\ way = 90
Next == \E keys \in KeysDown({"left", "right", "up", "down"}) :
    way' = (way + 2 * Axis(keys, "left", "right") + 360) % 360 /\ at' = LET to == Polar(at, way + 180, 10 * Axis(keys, "down", "up")) IN <<Clamp(to[1], -1500, 1500), Clamp(to[2], -800, 1500)>>
Eye == Camera3D(<<at[1], 80, at[2]>>, <<Polar(at, way + 180, 100)[1], 86, Polar(at, way + 180, 100)[2]>>, <<0, 1, 0>>, 60, CAMERA_PERSPECTIVE)
Draw == <<ClearBackground(<<168, 200, 230>>), Mode3D(Eye, <<DrawPlane(<<0, 0, 0>>, <<6000, 6000>>, <<110, 160, 110>>),
          {DrawCube(<<(i * 577) % 3000, 90, 0 - ((i * 911) % 2200) + 1200>>, 160, 180, 160, <<150, 140, 130>>) : i \in 1..14}, {DrawCube(<<0 - ((i * 677) % 3000), 90, 1200 - ((i * 811) % 2200)>>, 160, 180, 160, <<140, 130, 120>>) : i \in 1..14},
          DrawCylinder(<<Tower[1], 0, Tower[2]>>, 60, 90, 700, 12, RAYWHITE), DrawCylinder(<<Tower[1], 700, Tower[2]>>, 0, 110, 200, 12, RED)>>), Say("walk about, and find the way back to the tower")>>
Window == [title |-> "A tower to steer by", width |-> 640, height |-> 360, tps |-> 60]
====
