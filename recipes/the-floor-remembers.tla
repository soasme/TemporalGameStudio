---- MODULE TheFloorRemembers ----
EXTENDS Kit

Most == 40
VARIABLES marks, at
Init == marks = <<>> /\ at = <<320, 200>>
Next == \E taps \in KeysPressed({"mouse_left"}), m \in MousePosition(640, 360) :
    at' = m /\ marks' = IF "mouse_left" \in taps THEN (IF Len(marks) = Most THEN Tail(marks) ELSE marks) \o <<[x |-> m[1], y |-> m[2], r |-> 12 + ((m[1] * 7 + m[2]) % 14)]>> ELSE marks
Draw == <<Field, [i \in DOMAIN marks |-> <<DrawCircle(marks[i].x, marks[i].y, marks[i].r + 6, <<60, 80, 60, 90>>), DrawCircle(marks[i].x, marks[i].y, marks[i].r, <<40, 50, 44, 160>>)>>], DrawCircleLines(at[1], at[2], 14, RED), DrawLine(at[1] - 20, at[2], at[1] + 20, at[2], RED), DrawLine(at[1], at[2] - 20, at[1], at[2] + 20, RED), Say("click, and see what you have done")>>
Effects == IF Len(marks') > Len(marks) THEN <<Burst(at, 20, ORANGE, 250, 350), Shake(4, 120)>> ELSE <<>>
Sound == IF Len(marks') > Len(marks) THEN PlayToneEx("noise", 400, 60, 260, 70) ELSE <<>>
Window == [title |-> "The floor remembers", width |-> 640, height |-> 360, tps |-> 60]
====
