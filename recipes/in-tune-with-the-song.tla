---- MODULE InTuneWithTheSong ----
EXTENDS Kit

With == 1
Window == [title |-> "In tune with the song", width |-> 640, height |-> 360, tps |-> 40]
Chords == << <<48, 55, 60, 64>>, <<45, 52, 57, 60>>, <<41, 48, 53, 57>>, <<43, 50, 55, 59>> >>
VARIABLES t, hits
Bar == 1 + (t \div 64)
Init == t = 0 /\ hits = 0
Next == \E taps \in KeysPressed({"space"}) : t' = (t + 1) % 256 /\ hits' = IF "space" \in taps THEN (hits + 1) % 100 ELSE hits
Music == PlayTune([i \in 1..16 |-> MidiNote(Chords[1 + ((i - 1) \div 4)][1 + ((i - 1) % 4)])], 400, "triangle", 35)
Draw == <<Room, [i \in 1..4 |-> DrawRectangle(20 + 150 * (i - 1), 200, 140, 40, IF i = Bar THEN GOLD ELSE <<70, 74, 120>>)], DrawTextCentered(<<"C", "A minor", "F", "G">>[Bar], 320, 110, 50, WHITE), Say("press space as you like: it fits")>>
Sound == IF hits' # hits THEN PlayTone(MidiNote(IF With = 1 THEN Chords[Bar][1 + (hits % 4)] + 24 ELSE 61 + Scatter(hits) \div 7), 220) ELSE <<>>
====
