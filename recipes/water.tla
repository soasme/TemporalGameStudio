---- MODULE Water ----
EXTENDS Kit

VARIABLES t, x
Init == t = 0 /\ x = 200
Next == \E keys \in KeysDown({"left", "right"}) : t' = (t + 1) % 720 /\ x' = Clamp(x + 3 * Axis(keys, "left", "right"), 60, 580)
Sea(a) == 220 + (Sin(a + 2 * t) * 14) \div 1000 + (Sin(2 * a - 3 * t) * 6) \div 1000
Draw == LET tilt == Sea(x + 30) - Sea(x - 30) IN
    <<ClearBackground(<<250, 200, 150>>), DrawCircle(480, 200, 50, <<255, 236, 170>>), DrawRectanglePro(Rectangle(x, Sea(x), 6, 80), <<3, 90>>, tilt, BROWN), DrawRectanglePro(Rectangle(x, Sea(x), 54, 46), <<0, 86>>, tilt, WHITE), DrawRectanglePro(Rectangle(x, Sea(x), 90, 22), <<45, 12>>, tilt, MAROON),
      {DrawRectangle(8 * i, Sea(8 * i), 8, 200, <<40, 110, 170, 220>>) : i \in 0..79}, Say("sail")>>
Window == [title |-> "Water", width |-> 640, height |-> 360, tps |-> 60]
====
