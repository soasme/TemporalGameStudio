---- MODULE YouHearItBeforeYouSeeIt ----
EXTENDS Kit

With == 1
Warn == 35
VARIABLES t, side, x
Init == t = 0 /\ side = 1 /\ x = 320
Next == \E keys \in KeysDown({"left", "right"}), s \in {-1, 1} :
    t' = (t + 1) % 120 /\ side' = (IF t = 119 THEN s ELSE side) /\ x' = Clamp(x + 6 * Axis(keys, "left", "right"), 40, 600)
Danger == IF side = 1 THEN Rectangle(320, 40, 320, 260) ELSE Rectangle(0, 40, 320, 260)
Draw == <<Night, IF t >= 60 + Warn /\ t < 75 + Warn THEN DrawRectangleRec(Danger, <<255, 120, 90, 180>>) ELSE IF t \in 60..(60 + Warn) /\ With = 1 THEN DrawText("!", 320 + side * 280, 150, 60, RED) ELSE <<>>,
          DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(x, 300, 1, IF t \in (60 + Warn)..(75 + Warn) /\ (x > 320) = (side = 1) THEN "hurt" ELSE "stand"), Say("high is right, low is left: go to the other side")>>
Sound == IF With = 1 /\ t' = 60 THEN PlayToneEx("sine", IF side = 1 THEN 1100 ELSE 260, IF side = 1 THEN 1400 ELSE 200, 300, 70) ELSE IF t' = 60 + Warn THEN PlayToneEx("noise", 600, 60, 300, 80) ELSE <<>>
Window == [title |-> "You hear it before you see it", width |-> 640, height |-> 360, tps |-> 60]
====
