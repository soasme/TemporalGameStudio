---- MODULE HitItOnTheBeat ----
EXTENDS Kit

Beat == 30     \* ticks
VARIABLES t, last, n
Init == t = 0 /\ last = "" /\ n = 0
Next == \E taps \in KeysPressed({"space"}) :
    LET off == Min(t, Beat - t)  hit == "space" \in taps
    IN  /\ t' = (t + 1) % Beat /\ last' = (IF hit THEN (IF off <= 2 THEN "perfect" ELSE IF off <= 6 THEN "good" ELSE "missed") ELSE last) /\ n' = IF hit THEN (IF off <= 6 THEN n + 1 ELSE 0) ELSE n
Draw == <<Night, DrawRing(<<320, 190>>, 40, 46, 0, 360, 40, WHITE), DrawRing(<<320, 190>>, 40 + 3 * (Beat - t), 43 + 3 * (Beat - t), 0, 360, 40, GOLD), DrawTextCentered(last, 320, 290, 30, IF last = "perfect" THEN GOLD ELSE IF last = "good" THEN LIME ELSE GRAY), DrawTextCentered(n, 320, 170, 40, WHITE), Say("space when the rings meet")>>
Sound == << IF t' = 0 THEN PlayToneEx("noise", 900, 200, 50, 50) ELSE <<>>, IF n' > n THEN PlayTone(MidiNote(60 + (<<0, 3, 5, 7, 10>>[1 + (n % 5)])), 150) ELSE <<>> >>
Window == [title |-> "Hit it on the beat", width |-> 640, height |-> 360, tps |-> 60]
====
