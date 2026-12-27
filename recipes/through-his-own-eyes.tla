---- MODULE ThroughHisOwnEyes ----
EXTENDS Kit

Map == <<"########", "#......#", "#.##.#.#", "#.#..#.#", "#.#.##.#", "#......#", "########">>
Walls == CellsWith(Map, {"#"})
VARIABLES at, turn
Init == at = <<250, 250>> /\ turn = 180
Free(p) == {<<1 + ((p[1] + d[1]) \div 200), 1 + ((p[2] + d[2]) \div 200)>> : d \in {-40, 40} \X {-40, 40}} \cap Walls = {}
Next == \E keys \in KeysDown({"left", "right", "up", "down"}) :
    LET go == 7 * Axis(keys, "down", "up")  dx == (go * Sin(turn)) \div 1000  dy == -((go * Cos(turn)) \div 1000)
        a == IF Free(<<at[1] + dx, at[2]>>) THEN <<at[1] + dx, at[2]>> ELSE at  b == IF Free(<<a[1], a[2] + dy>>) THEN <<a[1], a[2] + dy>> ELSE a
    IN  at' = b /\ turn' = (turn + 3 * Axis(keys, "left", "right")) % 360
Eye == Camera3D(<<at[1], 100, at[2]>>, <<at[1] + Sin(turn), 100, at[2] - Cos(turn)>>, <<0, 1, 0>>, 70, CAMERA_PERSPECTIVE)
Draw == <<ClearBackground(<<120, 170, 220>>), Mode3D(Eye, <<DrawPlane(<<800, 0, 700>>, <<1600, 1400>>, <<110, 150, 100>>), {<<DrawCube(<<w[1] * 200 - 100, 100, w[2] * 200 - 100>>, 200, 200, 200, IF (w[1] + w[2]) % 2 = 0 THEN BEIGE ELSE <<196, 164, 120>>), DrawCubeWires(<<w[1] * 200 - 100, 100, w[2] * 200 - 100>>, 200, 200, 200, BROWN)>> : w \in Walls}, DrawSphere(<<1100, 80, 1100>>, 40, GOLD)>>), Say("find the ball of gold")>>
AlwaysInsideTheHouse == Free(at)
Small == turn % 90 = 0
Window == [title |-> "Through his own eyes", width |-> 640, height |-> 360, tps |-> 60]
====
