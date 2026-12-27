---- MODULE AFieldToSow ----
EXTENDS Kit

VARIABLES plots, at, corn
Ripe == 300
Init == plots = [i \in 1..12 |-> 0] /\ at = 1 /\ corn = 3
Next == \E taps \in KeysPressed(DOMAIN Toward \cup {"space"}) :
    LET do == "space" \in taps  p == plots[at]  sow == do /\ p = 0 /\ corn > 0  reap == do /\ p \in Ripe..(2 * Ripe) IN
    /\ at' = Clamp(at + Axis(taps, "left", "right") + 6 * Axis(taps, "up", "down"), 1, 12) /\ corn' = Min(99, corn - One(sow) + 3 * One(reap))
    /\ plots' = [i \in 1..12 |-> IF i = at /\ sow THEN 1 ELSE IF (i = at /\ reap) \/ plots[i] > 2 * Ripe THEN 0 ELSE IF plots[i] > 0 THEN plots[i] + 1 ELSE 0]
Draw == <<Meadow, DrawRectangle(0, 100, 640, 260, <<96, 170, 100>>), {LET x == 70 + 100 * ((i - 1) % 6)  y == 170 + 110 * ((i - 1) \div 6)  a == plots[i] IN <<DrawRectangleRounded(Rectangle(x - 40, y - 24, 80, 60), 20, 6, <<120, 84, 60>>), IF a = 0 THEN <<>> ELSE {DrawRectangle(x + 16 * k - 2, y + 26 - Min(44, a \div 7), 4, Min(44, a \div 7), IF a < Ripe THEN LIME ELSE IF a < 2 * Ripe - 60 THEN GOLD ELSE BROWN) : k \in -2..2}, IF i = at THEN DrawRectangleLinesEx(Rectangle(x - 42, y - 26, 84, 64), 3, WHITE) ELSE <<>>>> : i \in 1..12}, Say("space sows, and reaps what is gold. corn: " \o ToString(corn))>>
AlwaysACorn == corn >= 0
Window == [title |-> "A field to sow", width |-> 640, height |-> 360, tps |-> 60]
====
