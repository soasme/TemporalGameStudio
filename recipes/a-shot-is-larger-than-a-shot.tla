---- MODULE AShotIsLargerThanAShot ----
EXTENDS Kit

With == 1
VARIABLES shots, t
Init == shots = {} /\ t = 0
Next == \E taps \in KeysPressed({"space"}) :
    /\ t' = (IF "space" \in taps THEN 8 ELSE Max(0, t - 1)) /\ shots' = {s + 14 : s \in {s \in shots : s < 660}} \cup (IF "space" \in taps THEN {200} ELSE {})
Draw == <<Room, DrawThing("turret", 140 - With * 2 * t, 190, 8), IF t > 5 /\ With = 1 THEN <<DrawPoly(<<220, 174>>, 5, 44, 20 * t, YELLOW), DrawPoly(<<220, 174>>, 5, 24, 30 * t, WHITE)>> ELSE <<>>,
          {IF With = 1 THEN DrawRectangleRounded(Rectangle(s, 166, 30, 16), 100, 6, YELLOW) ELSE DrawRectangle(s, 173, 6, 2, GRAY) : s \in shots}, Say("space shoots")>>
Sound == IF t' = 8 THEN (IF With = 1 THEN PlayToneEx("noise", 1200, 80, 200, 80) ELSE PlayToneEx("square", 400, 400, 30, 20)) ELSE <<>>
Window == [title |-> "A shot is larger than a shot", width |-> 640, height |-> 360, tps |-> 60]
====
