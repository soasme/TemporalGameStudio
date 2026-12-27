---- MODULE TapTap ----
EXTENDS Kit

Soon == 15
VARIABLES x, since, dash, side
Init == x = 320 /\ since = 99 /\ dash = 0 /\ side = 1
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"left", "right"}) :
    LET go == Axis(taps, "left", "right")  twice == go # 0 /\ go = side /\ since < Soon
    IN  /\ since' = (IF go # 0 THEN 0 ELSE Min(99, since + 1)) /\ side' = (IF go # 0 THEN go ELSE side) /\ dash' = (IF twice THEN 14 ELSE Max(0, dash - 1))
        /\ x' = Clamp(x + (IF dash > 0 THEN 12 * side ELSE 3 * Axis(keys, "left", "right")), 20, 620)
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), IF dash > 0 THEN DrawHeroShape(x - 26 * side, 300, side, "run1", <<255, 255, 255, 120>>) ELSE <<>>, DrawHero(x, 300, side, IF (x \div 14) % 2 = 0 THEN "run1" ELSE "run2"), Say("press right twice")>>
Window == [title |-> "Tap, tap", width |-> 640, height |-> 360, tps |-> 60]
====
