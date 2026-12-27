---- MODULE TwoAtOneScreen ----
EXTENDS Kit

VARIABLES a, b
Init == a = 200 /\ b = 700
Next == \E keys \in KeysDown({"a", "d", "left", "right"}) : a' = Clamp(a + 5 * Axis(keys, "a", "d"), 20, 1400) /\ b' = Clamp(b + 5 * Axis(keys, "left", "right"), 20, 1400)
World == <<DrawRectangle(-400, 0, 2300, 360, <<168, 220, 240>>), DrawSolids({Rectangle(-400, 300, 2300, 60)}), {DrawThing("tree", 180 * i, 262, 8) : i \in 0..8}, DrawHero(a, 300, 1, "stand"), DrawThing("slime", b, 284, 4)>>
Draw == <<ClearBackground(BLACK), ScissorMode(0, 0, 318, 360, Mode2D(Camera2D(<<159, 0>>, <<a, 0>>, 0, 100), World)), ScissorMode(322, 0, 318, 360, Mode2D(Camera2D(<<481, 0>>, <<b, 0>>, 0, 100), World)), Say("a and d, left and right")>>
Window == [title |-> "Two at one screen", width |-> 640, height |-> 360, tps |-> 60]
====
