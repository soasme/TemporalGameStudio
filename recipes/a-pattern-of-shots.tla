---- MODULE APatternOfShots ----
EXTENDS Kit

Arms == 5
VARIABLES me, t, hits
Init == me = <<320, 320>> /\ t = 0 /\ hits = 0
Shot(i, a) == Polar(<<320, 130>>, (360 * a) \div Arms + 11 * ((t \div 12) - i), 12 * i + (t % 12))
Next == \E keys \in KeysDown({"left", "right", "up", "down"}) :
    /\ t' = (t + 1) % 4320 /\ me' = <<Clamp(me[1] + 3 * Axis(keys, "left", "right"), 10, 630), Clamp(me[2] + 3 * Axis(keys, "up", "down"), 40, 350)>>
    /\ hits' = IF \E i \in 1..24, a \in 1..Arms : Abs(Shot(i, a)[1] - me[1]) < 5 /\ Abs(Shot(i, a)[2] - me[2]) < 5 THEN 30 ELSE Max(0, hits - 1)
Draw == <<Space, DrawThing("brute", 320, 130, 4), {DrawCircleV(Shot(i, a), 6, IF a % 2 = 0 THEN PINK ELSE SKYBLUE) : i \in 1..24, a \in 1..Arms}, DrawThing("ship", me[1], me[2], 2), DrawCircleV(me, 3, IF hits > 0 THEN RED ELSE WHITE), Say("only the dot can be hit")>>
Window == [title |-> "A pattern of shots", width |-> 640, height |-> 360, tps |-> 60]
====
