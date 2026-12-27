---- MODULE WhatYouCameForAndABitMore ----
EXTENDS Kit

VARIABLES t, more, sum
Init == t = 0 /\ more = FALSE /\ sum = 0
Next == \E taps \in KeysPressed({"space"}), luck \in 1..8 :
    IF t = 0 /\ "space" \in taps THEN t' = 1 /\ more' = (luck = 1) /\ sum' = sum + (IF luck = 1 THEN 4 ELSE 1) ELSE t' = (IF t = 0 \/ t = 60 THEN 0 ELSE t + 1) /\ UNCHANGED <<more, sum>>
Draw == <<Room, DrawThing(IF t > 0 THEN "opened" ELSE "chest", 320, 250, 9), IF t > 0 THEN DrawThing("coin", 320, EaseOut(230, 130, t, 30), 6) ELSE <<>>, IF t > 20 /\ more THEN {DrawThing("gem", 320 + 90 * d, EaseOut(230, 150, t - 20, 30), 6) : d \in {-1, 0, 1}} ELSE <<>>, Say("space opens it. won: " \o ToString(sum))>>
Effects == IF t' = 21 /\ more THEN Burst(<<320, 180>>, 50, SKYBLUE, 350, 600) ELSE <<>>
Window == [title |-> "What you came for, and a bit more", width |-> 640, height |-> 360, tps |-> 60]
====
