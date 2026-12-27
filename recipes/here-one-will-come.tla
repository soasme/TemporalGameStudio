---- MODULE HereOneWillCome ----
EXTENDS Kit

With == 1
VARIABLES me, at, t
Init == me = <<320, 200>> /\ at = <<200, 200>> /\ t = 0
Next == \E keys \in KeysDown({"left", "right", "up", "down"}) :
    /\ me' = <<Clamp(me[1] + 4 * Axis(keys, "left", "right"), 20, 620), Clamp(me[2] + 4 * Axis(keys, "up", "down"), 60, 340)>>
    /\ t' = (t + 1) % 130 /\ at' = IF t = 129 THEN <<Clamp(me[1] + Scatter(me[1] + me[2]) - 50, 30, 610), Clamp(me[2] + Scatter(me[2]) - 50, 70, 330)>> ELSE at
Draw == <<Field, IF t < 45 /\ With = 1 THEN <<DrawEllipse(at[1], at[2] + 10, t \div 2 + 4, t \div 5 + 2, <<0, 0, 0, 90>>), DrawRing(at, 30 - t \div 3, 33 - t \div 3, 0, 360, 24, RED)>> ELSE <<>>, IF t >= 45 THEN DrawThing("brute", at[1], at[2] - Max(0, 60 - 8 * (t - 45)), 4) ELSE <<>>, DrawHero(me[1], me[2] + 18, 1, "stand"), Say("walk about")>>
Effects == IF t' = 53 THEN <<Shake(5, 150), Burst(at, 12, BEIGE, 150, 300)>> ELSE <<>>
Window == [title |-> "Here one will come", width |-> 640, height |-> 360, tps |-> 60]
====
