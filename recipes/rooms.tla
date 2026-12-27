---- MODULE Rooms ----
EXTENDS Kit

VARIABLES at, t
Init == at = <<320, 200>> /\ t = 0
RoomOf(p) == <<p[1] \div 640, p[2] \div 360>>
Next == \E keys \in KeysDown({"left", "right", "up", "down"}) :
    LET to == <<Clamp(at[1] + 5 * Axis(keys, "left", "right"), 10, 1900), Clamp(at[2] + 5 * Axis(keys, "up", "down"), 30, 1070)>>
    IN  IF t > 0 THEN t' = t - 1 /\ UNCHANGED at ELSE at' = to /\ t' = IF RoomOf(to) # RoomOf(at) THEN 24 ELSE 0
Draw == LET r == RoomOf(at) IN <<ClearBackground(BLACK), Smooth("room", 400, Mode2D(Camera2D(<<0, 0>>, <<640 * r[1], 360 * r[2]>>, 0, 100),
    <<{<<DrawRectangle(640 * i + 4, 360 * j + 4, 632, 352, <<60 + 40 * i, 70 + 30 * j, 110>>), DrawText(<<"room", 3 * j + i + 1>>, 640 * i + 270, 360 * j + 150, 30, WHITE)>> : i \in 0..2, j \in 0..2}, DrawHero(at[1], at[2], 1, "stand")>>))>>
Window == [title |-> "Rooms", width |-> 640, height |-> 360, tps |-> 60]
====
