---- MODULE TheyTakeTurns ----
EXTENDS Kit

With == 1
Tokens == 2
VARIABLES foes, t
Init == foes = [i \in 1..6 |-> 0] /\ t = 0      \* 0 waits, else the ticks of an attack
Busy == {i \in DOMAIN foes : foes[i] > 0}
Next == \E i \in DOMAIN foes :
    LET go == t % 15 = 0 /\ foes[i] = 0 /\ (With = 0 \/ Cardinality(Busy) < Tokens)
    IN  t' = (t + 1) % 360 /\ foes' = [j \in DOMAIN foes |-> IF j = i /\ go THEN 60 ELSE Max(0, foes[j] - 1)]
Draw == <<Field, DrawHero(320, 220, 1, "stand"), [i \in DOMAIN foes |-> LET f == foes[i]  near == IF f = 0 THEN 140 ELSE 140 - (Sin(3 * (60 - f)) * 100) \div 1000  p == Polar(<<320, 200>>, 60 * i + t, near) IN DrawThing(IF f > 0 THEN "brute" ELSE "slime", p[1], p[2], 4)], Say("two at a time")>>
NeverTooMany == Cardinality(Busy) <= Tokens
Window == [title |-> "They take turns", width |-> 640, height |-> 360, tps |-> 60]
====
