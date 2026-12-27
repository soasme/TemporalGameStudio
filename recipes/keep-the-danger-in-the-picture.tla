---- MODULE KeepTheDangerInThePicture ----
EXTENDS Kit

VARIABLES me, foe, t
Init == me = <<300, 300>> /\ foe = <<700, 400>> /\ t = 0
Next == \E keys \in KeysDown({"left", "right", "up", "down"}) :
    me' = <<Clamp(me[1] + 5 * Axis(keys, "left", "right"), 0, 1400), Clamp(me[2] + 5 * Axis(keys, "up", "down"), 0, 800)>> /\ t' = (t + 1) % 720 /\ foe' = Polar(<<700, 400>>, t \div 2, 330)
Draw == LET far == Distance(me, foe)  zoom == Clamp(26000 \div Max(far, 1), 45, 110)  mid == <<(3 * me[1] + 2 * foe[1]) \div 5, (3 * me[2] + 2 * foe[2]) \div 5>> IN
    <<Field, Mode2D(Camera2D(<<320, 190>>, mid, 0, zoom), <<{DrawThing("bush", 40 + ((i * 211) % 1400), 40 + ((i * 97) % 760), 5) : i \in 1..40}, DrawHero(me[1], me[2], 1, "stand"), DrawThing("brute", foe[1], foe[2], 6)>>), Say("go away from him, and come back")>>
Window == [title |-> "Keep the danger in the picture", width |-> 640, height |-> 360, tps |-> 60]
====
