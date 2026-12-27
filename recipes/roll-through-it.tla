---- MODULE RollThroughIt ----
EXTENDS Kit

Safe == 12     \* ticks out of 24
VARIABLES x, roll, t, hits
Init == x = 160 /\ roll = 0 /\ t = 0 /\ hits = 0
Wave == 640 - 7 * t
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"space"}) :
    LET now == IF roll > 0 THEN roll - 1 ELSE IF "space" \in taps THEN 24 ELSE 0
    IN  roll' = now /\ t' = (t + 1) % 100 /\ x' = Clamp(x + (IF now > 0 THEN 7 ELSE 3 * Axis(keys, "left", "right")), 20, 500)
        /\ hits' = IF Abs(Wave - x) < 4 /\ roll <= 24 - Safe THEN hits + 1 ELSE hits
Draw == <<Room, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawRectangleGradientH(Wave, 220, 40, 80, ORANGE, <<255, 160, 60, 0>>), IF roll > 0 THEN DrawPoly(<<x, 282>>, 7, 18, 15 * roll, IF roll > 24 - Safe THEN SKYBLUE ELSE GRAY) ELSE DrawHero(x, 300, 1, "stand"), Say("roll through the fire with space. burnt " \o ToString(hits) \o " times")>>
Window == [title |-> "Roll through it", width |-> 640, height |-> 360, tps |-> 60]
====
