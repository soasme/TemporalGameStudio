---- MODULE MusicThatKnows ----
EXTENDS Kit

VARIABLES x
Init == x = 60
Far == Abs(500 - x)
Next == \E keys \in KeysDown({"left", "right"}) : x' = Clamp(x + 4 * Axis(keys, "left", "right"), 20, 440)
Low  == <<MidiNote(40), 0, MidiNote(40), MidiNote(43), 0, MidiNote(40), MidiNote(38), 0>>
High == <<MidiNote(64), MidiNote(67), MidiNote(71), MidiNote(67), MidiNote(63), MidiNote(67), MidiNote(71), MidiNote(74)>>
Music == IF Far > 330 THEN PlayTune(Low, 260, "triangle", 40) ELSE IF Far > 160 THEN PlayTune(High, 200, "triangle", 35) ELSE PlayTune(High, 110, "square", 25)
Draw == <<Night, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawThing("brute", 520, 264, -6), DrawHero(x, 300, 1, IF (x \div 12) % 2 = 0 THEN "run1" ELSE "run2"), {DrawCircleLines(520, 264, r, <<220, 73, 73, 120>>) : r \in {180, 350}}, Say("walk up to him")>>
Window == [title |-> "Music that knows", width |-> 640, height |-> 360, tps |-> 60]
====
