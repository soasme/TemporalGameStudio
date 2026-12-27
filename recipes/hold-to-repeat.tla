---- MODULE HoldToRepeat ----
EXTENDS Kit

Wait  == 10
Every == 3
VARIABLES at, held
Init == at = 5 /\ held = 0
Next == \E keys \in KeysDown({"left", "right"}) :
    LET go  == Axis(keys, "left", "right")  n == IF go = 0 THEN 0 ELSE held + 1
        now == n = 1 \/ (n > Wait /\ (n - Wait) % Every = 0)
    IN  held' = (IF n > 60 THEN n - Every * 10 ELSE n) /\ at' = IF now THEN Clamp(at + go, 1, 16) ELSE at
Draw == <<Room, {DrawRectangle(i * 36 - 4, 160, 34, 34, IF i = at THEN GOLD ELSE <<70, 74, 120>>) : i \in 1..16}, DrawBar(260, 230, 120, 8, held, Wait, SKYBLUE), Say("tap, then hold")>>
Window == [title |-> "Hold to repeat", width |-> 640, height |-> 360, tps |-> 60]
====
