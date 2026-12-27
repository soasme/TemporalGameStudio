---- MODULE AgainAtOnce ----
EXTENDS Kit

With == 1
VARIABLES x, dead, tries
Init == x = 40 /\ dead = 0 /\ tries = 1
Gate(t) == (t \div 40) % 2 = 0
Next == \E keys \in KeysDown({"right"}) :
    LET hit == dead = 0 /\ x \in {200, 201, 202, 203, 204, 320, 321, 322, 323, 324, 440, 441, 442, 443, 444} /\ Scatter(x + tries) < 45
    IN  IF dead > 0 THEN dead' = dead - 1 /\ x' = (IF dead = 1 THEN 40 ELSE x) /\ tries' = (IF dead = 1 THEN (tries + 1) % 1000 ELSE tries)
        ELSE dead' = (IF hit THEN (IF With = 1 THEN 12 ELSE 200) ELSE 0) /\ x' = (IF x > 600 THEN 40 ELSE x + 5 * One("right" \in keys)) /\ UNCHANGED tries
Music == PlayTune(<<MidiNote(57), MidiNote(64), MidiNote(60), MidiNote(64)>>, 160, "triangle", 35)
Draw == <<Night, DrawSolids({Rectangle(0, 300, 640, 60)}), {DrawTriangle(<<180 + 120 * i, 300>>, <<220 + 120 * i, 300>>, <<200 + 120 * i, 270>>, RED) : i \in 0..2}, IF dead > 0 /\ With = 0 THEN <<DrawRectangle(0, 0, 640, 360, <<0, 0, 0, 200>>), DrawTextCentered("you have failed. loading...", 320, 160, 30, WHITE)>> ELSE DrawHero(x, 300, 1, IF dead > 0 THEN "hurt" ELSE IF (x \div 14) % 2 = 0 THEN "run1" ELSE "run2"), Say("hold right. try number " \o ToString(tries))>>
Window == [title |-> "Again, at once", width |-> 640, height |-> 360, tps |-> 60]
====
