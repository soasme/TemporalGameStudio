---- MODULE ShowTheGoalFirst ----
EXTENDS Kit

VARIABLES x, t      \* t: 0 is over
Init == x = 200 /\ t = 1
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"space"}) :
    IF t > 0 THEN t' = (IF "space" \in taps \/ t = 210 THEN 0 ELSE t + 1) /\ UNCHANGED x
    ELSE x' = Clamp(x + 6 * Axis(keys, "left", "right"), 20, 1900) /\ t' = One("space" \in taps)
Cam == LET me == Clamp(x, 320, 1600) IN IF t = 0 THEN me ELSE IF t < 70 THEN EaseBoth(me, 1600, t, 70) ELSE IF t < 140 THEN 1600 ELSE EaseBoth(1600, me, t - 140, 70)
Draw == <<Meadow, Mode2D(Camera2D(<<320, 0>>, <<Cam, 0>>, 0, 100), <<DrawSolids({Rectangle(0, 300, 2000, 60)}), {DrawThing("tree", 170 * i, 262, 8) : i \in 1..9}, DrawThing("flag", 1800, 250, 10), DrawHero(x, 300, 1, IF (x \div 14) % 2 = 0 THEN "run1" ELSE "run2")>>),
          IF t > 0 THEN <<DrawRectangle(0, 0, 640, 40, BLACK), DrawRectangle(0, 320, 640, 40, BLACK), DrawText("space: go on", 500, 330, 20, GRAY)>> ELSE Say("space shows it again")>>
Window == [title |-> "Show the goal first", width |-> 640, height |-> 360, tps |-> 60]
====
