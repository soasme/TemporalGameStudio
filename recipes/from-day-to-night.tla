---- MODULE FromDayToNight ----
EXTENDS Kit

VARIABLE t      \* degrees of the day
Init == t = 40
Next == \E keys \in KeysDown({"left", "right"}) : t' = (t + 1 + 4 * Axis(keys, "left", "right") + 360) % 360
Draw == LET high == Sin(t)  light == Clamp(50 + high \div 12, 0, 100) IN
    <<ClearBackground(<<Lerp(20, 168, light), Lerp(24, 220, light), Lerp(60, 240, light)>>), DrawCircle(320 - (Cos(t) * 280) \div 1000, 260 - (high * 200) \div 1000, 26, <<255, 230, 140>>), DrawCircle(320 + (Cos(t) * 280) \div 1000, 260 + (high * 200) \div 1000, 20, <<230, 236, 255>>),
      DrawSolids({Rectangle(0, 300, 640, 60)}), DrawThing("tree", 180, 262, 8), DrawHero(330, 300, 1, "stand"), DrawRectangle(0, 0, 640, 360, <<10, 12, 50, ((100 - light) * 3) \div 2>>), IF light < 45 THEN <<DrawCircleGradient(460, 268, 80, <<255, 210, 110, 130>>, <<255, 210, 110, 0>>), DrawThing("torch", 460, 278, 6)>> ELSE DrawThing("torch", 460, 278, 6), Say("left and right hurry the day")>>
Window == [title |-> "From day to night", width |-> 640, height |-> 360, tps |-> 60]
====
