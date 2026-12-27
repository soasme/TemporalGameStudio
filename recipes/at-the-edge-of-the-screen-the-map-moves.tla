---- MODULE AtTheEdgeOfTheScreenTheMapMoves ----
EXTENDS Kit

Rim == 60
VARIABLES cam, at
Init == cam = <<400, 300>> /\ at = <<320, 180>>
Push(p, size) == IF p < Rim THEN -((Rim - p) \div 5) ELSE IF p > size - Rim THEN (p - size + Rim) \div 5 ELSE 0
Next == \E m \in MousePosition(640, 360) : at' = m /\ cam' = <<Clamp(cam[1] + Push(m[1], 640), 0, 1360), Clamp(cam[2] + Push(m[2], 360), 0, 840)>>
Draw == <<ClearBackground(BLACK), Mode2D(Camera2D(<<0, 0>>, cam, 0, 100), <<DrawRectangle(0, 0, 2000, 1200, <<112, 176, 120>>), {DrawThing(IF i % 4 = 0 THEN "chest" ELSE "tree", 80 + ((i * 331) % 1900), 60 + ((i * 157) % 1100), 5) : i \in 1..50}>>), DrawRectangleLines(Rim, Rim, 640 - 2 * Rim, 360 - 2 * Rim, <<255, 255, 255, 90>>), DrawCircleLines(at[1], at[2], 8, WHITE), Say("move the mouse to the rim")>>
Window == [title |-> "At the edge of the screen the map moves", width |-> 640, height |-> 360, tps |-> 60]
====
