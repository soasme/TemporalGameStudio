---- MODULE GoalsWithinGoals ----
EXTENDS Kit

VARIABLE n
Init == n = 0
Next == \E taps \in KeysPressed({"space"}) : n' = IF "space" \in taps THEN (n + 1) % 80 ELSE n
Row(y, name, v, most, color) == <<DrawText(name, 60, y, 20, WHITE), DrawBar(260, y + 4, 300, 14, v, most, color)>>
Draw == <<Room, Row(80, "this wave", n % 5, 5, LIME), Row(130, "this level", (n \div 5) % 4, 4, SKYBLUE), Row(180, "this world", n \div 20, 4, VIOLET), DrawThing("star", 320, 280, 5 + 3 * One(n % 5 = 0) + 3 * One(n % 20 = 0)), Say("space")>>
Sound == IF n' = n THEN <<>> ELSE IF n' % 20 = 0 THEN PlayToneEx("square", 500, 1500, 500, 35) ELSE IF n' % 5 = 0 THEN PlayToneEx("square", 500, 1000, 200, 30) ELSE PlayToneEx("sine", 500 + 60 * (n' % 5), 520 + 60 * (n' % 5), 60, 40)
Window == [title |-> "Goals within goals", width |-> 640, height |-> 360, tps |-> 60]
====
