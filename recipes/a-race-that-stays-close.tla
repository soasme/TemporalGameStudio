---- MODULE ARaceThatStaysClose ----
EXTENDS Kit

With == 1
VARIABLES me, he, t
Init == me = 0 /\ he = 0 /\ t = 0
Next == \E keys \in KeysDown({"right"}) :
    LET gap == me - he  help == IF With = 0 \/ me > 5000 THEN 0 ELSE Clamp(gap \div 100, -5, 5)
    IN  IF me >= 6000 \/ he >= 6000 THEN me' = 0 /\ he' = 0 /\ t' = 0
        ELSE me' = me + (IF "right" \in keys THEN 17 ELSE 4) /\ he' = he + 11 + help + ((t \div 20) % 2) /\ t' = (t + 1) % 400
Draw == <<ClearBackground(<<70, 74, 90>>), {DrawRectangle(100 * i, 200, 50, 4, WHITE) : i \in 0..6}, DrawRectangle(600, 100, 10, 200, WHITE), DrawThing("car", me \div 10, 250, 5), DrawShape("car", he \div 10, 150, 5, SKYBLUE), Say("hold right, and let go, and look at him")>>
Window == [title |-> "A race that stays close", width |-> 640, height |-> 360, tps |-> 60]
====
