---- MODULE Flap ----
EXTENDS Kit

VARIABLES y, v, t, best
Gap(n) == 70 + 2 * Scatter(n)
Pipe(n) == 700 + 220 * n - 3 * t
Hits(at) == at > 340 \/ \E n \in (t \div 74 - 3)..(t \div 74 + 2) : n >= 0 /\ Pipe(n) \in 90..190 /\ at \notin Gap(n)..(Gap(n) + 110)
Init == y = 180 /\ v = 0 /\ t = 0 /\ best = 0
Next == \E taps \in KeysPressed({"space"}) :
    LET up == IF "space" \in taps THEN -70 ELSE Min(v + 4, 90)
        to == Max(40, y + up \div 10)
    IN  IF Hits(to) THEN y' = 180 /\ v' = 0 /\ t' = 0 /\ best' = Max(best, t) ELSE y' = to /\ v' = up /\ t' = t + 1 /\ UNCHANGED best
Draw == <<Meadow, {LET n == t \div 74 + k IN IF n < 0 THEN <<>> ELSE <<DrawRectangle(Pipe(n) - 30, 0, 50, Gap(n) - 14, DARKGREEN), DrawRectangle(Pipe(n) - 30, Gap(n) + 124, 50, 300, DARKGREEN)>> : k \in -4..5}, DrawThing("bird", 140, y, 3), Say("space flaps. best: " \o ToString(best \div 10))>>
Window == [title |-> "Flap", width |-> 640, height |-> 360, tps |-> 60]
====
