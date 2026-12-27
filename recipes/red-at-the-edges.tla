---- MODULE RedAtTheEdges ----
EXTENDS Kit

VARIABLES hearts, hurt, t
Init == hearts = 4 /\ hurt = 0 /\ t = 0
Next == \E taps \in KeysPressed({"space"}) :
    t' = (t + 1) % 60 /\ IF "space" \in taps THEN hearts' = (IF hearts = 1 THEN 4 ELSE hearts - 1) /\ hurt' = 30 ELSE hurt' = Max(0, hurt - 1) /\ UNCHANGED hearts
Draw == LET a == Clamp(6 * hurt + (IF hearts = 1 THEN 60 + (Sin(12 * t) * 50) \div 1000 ELSE 0), 0, 255)  c == <<220, 30, 40, a>>  o == <<220, 30, 40, 0>> IN
    <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(320, 300, 1, IF hurt > 15 THEN "hurt" ELSE "stand"), DrawRectangleGradientH(0, 0, 90, 360, c, o), DrawRectangleGradientH(550, 0, 90, 360, o, c), DrawRectangleGradientV(0, 0, 640, 60, c, o), DrawRectangleGradientV(0, 300, 640, 60, o, c), DrawHearts(12, 44, hearts, 4), Say("space hurts")>>
Window == [title |-> "Red at the edges", width |-> 640, height |-> 360, tps |-> 60]
====
