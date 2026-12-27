---- MODULE ALevelWithABeat ----
EXTENDS Kit

Speed == 5
Beat  == 60    \* ticks from one to the next
VARIABLES t, y, v, falls
Stone(n) == n % 8 \notin {6, 7}
Init == t = 0 /\ y = 0 /\ v = 0 /\ falls = 0
Next == \E taps \in KeysPressed({"space"}) :
    LET up == IF y = 0 THEN (IF "space" \in taps THEN 12 ELSE 0) ELSE v - 1
    IN  t' = (t + 1) % (Beat * 64) /\ y' = Max(0, y + up) /\ v' = (IF y + up <= 0 THEN 0 ELSE up) /\ falls' = IF t % Beat = 0 /\ Stone(t \div Beat) /\ y < 24 THEN falls + 1 ELSE falls
Music == PlayTune([i \in 1..16 |-> IF i % 2 = 1 /\ Stone((i - 1) \div 2) THEN MidiNote(48) ELSE IF i % 2 = 0 THEN MidiNote(<<67, 64, 69, 67, 72, 71, 67, 64>>[i \div 2]) ELSE 0], (Beat * 1000) \div 120, "triangle", 45)
Draw == <<Night, DrawSolids({Rectangle(0, 300, 640, 60)}), {LET n == t \div Beat + k  x == 160 + Speed * (n * Beat - t) IN IF Stone(n) THEN DrawTriangle(<<x - 14, 300>>, <<x + 14, 300>>, <<x, 274>>, RED) ELSE <<>> : k \in 0..2}, DrawHero(160, 300 - y, 1, IF y > 0 THEN "jump" ELSE IF (t \div 5) % 2 = 0 THEN "run1" ELSE "run2"), Say("jump with the bass. fallen " \o ToString(falls))>>
Window == [title |-> "A level with a beat", width |-> 640, height |-> 360, tps |-> 60]
====
