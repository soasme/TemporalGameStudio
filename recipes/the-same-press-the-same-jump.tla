---- MODULE TheSamePressTheSameJump ----
EXTENDS Kit

VARIABLES y, v, line, last
Init == y = 0 /\ v = 0 /\ line = <<>> /\ last = <<>>
Next == \E keys \in KeysDown({"space"}), taps \in KeysPressed({"space"}) :
    LET up == IF y = 0 THEN (IF "space" \in taps THEN 15 ELSE 0) ELSE IF "space" \notin keys /\ v > 5 THEN 5 ELSE v - 1
    IN  y' = Max(0, y + up) /\ v' = (IF y + up <= 0 THEN 0 ELSE up) /\ (IF y = 0 /\ up = 15 THEN line' = <<15>> /\ last' = line ELSE line' = (IF y > 0 THEN Append(line, y') ELSE line) /\ UNCHANGED last)
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), [i \in DOMAIN last |-> DrawCircle(120 + 10 * i, 300 - last[i], 6, <<255, 255, 255, 140>>)], [i \in DOMAIN line |-> DrawCircle(120 + 10 * i, 300 - line[i], 3, RED)], DrawHero(120 + 10 * Len(line), 300 - y, 1, IF y > 0 THEN "jump" ELSE "stand"), Say("jump twice in the same way")>>
Window == [title |-> "The same press, the same jump", width |-> 640, height |-> 360, tps |-> 60]
====
