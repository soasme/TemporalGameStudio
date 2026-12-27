---- MODULE AWhiteFlash ----
EXTENDS Kit

With == 1
VARIABLES flash, who
Init == flash = 0 /\ who = 1
Next == \E taps \in KeysPressed({"space"}), i \in 1..5 :
    IF "space" \in taps THEN flash' = 5 /\ who' = i ELSE flash' = Max(0, flash - 1) /\ UNCHANGED who
Draw == <<Room, DrawSolids({Rectangle(0, 300, 640, 60)}), [i \in 1..5 |-> IF With = 1 /\ who = i /\ flash > 0 THEN DrawShape("brute", 110 * i - 10, 270, 5, WHITE) ELSE DrawThing("brute", 110 * i - 10, 270, 5)], Say("space hits one of them. which?")>>
Sound == IF flash' = 5 THEN PlayToneEx("noise", 700, 200, 90, 60) ELSE <<>>
Window == [title |-> "A white flash", width |-> 640, height |-> 360, tps |-> 60]
====
