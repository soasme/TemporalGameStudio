---- MODULE SoFarAndThenHome ----
EXTENDS Kit

Rope == 210
Home == <<460, 190>>
VARIABLES me, foe, mad
Init == me = <<80, 200>> /\ foe = Home /\ mad = FALSE
Next == \E keys \in KeysDown({"left", "right", "up", "down"}) :
    LET now == IF mad THEN Distance(foe, Home) < Rope ELSE Distance(foe, me) < 130 /\ Distance(foe, Home) < 40
    IN  me' = <<Clamp(me[1] + 4 * Axis(keys, "left", "right"), 20, 620), Clamp(me[2] + 4 * Axis(keys, "up", "down"), 60, 340)>> /\ mad' = now /\ foe' = StepTo(foe, IF now THEN me ELSE Home, 3)
Draw == <<Field, DrawCircleLines(Home[1], Home[2], Rope, <<255, 255, 255, 120>>), DrawThing(IF mad THEN "brute" ELSE "slime", foe[1], foe[2], 4), DrawHero(me[1], me[2] + 18, 1, "stand"), Say("wake him, and run")>>
Window == [title |-> "So far, and then home", width |-> 640, height |-> 360, tps |-> 60]
====
