---- MODULE AMaze ----
EXTENDS Kit

Window == [title |-> "A maze", width |-> 640, height |-> 360, tps |-> 60]
VARIABLES open, path
Rooms_ == {<<2 * x, 2 * y>> : x \in 1..15, y \in 1..8}
Init == open = {<<2, 2>>} /\ path = <<<<2, 2>>>>
Next ==
    IF path = <<>> THEN \E taps \in KeysPressed({"space"}) : IF "space" \in taps THEN open' = {<<2, 2>>} /\ path' = <<<<2, 2>>>> ELSE UNCHANGED <<open, path>>
    ELSE LET at == path[Len(path)]  ways == {k \in DOMAIN Toward : <<at[1] + 2 * Toward[k][1], at[2] + 2 * Toward[k][2]>> \in Rooms_ \ open} IN
         IF ways = {} THEN path' = SubSeq(path, 1, Len(path) - 1) /\ UNCHANGED open
         ELSE \E k \in ways : LET to == <<at[1] + 2 * Toward[k][1], at[2] + 2 * Toward[k][2]>> IN open' = open \cup {to, <<at[1] + Toward[k][1], at[2] + Toward[k][2]>>} /\ path' = Append(path, to)
Draw == <<ClearBackground(<<28, 30, 52>>), {DrawRectangleRec(CellRec(c, 20), <<120, 124, 170>>) : c \in open}, [i \in DOMAIN path |-> DrawRectangleRec(CellRec(path[i], 20), GOLD)], IF path = <<>> THEN Say("space for another") ELSE <<>>>>
====
