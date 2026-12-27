---- MODULE Fire ----
EXTENDS Kit

VARIABLE t
Init == t = 0
Next == t' = (t + 1) % 400
Spark(i) == LET age == (t + 10 * i) % 40 IN <<320 + (Sin(age * 14 + 90 * i) * (6 + age \div 2)) \div 1000, 290 - (age * 7) \div 2, Max(1, 26 - (age * 5) \div 8), age>>
Draw == <<Night, {DrawCircleGradient(320, 250, 170 + (Sin(9 * t) * 12) \div 1000, <<255, 150, 60, 90>>, <<255, 150, 60, 0>>)}, DrawRectangle(0, 300, 640, 60, <<40, 36, 60>>), DrawLineEx(<<280, 300>>, <<360, 284>>, 12, BROWN), DrawLineEx(<<280, 284>>, <<360, 300>>, 12, DARKBROWN),
          [i \in 1..40 |-> LET s == Spark(i) IN DrawCircle(s[1], s[2], s[3], IF s[4] < 10 THEN <<255, 236, 150, 200>> ELSE IF s[4] < 22 THEN <<255, 160, 60, 180>> ELSE <<210, 70, 50, 120>>)], DrawHero(220, 302, 1, "stand"), DrawHero(430, 302, -1, "stand"), Say("no key does anything here")>>
Window == [title |-> "Fire", width |-> 640, height |-> 360, tps |-> 60]
====
