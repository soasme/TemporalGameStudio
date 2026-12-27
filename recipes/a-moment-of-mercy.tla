---- MODULE AMomentOfMercy ----
EXTENDS Kit

With == 1
Mercy == 60    \* ticks
VARIABLES x, hearts, safe, last, twice      \* last: since the last hit
Spikes == 260..380
Init == x = 100 /\ hearts = 5 /\ safe = 0 /\ last = 99 /\ twice = FALSE
Next == \E keys \in KeysDown({"left", "right"}) :
    LET ouch == x \in Spikes /\ safe = 0 /\ hearts > 0
    IN  /\ x' = Clamp(x + 4 * Axis(keys, "left", "right"), 20, 620)
        /\ hearts' = IF hearts = 0 THEN 5 ELSE hearts - One(ouch)
        /\ safe' = IF ouch THEN With * Mercy ELSE Max(0, safe - 1)
        /\ last' = (IF ouch THEN 0 ELSE Min(99, last + 1)) /\ twice' = (ouch /\ last < 30)
Draw == <<Room, DrawSolids({Rectangle(0, 300, 640, 60)}), {DrawTriangle(<<270 + 20 * i, 300>>, <<290 + 20 * i, 300>>, <<280 + 20 * i, 276>>, LIGHTGRAY) : i \in 0..5},
          IF (safe \div 5) % 2 = 0 THEN DrawHero(x, 300, 1, "stand") ELSE <<>>, DrawHearts(12, 44, hearts, 5), Say("cross the spikes")>>
NeverTwoAtOnce == ~twice
Window == [title |-> "A moment of mercy", width |-> 640, height |-> 360, tps |-> 60]
====
