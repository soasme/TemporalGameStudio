---- MODULE LargeEnough ----
EXTENDS Kit

Text == 100    \* percent: 100 to 200
VARIABLE t
Init == t = 0
Next == t' = (t + 1) % 600
S(n) == (n * Text) \div 100
Draw == <<Room, DrawHearts(40, 50, 3, 4), DrawRectangleRounded(Rectangle(40, 330 - S(70), 560, S(60)), 20, 6, <<28, 30, 52>>), DrawText(IF t < 300 THEN "The well is dry." ELSE "Look in the old mill.", 60, 330 - S(70) + S(18), S(20), WHITE), DrawText("Find water", 600 - S(110), 50, S(20), GOLD)>>
Window == [title |-> "Large enough", width |-> 640, height |-> 360, tps |-> 60]
====
