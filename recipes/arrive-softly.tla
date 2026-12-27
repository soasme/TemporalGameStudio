---- MODULE ArriveSoftly ----
EXTENDS Kit

VARIABLE t
Init == t = 0
Next == t' = (t + 1) % 150
Row(n, name, x) == <<DrawText(name, 20, 34 + 74 * n, 20, GRAY), DrawRectangle(150, 60 + 74 * n, 420, 2, <<80, 84, 130>>), DrawThing("gem", 150 + x, 60 + 74 * n, 5)>>
Draw == LET s == Min(t, 60) IN <<Room, Row(0, "straight", 7 * s), Row(1, "EaseOut", EaseOut(0, 420, t, 60)), Row(2, "EaseIn", EaseIn(0, 420, t, 60)), Row(3, "EaseBack", EaseBack(0, 420, t, 60))>>
Window == [title |-> "Arrive softly", width |-> 640, height |-> 360, tps |-> 60]
====
