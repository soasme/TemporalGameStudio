---- MODULE SilenceIsLouder ----
EXTENDS Kit

VARIABLE t
Init == t = 0
Next == \E taps \in KeysPressed({"space"}) : t' = IF t = 0 THEN One("space" \in taps) ELSE (t + 1) % 200
Music == IF t = 0 THEN PlayTune(<<MidiNote(57), MidiNote(60), MidiNote(64), MidiNote(60)>>, 200, "triangle", 45) ELSE IF t < 80 THEN <<>> ELSE PlayTune(<<MidiNote(33), MidiNote(33), MidiNote(34), MidiNote(33)>>, 140, "square", 40)
Draw == <<Night, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(200, 300, 1, "stand"), IF t > 80 THEN DrawThing("brute", 440, 300 - Min(160, 14 * (t - 80)) \div 2 - 20, -14) ELSE DrawThing("door", 440, 252, 9), Say("space opens the door")>>
Effects == IF t' = 81 THEN <<Shake(16, 500), Flash(<<255, 90, 60, 90>>, 300)>> ELSE <<>>
Sound == IF t' = 81 THEN PlayToneEx("noise", 500, 30, 900, 95) ELSE IF t' = 1 THEN PlayToneEx("square", 90, 60, 400, 30) ELSE <<>>
Window == [title |-> "Silence is louder", width |-> 640, height |-> 360, tps |-> 60]
====
