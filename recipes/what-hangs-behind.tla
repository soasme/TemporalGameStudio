---- MODULE WhatHangsBehind ----
EXTENDS Kit

VARIABLES x, tail
Init == x = 320 /\ tail = [i \in 1..7 |-> <<3200, 2600>>]      \* tenths
Next == \E keys \in KeysDown({"left", "right"}) :
    LET to == Wrap(x + 6 * Axis(keys, "left", "right"), 0, 640)
        jump == Abs(to - x) > 100
        Ahead(i) == IF i = 1 THEN <<10 * to, 2700>> ELSE tail[i - 1]
    IN  x' = to /\ tail' = [i \in 1..7 |-> IF jump THEN <<10 * to, 2700>> ELSE <<tail[i][1] + ((Ahead(i)[1] - tail[i][1]) * 2) \div 5, tail[i][2] + (Ahead(i)[2] + 45 - tail[i][2]) \div 3>>]
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), [i \in 1..7 |-> DrawCircle(tail[i][1] \div 10, tail[i][2] \div 10, 11 - i, RED)], DrawHero(x, 300, 1, IF (x \div 14) % 2 = 0 THEN "run1" ELSE "run2"), Say("run, and stop")>>
Window == [title |-> "What hangs behind", width |-> 640, height |-> 360, tps |-> 60]
====
