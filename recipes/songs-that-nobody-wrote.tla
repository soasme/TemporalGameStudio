---- MODULE SongsThatNobodyWrote ----
EXTENDS Kit

Window == [title |-> "Songs that nobody wrote", width |-> 640, height |-> 360, tps |-> 5]
Scale == <<57, 60, 62, 64, 67, 69, 72, 74, 76, 79>>
VARIABLES at, past
Init == at = 5 /\ past = <<>>
Next == \E by \in {-2, -1, 0, 1, 1, 2} : at + by \in DOMAIN Scale /\ at' = at + by /\ past' = Append(IF Len(past) > 24 THEN Tail(past) ELSE past, at)
Draw == <<Night, [i \in DOMAIN past |-> DrawCircle(24 * i, 320 - 26 * past[i], 8, <<120 + 5 * i, 200, 255>>)], DrawCircle(24 * Len(past) + 24, 320 - 26 * at, 12, GOLD), Say("listen")>>
Sound == PlayToneEx("triangle", MidiNote(Scale[at']), MidiNote(Scale[at']), 260, 45)
====
