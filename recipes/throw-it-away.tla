---- MODULE ThrowItAway ----
EXTENDS Kit

VARIABLES dot, line
Init == dot = <<320, 180>> /\ line = <<>>
Next == \E keys \in KeysDown({"left", "right", "up", "down"}) :
    LET to == <<Wrap(dot[1] + 4 * Axis(keys, "left", "right"), 0, 640), Wrap(dot[2] + 4 * Axis(keys, "up", "down"), 0, 360)>> IN
    dot' = to /\ line' = IF to = dot THEN line ELSE Append(IF Len(line) > 90 THEN Tail(line) ELSE line, dot)
Draw == <<ClearBackground(RAYWHITE), [i \in DOMAIN line |-> DrawCircle(line[i][1], line[i][2], 2 + i \div 20, <<200, 200, 220>>)], DrawCircleV(dot, 10, BLACK), Say("what happens when it meets its own line? you say.")>>
Window == [title |-> "Throw it away", width |-> 640, height |-> 360, tps |-> 60]
====
