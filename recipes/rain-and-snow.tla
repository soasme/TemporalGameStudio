---- MODULE RainAndSnow ----
EXTENDS Kit

Drops == 60
VARIABLES t, snow
Init == t = 0 /\ snow = FALSE
Next == \E taps \in KeysPressed({"space"}) : t' = (t + 1) % 7200 /\ snow' = IF "space" \in taps THEN ~snow ELSE snow
Draw == <<Night, DrawSolids({Rectangle(0, 300, 640, 60)}), IF snow THEN DrawRectangle(0, 298, 640, 8, WHITE) ELSE <<>>, DrawThing("tree", 140, 262, 8), DrawHero(400, 300, -1, "stand"),
          {LET near == 1 + (i % 3)  x == (Scatter(i) * 7 + 31 * i) % 640 IN
           IF snow THEN DrawCircle((x + (Sin(t * 2 + 40 * i) * 20) \div 1000 + 640) % 640, (Scatter(i + 9) * 4 + t * near) % 310, near, WHITE)
           ELSE LET y == (Scatter(i + 9) * 4 + t * 7 * near) % 310 IN DrawLine(x, y, x - 2, y + 8 * near, <<170, 200, 255, 60 * near>>) : i \in 1..Drops}, Say("space: rain or snow")>>
Window == [title |-> "Rain and snow", width |-> 640, height |-> 360, tps |-> 60]
====
