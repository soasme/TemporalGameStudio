---- MODULE WindUpAJump ----
EXTENDS Kit

VARIABLES x, y, v, power
Init == x = 60 /\ y = 0 /\ v = 0 /\ power = 0
Next == \E keys \in KeysDown({"space"}) :
    LET holds == "space" \in keys /\ y = 0
        leap  == ~holds /\ power > 0 /\ y = 0
        up    == IF leap THEN 6 + power \div 5 ELSE IF y > 0 THEN v - 1 ELSE 0
    IN  /\ power' = (IF holds THEN Min(60, power + 1) ELSE IF leap THEN 0 ELSE power) /\ y' = Max(0, y + up) /\ v' = (IF y + up <= 0 THEN 0 ELSE up)
        /\ x' = IF y + up > 0 THEN Wrap(x + 5, 0, 640) ELSE x
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(x, 300 - y + power \div 8, 1, IF y > 0 THEN "jump" ELSE "stand"), DrawRectangle(0, 300, 640, 10, <<96, 190, 110>>), IF power > 0 THEN DrawBar(x - 25, 240, 50, 6, power, 60, IF power = 60 THEN RED ELSE GOLD) ELSE <<>>, Say("hold space, and let go")>>
Window == [title |-> "Wind up a jump", width |-> 640, height |-> 360, tps |-> 60]
====
