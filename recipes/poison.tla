---- MODULE Poison ----
EXTENDS Kit

VARIABLES life, sick
Init == life = 100 /\ sick = 0
Next == \E taps \in KeysPressed({"space", "x"}) :
    /\ sick' = (IF "x" \in taps THEN 0 ELSE IF "space" \in taps THEN Min(300, sick + 120) ELSE Max(0, sick - 1))
    /\ life' = IF life = 0 THEN 100 ELSE IF sick % 20 = 1 THEN Max(0, life - 4) ELSE life
Draw == <<Room, DrawSolids({Rectangle(0, 300, 640, 60)}), IF (sick \div 6) % 2 = 1 THEN DrawHeroShape(320, 300, 1, "stand", <<150, 220, 90>>) ELSE DrawHero(320, 300, 1, "stand"), IF sick > 0 THEN {DrawCircle(320 + 12 * i, 250 - ((sick * 2 + 20 * i) % 40), 4, LIME) : i \in -1..1} ELSE <<>>, DrawBar(270, 210, 100, 8, life, 100, RED), DrawBar(270, 222, 100, 4, sick, 300, LIME), Say("space is a dose, x is the cure")>>
Window == [title |-> "Poison", width |-> 640, height |-> 360, tps |-> 60]
====
