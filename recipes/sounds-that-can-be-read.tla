---- MODULE SoundsThatCanBeRead ----
EXTENDS Kit

VARIABLES t, last, side
Init == t = 0 /\ last = "" /\ side = 1
What == <<"a door creaks", "steps", "a growl", "glass breaks">>
Next == \E keys \in KeysDown({"space"}), i \in 1..4, s \in {-1, 1} : IF t = 0 THEN t' = 120 /\ last' = What[i] /\ side' = s ELSE t' = t - 1 /\ UNCHANGED <<last, side>>
Draw == <<ClearBackground(<<16, 16, 28>>), DrawCircleGradient(320, 200, 160, <<70, 66, 90>>, <<16, 16, 28>>), DrawHero(320, 220, 1, "stand"), IF t > 30 THEN <<DrawRectangle(170, 290, 300, 40, <<0, 0, 0, 200>>), DrawTextCentered("[" \o last \o "]", 320, 300, 20, WHITE), DrawPoly(<<IF side = 1 THEN 490 ELSE 150, 310>>, 3, 14, IF side = 1 THEN 0 ELSE 180, GOLD)>> ELSE <<>>, Say("something is out there")>>
Sound == IF t' = 120 THEN PlayToneEx("noise", IF last' = "glass breaks" THEN 4000 ELSE 300, 80, 250, 50) ELSE <<>>
Window == [title |-> "Sounds that can be read", width |-> 640, height |-> 360, tps |-> 60]
====
