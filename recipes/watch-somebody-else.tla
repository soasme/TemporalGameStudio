---- MODULE WatchSomebodyElse ----
EXTENDS Kit

Rocks == {Rectangle(0, 300, 640, 60), Rectangle(440, 160, 200, 140)}
VARIABLES man, v, t
Bed == 340..400
Init == man = Man(60, 266) /\ v = 0 /\ t = 0
Next == \E keys \in KeysDown({"left", "right"}) :
    LET on == man.y = 266 /\ man.x + 12 \in Bed  up == IF on THEN -20 ELSE v + 1  to == Move(man, <<4 * Axis(keys, "left", "right"), up>>, Rocks)
    IN  t' = (t + 1) % 200 /\ man' = [to EXCEPT !.x = Clamp(@, 0, 616)] /\ v' = IF to.y = man.y + up THEN up ELSE 0
Slime == IF t < 110 THEN <<150 + 2 * t, 288>> ELSE LET a == t - 110 IN <<370 + Min(2 * a, 160), Min(288 - 14 * a + (a * a) \div 4, IF a > 35 THEN 148 ELSE 999)>>
Draw == <<Meadow, DrawSolids(Rocks), DrawEllipse(370, 300, 40, 14, RED), {DrawCircle(350 + 20 * i, 296, 4, WHITE) : i \in 0..2}, DrawThing("slime", Slime[1], Slime[2], 3), DrawThing("flag", 600, 110, 10), DrawMan(man, 1, v), Say("how does one get up there?")>>
Window == [title |-> "Watch somebody else", width |-> 640, height |-> 360, tps |-> 60]
====
