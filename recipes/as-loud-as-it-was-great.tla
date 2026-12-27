---- MODULE AsLoudAsItWasGreat ----
EXTENDS Kit

VARIABLES t, size
Init == t = 0 /\ size = 1
Next == \E taps \in KeysPressed({"1", "2", "3"}) :
    IF taps # {} THEN t' = 1 /\ size' = (IF "3" \in taps THEN 3 ELSE IF "2" \in taps THEN 2 ELSE 1) ELSE t' = (IF t = 0 \/ t >= 60 * size THEN 0 ELSE t + 1) /\ UNCHANGED size
Draw == <<IF t > 0 /\ size = 3 THEN Night ELSE Room, IF t > 0 /\ size = 3 THEN {DrawCircleSector(<<320, 180>>, 420, 30 * i + t, 30 * i + 14 + t, 4, <<255, 220, 120, 60>>) : i \in 0..11} ELSE <<>>,
          DrawThing(<<"coin", "gem", "star">>[size], 320, 190 - (IF t > 0 THEN EaseBack(0, 20 * size, t, 30) ELSE 0), IF t = 0 THEN 5 ELSE 5 + 2 * size), IF t > 0 /\ size > 1 THEN DrawTextCentered(<<"", "a gem!", "THE STAR">>[size], 320, 270, 14 * size + 6, GOLD) ELSE <<>>, Say("1, 2 or 3")>>
Effects == IF t' = 1 THEN Burst(<<320, 180>>, <<4, 20, 90>>[size'], GOLD, 100 + 150 * size', 300 * size') ELSE IF size = 3 /\ t % 40 = 20 THEN Burst(<<120 + 4 * Scatter(t), 100>>, 30, PINK, 250, 700) ELSE <<>>
Sound == IF t' = 1 THEN [i \in 1..(3 * size' - 2) |-> PlayToneEx("sine", MidiNote(60 + (<<12, 16, 19, 24, 19, 24, 28>>[i])), MidiNote(60 + (<<12, 16, 19, 24, 19, 24, 28>>[i])), 120 * i, 30)] ELSE <<>>
Window == [title |-> "As loud as it was great", width |-> 640, height |-> 360, tps |-> 60]
====
