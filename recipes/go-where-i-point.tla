---- MODULE GoWhereIPoint ----
EXTENDS Kit

VARIABLES at, goal, t
Init == at = <<100, 200>> /\ goal = <<100, 200>> /\ t = 0
Next == \E taps \in KeysPressed({"mouse_left"}), m \in MousePosition(640, 360) :
    /\ goal' = (IF "mouse_left" \in taps THEN <<m[1], Max(60, m[2])>> ELSE goal) /\ t' = (IF "mouse_left" \in taps THEN 20 ELSE Max(0, t - 1))
    /\ at' = StepTo(at, goal, 4)
Draw == <<Field, IF at # goal THEN DrawEllipseLines(goal[1], goal[2], 10 + t, 5 + t \div 2, WHITE) ELSE <<>>, DrawHero(at[1], at[2], IF goal[1] < at[1] THEN -1 ELSE 1, IF at = goal THEN "stand" ELSE IF ((at[1] + at[2]) \div 14) % 2 = 0 THEN "run1" ELSE "run2"), Say("click on the grass")>>
Window == [title |-> "Go where I point", width |-> 640, height |-> 360, tps |-> 60]
====
