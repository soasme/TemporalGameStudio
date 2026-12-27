---- MODULE OutOfBreath ----
EXTENDS Kit

VARIABLES x, breath, tired
Init == x = 100 /\ breath = 120 /\ tired = FALSE
Next == \E keys \in KeysDown({"left", "right", "x"}) :
    LET go   == Axis(keys, "left", "right")
        runs == "x" \in keys /\ go # 0 /\ ~tired
    IN  /\ x' = Wrap(x + go * (IF runs THEN 7 ELSE IF tired THEN 1 ELSE 3), 0, 640)
        /\ breath' = Clamp(breath + (IF runs THEN -2 ELSE 1), 0, 120) /\ tired' = IF breath' = 0 THEN TRUE ELSE IF breath' > 50 THEN FALSE ELSE tired
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(x, 300, 1, IF (x \div 14) % 2 = 0 THEN "run1" ELSE "run2"), DrawBar(x - 25, 246, 50, 6, breath, 120, IF tired THEN RED ELSE LIME), Say("hold x to run")>>
AlwaysTiredWhenEmpty == breath = 0 => tired
Window == [title |-> "Out of breath", width |-> 640, height |-> 360, tps |-> 60]
====
