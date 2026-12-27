---- MODULE YourOwnKeys ----
EXTENDS Kit

Deeds == <<"left", "right", "jump">>
Keys == {"a", "d", "j", "k", "space", "left", "right", "up"}
VARIABLES map, ask, x, y, v
Init == map = <<"left", "right", "space">> /\ ask = 0 /\ x = 320 /\ y = 0 /\ v = 0
Next == \E keys \in KeysDown(Keys), taps \in KeysPressed(Keys \cup {"enter"}) :
    IF ask > 0
    THEN /\ UNCHANGED <<x, y, v>>
         /\ IF taps \cap Keys = {} THEN UNCHANGED <<map, ask>> ELSE LET k == CHOOSE k \in taps \cap Keys : TRUE IN map' = [i \in 1..3 |-> IF i = ask THEN k ELSE IF map[i] = k THEN map[ask] ELSE map[i]] /\ ask' = (ask + 1) % 4
    ELSE LET up == IF y = 0 THEN (IF map[3] \in taps THEN 14 ELSE 0) ELSE v - 1 IN
         /\ ask' = One("enter" \in taps) /\ UNCHANGED map /\ x' = Clamp(x + 5 * Axis(keys, map[1], map[2]), 20, 620) /\ y' = Max(0, y + up) /\ v' = IF y + up <= 0 THEN 0 ELSE up
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(x, 300 - y, 1, IF y > 0 THEN "jump" ELSE "stand"), [i \in 1..3 |-> <<DrawText(Deeds[i], 40, 30 + 30 * i, 20, DARKBLUE), DrawText(IF ask = i THEN "press a key" ELSE map[i], 120, 30 + 30 * i, 20, IF ask = i THEN RED ELSE BLACK)>>], Say(IF ask > 0 THEN "which key is it to be?" ELSE "enter: choose the keys")>>
AlwaysThreeKeys == Cardinality(Range(map)) = 3
Window == [title |-> "Your own keys", width |-> 640, height |-> 360, tps |-> 60]
====
