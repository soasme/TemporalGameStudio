---- MODULE WhereItComesFrom ----
EXTENDS Kit

VARIABLES bee, t
Init == bee = 0 /\ t = 0
Next == \E m \in MousePosition(640, 360) : bee' = Distance(m, <<320, 200>>) /\ t' = (t + 1) % 12
Draw == <<Meadow, DrawHero(320, 220, 1, "stand"), {DrawCircleLines(320, 200, 60 * i, <<255, 255, 255, 120>>) : i \in 1..3}, DrawBar(20, 330, 200, 10, Max(0, 300 - bee), 300, GOLD), Say("bring the mouse near his ears")>>
Sound == IF t' = 0 THEN PlayToneEx("square", 210, 230, 190, Clamp(60 - bee \div 5, 0, 60)) ELSE <<>>
Window == [title |-> "Where it comes from", width |-> 640, height |-> 360, tps |-> 60]
====
