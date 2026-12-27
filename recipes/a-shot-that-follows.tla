---- MODULE AShotThatFollows ----
EXTENDS Kit

Turn == 3      \* degrees a tick
VARIABLES me, at, way
Init == me = <<320, 300>> /\ at = <<40, 60>> /\ way = 0
Next == \E keys \in KeysDown({"left", "right", "up", "down"}) :
    LET a == Distance(Polar(at, way - 5, 50), me)  b == Distance(Polar(at, way + 5, 50), me)
        to == Polar(at, way, 6)
    IN  /\ me' = <<Clamp(me[1] + 5 * Axis(keys, "left", "right"), 20, 620), Clamp(me[2] + 5 * Axis(keys, "up", "down"), 50, 340)>>
        /\ way' = (way + (IF a < b THEN 360 - Turn ELSE Turn)) % 360 /\ at' = IF Distance(to, me) < 16 \/ to[1] \notin -100..740 \/ to[2] \notin -100..460 THEN <<40, 60>> ELSE to
Draw == <<Space, DrawThing("ship", me[1], me[2], 3), DrawRectanglePro(Rectangle(at[1], at[2], 26, 10), <<13, 5>>, way, RED), DrawCircleV(Polar(at, way + 180, 16), 5, ORANGE), Say("lead it past you")>>
Effects == IF at' = <<40, 60>> /\ at # <<40, 60>> THEN <<Burst(me, 30, ORANGE, 300, 400), Shake(6, 200)>> ELSE Burst(Polar(at, way + 180, 14), 1, GRAY, 20, 500)
Window == [title |-> "A shot that follows", width |-> 640, height |-> 360, tps |-> 60]
====
