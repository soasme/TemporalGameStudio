---- MODULE TheLastDropIsALargeOne ----
EXTENDS Kit

With == 1
VARIABLES life, hits      \* life is what is true, out of 120
Init == life = 120 /\ hits = 0
Next == \E taps \in KeysPressed({"space"}) :
    IF "space" \in taps THEN (IF life = 0 THEN life' = 120 /\ hits' = 0 ELSE life' = Max(0, life - 10) /\ hits' = hits + 1) ELSE UNCHANGED <<life, hits>>
Shown == IF With = 0 THEN life ELSE IF life <= 40 THEN life \div 2 ELSE 20 + ((life - 40) * 100) \div 80
Draw == <<Room, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(320, 300, 1, IF life = 0 THEN "hurt" ELSE "stand"), DrawText("what you see", 120, 80, 20, WHITE), DrawBar(120, 106, 400, 20, Shown, 120, IF Shown < 30 THEN RED ELSE LIME), DrawText("what is so", 120, 150, 20, GRAY), DrawBar(120, 176, 400, 8, life, 120, GRAY), Say("space takes ten. so far " \o ToString(hits) \o " hits")>>
AlwaysAliveTogether == (Shown = 0) = (life = 0)
Window == [title |-> "The last drop is a large one", width |-> 640, height |-> 360, tps |-> 60]
====
