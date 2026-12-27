---- MODULE UpAndRest ----
EXTENDS Kit

VARIABLES t, x
Hard(a) == 2 + a \div 200 + ((a % 240) * (a % 240)) \div 9000 - (IF a % 240 > 180 THEN ((a % 240) - 180) \div 7 ELSE 0)
Init == t = 0 /\ x = 320
Next == \E keys \in KeysDown({"left", "right"}) : t' = (t + 1) % 960 /\ x' = Clamp(x + 5 * Axis(keys, "left", "right"), 20, 620)
Draw == <<Night, DrawSolids({Rectangle(0, 300, 640, 60)}), {DrawRectangle((2 * i) \div 3, 356 - 6 * Clamp(Hard(i), 0, 9), 7, 6 * Clamp(Hard(i), 0, 9), IF i < t THEN GOLD ELSE <<150, 110, 90>>) : i \in {10 * k : k \in 0..95}},
          {LET y == (Scatter(i) * 4 + t * 4) % 420 IN DrawThing("bomb", (Scatter(i * 7 + (Scatter(i) * 4 + t * 4) \div 420) * 6) + 20, y - 40, 3) : i \in 1..Clamp(Hard(t), 1, 9)}, DrawHero(x, 300, 1, "stand"), Say("the line below is how hard it is")>>
Window == [title |-> "Up, and rest", width |-> 640, height |-> 360, tps |-> 60]
====
