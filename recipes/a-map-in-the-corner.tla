---- MODULE AMapInTheCorner ----
EXTENDS Kit

VARIABLE at
Init == at = <<300, 300>>
Next == \E keys \in KeysDown({"left", "right", "up", "down"}) : at' = <<Clamp(at[1] + 7 * Axis(keys, "left", "right"), 20, 1980), Clamp(at[2] + 7 * Axis(keys, "up", "down"), 40, 1180)>>
World == <<DrawRectangle(0, 0, 2000, 1200, <<112, 176, 120>>), DrawEllipse(1300, 700, 300, 180, SKYBLUE), DrawRectangle(0, 560, 900, 40, BEIGE), {DrawThing("tree", 80 + ((i * 331) % 1900), 60 + ((i * 157) % 1100), 7) : i \in 1..30}>>
Draw == <<ClearBackground(BLACK), Mode2D(Camera2D(<<320, 180>>, at, 0, 100), <<World, DrawHero(at[1], at[2], 1, "stand")>>),
          DrawRectangle(446, 236, 188, 116, <<28, 30, 52>>), ScissorMode(450, 240, 180, 108, Mode2D(Camera2D(<<450, 240>>, <<0, 0>>, 0, 9), <<World, DrawCircleV(at, 50, RED), DrawRectangleLinesEx(Rectangle(at[1] - 320, at[2] - 180, 640, 360), 14, WHITE)>>)), Say("explore")>>
Window == [title |-> "A map in the corner", width |-> 640, height |-> 360, tps |-> 60]
====
