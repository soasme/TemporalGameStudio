---- MODULE TurnTheKnobsWhileItRuns ----
EXTENDS Kit

Speed    == 5
Jump     == 13
Falling  == 1
Bounces  == 0
VARIABLES x, y, v
Init == x = 320 /\ y = 0 /\ v = 0
Next == \E keys \in KeysDown({"left", "right", "space"}) :
    LET up == IF y = 0 THEN (IF "space" \in keys THEN Jump ELSE (Abs(v) * Bounces) \div 10) ELSE v - Max(1, Falling) IN
    x' = Wrap(x + Speed * Axis(keys, "left", "right"), 0, 640) /\ y' = Clamp(y + up, 0, 280) /\ v' = up
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(x, 300 - y, 1, IF y > 0 THEN "jump" ELSE "stand"), Say("arrows and space, and the sliders")>>
Window == [title |-> "Turn the knobs while it runs", width |-> 640, height |-> 360, tps |-> 60]
====
