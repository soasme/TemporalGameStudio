---- MODULE EachOneHigherThanTheLast ----
EXTENDS Kit

With == 1
Scale == <<60, 62, 64, 67, 69, 72, 74, 76, 79>>
VARIABLES x, n, wait
Init == x = 40 /\ n = 0 /\ wait = 0
Next == \E keys \in KeysDown({"left", "right"}) :
    LET to  == Wrap(x + 5 * Axis(keys, "left", "right"), 0, 640)
        got == to \div 60 > x \div 60
    IN  x' = to /\ n' = (IF got THEN Min(n + 1, Len(Scale)) ELSE IF wait = 0 THEN 0 ELSE n) /\ wait' = IF got THEN 45 ELSE Max(0, wait - 1)
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), {DrawThing("coin", 60 * i, 260, 4) : i \in ((x \div 60) + 1)..10}, DrawHero(x, 300, 1, IF (x \div 14) % 2 = 0 THEN "run1" ELSE "run2"), Say("run to the right without stopping")>>
Sound == IF x' \div 60 > x \div 60 THEN PlayTone(MidiNote(Scale[IF With = 1 THEN Max(1, n') ELSE 1]), 90) ELSE <<>>
Window == [title |-> "Each one higher than the last", width |-> 640, height |-> 360, tps |-> 60]
====
