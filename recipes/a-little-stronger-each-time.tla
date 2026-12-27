---- MODULE ALittleStrongerEachTime ----
EXTENDS Kit

VARIABLES level, points, glow
Need(l) == 20 + 10 * l * l
Init == level = 1 /\ points = 0 /\ glow = 0
Next == \E taps \in KeysPressed({"space"}) :
    LET now == points + 15 * One("space" \in taps)  up == now >= Need(level)
    IN  points' = (IF ~up THEN now ELSE IF level = 9 THEN 0 ELSE now - Need(level)) /\ level' = (IF up THEN (level % 9) + 1 ELSE level) /\ glow' = IF up THEN 40 ELSE Max(0, glow - 1)
Draw == <<Room, DrawSolids({Rectangle(0, 300, 640, 60)}), IF glow > 0 THEN DrawRectangleGradientV(270, 60, 100, 240, <<255, 220, 120, 0>>, <<255, 220, 120, 6 * glow>>) ELSE <<>>, DrawHero(320, 300, 1, IF glow > 20 THEN "jump" ELSE "stand"), DrawTextCentered("level " \o ToString(level), 320, 90, 30 + glow \div 2, GOLD), DrawBar(220, 330, 200, 10, points, Need(level), LIME), Say("space earns fifteen")>>
AlwaysLess == points < Need(level)
Window == [title |-> "A little stronger each time", width |-> 640, height |-> 360, tps |-> 60]
====
