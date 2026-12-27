---- MODULE Trampoline ----
EXTENDS Kit

VARIABLES y, v, bent
Init == y = 100 /\ v = 0 /\ bent = 0
Next == \E keys \in KeysDown({"space"}) :
    LET up   == v - 1
        land == y + up <= 0
        off  == Min(20, 10 + (IF "space" \in keys THEN Abs(up) \div 2 + 3 ELSE 0))
    IN  y' = Max(0, y + up) /\ v' = (IF land THEN off ELSE up) /\ bent' = IF land THEN 10 ELSE Max(0, bent - 1)
Draw == <<Meadow, DrawRectangle(0, 330, 640, 30, <<96, 190, 110>>), DrawRectangle(262, 300 + bent, 116, 8, RED), DrawRectangle(262, 300, 6, 30, DARKGRAY), DrawRectangle(372, 300, 6, 30, DARKGRAY), DrawHero(320, 300 + bent - y, 1, IF v > 0 THEN "jump" ELSE "run2"), Say("hold space as you land")>>
Sound == IF bent' = 10 THEN PlayToneEx("sine", 200, 500, 150, 60) ELSE <<>>
Window == [title |-> "Trampoline", width |-> 640, height |-> 360, tps |-> 60]
====
