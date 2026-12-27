---- MODULE ThreeLanes ----
EXTENDS Kit

Window == [title |-> "Three lanes", width |-> 640, height |-> 360, tps |-> 10]
VARIABLES lane, road, run
Init == lane = 2 /\ road = [i \in 1..10 |-> {}] /\ run = 0
Next == \E taps \in KeysPressed({"up", "down"}), new \in {{}, {1}, {2}, {3}, {1, 2}, {2, 3}, {1, 3}} :
    LET to == Clamp(lane + Axis(taps, "up", "down"), 1, 3)
    IN  /\ (new = {} \/ (road[10] = {} /\ road[9] = {})) /\ lane' = to
        /\ road' = (IF to \in road[2] THEN [i \in 1..10 |-> {}] ELSE Append(Tail(road), new)) /\ run' = IF to \in road[2] THEN 0 ELSE run + 1
Draw == <<ClearBackground(<<70, 74, 90>>), {DrawRectangle(((i * 80 - run * 64) % 720) - 40, 100 + 85 * l, 40, 4, WHITE) : i \in 0..8, l \in 1..2},
          [i \in DOMAIN road |-> {Smooth(<<"box", run + i, l>>, 100, DrawThing("crate", 64 * i - 32, 60 + 85 * l, 5)) : l \in road[i]}], Smooth("car", 100, DrawThing("car", 60, 60 + 85 * lane, 5)), Say(ToString(run) \o " along the road")>>
====
