---- MODULE FastLooksWide ----
EXTENDS Kit

With == 1
VARIABLES x, v
Init == x = 0 /\ v = 0
Next == \E keys \in KeysDown({"right"}) : v' = Approach(v, IF "right" \in keys THEN 200 ELSE 0, 2) /\ x' = (x + v \div 10) % 6400
Draw == <<Meadow, Mode2D(Camera2D(<<220 - (With * v) \div 4, 300>>, <<x, 300>>, 0, 130 - (With * v) \div 4), <<DrawRectangle(x - 900, 300, 2400, 200, <<70, 74, 90>>), {DrawRectangle((((x \div 100) + i) * 100), 330, 50, 6, WHITE) : i \in -9..14}, {DrawThing("tree", ((x \div 200) + i) * 200, 262, 8) : i \in -5..7}, DrawThing("car", x, 296, 6)>>),
          IF With = 1 /\ v > 90 THEN {DrawRectangle((Scatter(i) * 7 + 640 - ((x * (2 + (i % 3))) % 640)) % 640, 60 + 40 * i, v \div 3, 2, <<255, 255, 255, v \div 2>>) : i \in 1..7} ELSE <<>>, Say("hold right")>>
Window == [title |-> "Fast looks wide", width |-> 640, height |-> 360, tps |-> 60]
====
