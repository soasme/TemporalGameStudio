---- MODULE ACarThatDrifts ----
EXTENDS Kit

Grip == 6      \* percent of the way in each tick
VARIABLES at, v, points      \* at and v in tenths
Init == at = <<3200, 1800>> /\ v = <<0, 0>> /\ points = 270
Next == \E keys \in KeysDown({"left", "right", "up"}) :
    LET way  == (points + 4 * Axis(keys, "left", "right")) % 360
        want == IF "up" \in keys THEN Polar(<<0, 0>>, way, 60) ELSE <<0, 0>>
        Slide(i) == v[i] + ((want[i] - v[i]) * Grip + 50 * Sign(want[i] - v[i])) \div 100
    IN  points' = way /\ v' = <<Slide(1), Slide(2)>> /\ at' = <<Wrap(at[1] + v[1], 0, 6400), Wrap(at[2] + v[2], 0, 3600)>>
Draw == LET p == <<at[1] \div 10, at[2] \div 10>> IN
    <<ClearBackground(<<70, 74, 90>>), {DrawRectangle(80 * i, 178, 40, 4, WHITE) : i \in 0..7}, DrawRectanglePro(Rectangle(p[1], p[2], 40, 22), <<20, 11>>, points, RED), DrawCircleV(Polar(p, points, 14), 6, SKYBLUE), Say("up drives, left and right steer")>>
Window == [title |-> "A car that drifts", width |-> 640, height |-> 360, tps |-> 60]
====
