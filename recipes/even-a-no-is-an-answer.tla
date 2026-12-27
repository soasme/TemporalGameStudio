---- MODULE EvenANoIsAnAnswer ----
EXTENDS Kit

With == 1
VARIABLES shots, no, flash
Init == shots = 4 /\ no = 0 /\ flash = 0
Next == \E taps \in KeysPressed({"space", "r"}) :
    LET fire == "space" \in taps
    IN  /\ shots' = (IF "r" \in taps THEN 4 ELSE IF fire /\ shots > 0 THEN shots - 1 ELSE shots)
        /\ no' = (IF fire /\ shots = 0 THEN 12 * With ELSE Max(0, no - 1)) /\ flash' = IF fire /\ shots > 0 THEN 5 ELSE Max(0, flash - 1)
Draw == LET d == IF no > 0 THEN 6 * ((no % 3) - 1) ELSE 0 IN
    <<Room, DrawThing("turret", 260 - flash + d, 190, 9), IF flash > 0 THEN DrawPoly(<<350, 172>>, 6, 34, 9 * flash, YELLOW) ELSE <<>>,
      {DrawRectangle(240 + 24 * i + d, 280, 14, 30, IF i <= shots THEN GOLD ELSE IF no > 0 THEN RED ELSE DARKGRAY) : i \in 1..4}, Say("space until it is empty. r reloads")>>
Sound == IF flash' = 5 THEN PlayToneEx("noise", 900, 100, 160, 70) ELSE IF no' = 12 THEN PlayToneEx("square", 160, 120, 60, 40) ELSE <<>>
Window == [title |-> "Even a no is an answer", width |-> 640, height |-> 360, tps |-> 60]
====
