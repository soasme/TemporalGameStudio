---- MODULE DownIsFasterThanUp ----
EXTENDS Kit

With == 1
VARIABLES y, v      \* in tenths
Init == y = 0 /\ v = 0
Next == \E taps \in KeysPressed({"space"}) :
    LET up == IF y = 0 THEN (IF "space" \in taps THEN 130 ELSE 0) ELSE Max(-150, v - (IF v < 0 /\ With = 1 THEN 12 ELSE 6))
    IN  y' = Max(0, y + up) /\ v' = IF y + up <= 0 THEN 0 ELSE up
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(320, 300 - y \div 10, 1, IF y > 0 THEN "jump" ELSE "stand"), Say("feel how it comes down")>>
Window == [title |-> "Down is faster than up", width |-> 640, height |-> 360, tps |-> 60]
====
