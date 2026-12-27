---- MODULE ItIsWrittenOnHim ----
EXTENDS Kit

VARIABLES x, heat
Init == x = 320 /\ heat = 0
Next == \E keys \in KeysDown({"left", "right", "space"}) : x' = Clamp(x + 4 * Axis(keys, "left", "right"), 30, 610) /\ heat' = Clamp(heat + (IF "space" \in keys THEN 2 ELSE -1), 0, 200)
Draw == <<Room, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawRing(<<x, 280>>, 34, 39, -90, -90 + (360 * heat) \div 200, 30, <<255, 220 - heat, 60>>), DrawHero(x + (IF heat > 150 THEN (heat % 3) - 1 ELSE 0), 300, 1, "stand"), IF heat > 150 THEN DrawHeroShape(x, 300, 1, "stand", <<255, 60, 40, heat - 60>>) ELSE <<>>, DrawText("heat", 570, 40, 10, GRAY), DrawBar(570, 54, 50, 5, heat, 200, GRAY), Say("hold space. which of the two do you look at?")>>
Window == [title |-> "It is written on him", width |-> 640, height |-> 360, tps |-> 60]
====
