---- MODULE SoManyInARow ----
EXTENDS Kit

Time == 60
VARIABLES n, left, best
Init == n = 0 /\ left = 0 /\ best = 0
Next == \E taps \in KeysPressed({"space"}) :
    LET hit == "space" \in taps
    IN  /\ left' = (IF hit THEN Max(20, Time - n) ELSE Max(0, left - 1)) /\ n' = (IF hit THEN n + 1 ELSE IF left <= 1 THEN 0 ELSE n) /\ best' = Max(best, n')
Draw == <<Room, IF n > 0 THEN <<DrawTextCentered(n, 320, 130 - Min(n, 30), 40 + Min(80, 4 * n), IF n > 9 THEN GOLD ELSE WHITE), DrawBar(220, 270, 200, 10, left, Time, IF n > 9 THEN GOLD ELSE SKYBLUE)>> ELSE <<>>, Say("keep on pressing space. best: " \o ToString(best))>>
Sound == IF n' > n THEN PlayTone(MidiNote(55 + Min(n, 24)), 60) ELSE <<>>
Window == [title |-> "So many in a row", width |-> 640, height |-> 360, tps |-> 60]
====
