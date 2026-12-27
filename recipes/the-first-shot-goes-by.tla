---- MODULE TheFirstShotGoesBy ----
EXTENDS Kit

With == 1
VARIABLES t, y, hurt
Init == t = 0 /\ y = 200 /\ hurt = 0
Aim(n) == IF n = 0 /\ With = 1 THEN 60 ELSE 0       \* pixels off
Next == \E keys \in KeysDown({"up", "down"}) :
    LET x == 560 - 9 * (t % 80)  at == 200 - Aim(t \div 80)
    IN  t' = (t + 1) % 400 /\ y' = Clamp(y + 4 * Axis(keys, "up", "down"), 60, 330) /\ hurt' = IF Abs(x - 100) < 9 /\ Abs(at - y) < 24 THEN 20 ELSE Max(0, hurt - 1)
Draw == <<Room, DrawThing("turret", 590, 200, -5), LET x == 560 - 9 * (t % 80) IN IF x > -40 THEN <<DrawRectangleGradientH(x, 197 - Aim(t \div 80), 70, 6, YELLOW, <<255, 230, 100, 0>>), DrawCircle(x, 200 - Aim(t \div 80), 7, YELLOW)>> ELSE <<>>, DrawHero(100, y + 18, 1, IF hurt > 0 THEN "hurt" ELSE "stand"), Say("up and down. shot number " \o ToString(1 + (t \div 80)))>>
Window == [title |-> "The first shot goes by", width |-> 640, height |-> 360, tps |-> 60]
====
