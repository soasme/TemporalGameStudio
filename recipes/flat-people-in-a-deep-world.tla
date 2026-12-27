---- MODULE FlatPeopleInADeepWorld ----
EXTENDS Kit

VARIABLE me
Init == me = <<320, 60>>
Next == \E keys \in KeysDown({"left", "right", "up", "down"}) : me' = <<Clamp(me[1] + 4 * Axis(keys, "left", "right"), 40, 600), Clamp(me[2] + 2 * Axis(keys, "down", "up"), 0, 150)>>      \* across, and into the depth
Scale(z) == 100 - (z * 45) \div 150
Spot(p) == <<320 + ((p[1] - 320) * Scale(p[2])) \div 100, 330 - p[2]>>
Trees == {<<120, 40>>, <<260, 110>>, <<430, 80>>, <<540, 20>>, <<360, 140>>}
Draw == <<Meadow, DrawRectangle(0, 175, 640, 185, <<150, 200, 130>>), LET Row(z) == <<{LET s == Spot(q) IN DrawThing("tree", s[1], s[2] - (62 * Scale(z)) \div 100, (12 * Scale(z)) \div 100) : q \in {q \in Trees : q[2] = z}}, IF me[2] = z THEN LET s == Spot(me)  w == (60 * Scale(z)) \div 100 IN <<DrawEllipse(s[1], s[2], w \div 2, 6, <<60, 110, 70>>), DrawRectangleRounded(Rectangle(s[1] - w \div 4, s[2] - w, w \div 2, w), 40, 6, ORANGE), DrawCircle(s[1], s[2] - w, w \div 4, BEIGE)>> ELSE <<>>>> IN [i \in 1..151 |-> IF (151 - i) = me[2] \/ \E q \in Trees : q[2] = 151 - i THEN Row(151 - i) ELSE <<>>], Say("up goes into the depth. walk behind the trees")>>
Window == [title |-> "Flat people in a deep world", width |-> 640, height |-> 360, tps |-> 60]
====
