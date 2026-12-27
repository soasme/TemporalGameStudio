---- MODULE SmallTiltsAreSmall ----
EXTENDS Kit

With == 1
Dead == 20
VARIABLES at, tilt
Init == at = <<3200, 1800>> /\ tilt = <<0, 0>>
Next == \E m \in MousePosition(640, 360) :
    LET d == <<m[1] - 540, m[2] - 260>>  far == Min(80, Distance(<<0, 0>>, d))
        force == IF far <= Dead THEN 0 ELSE IF With = 1 THEN ((far - Dead) * (far - Dead)) \div 60 ELSE far - Dead
    IN  tilt' = d /\ at' = IF far = 0 THEN at ELSE <<Clamp(at[1] + (d[1] * force) \div far, 200, 6200), Clamp(at[2] + (d[2] * force) \div far, 500, 3400)>>
Draw == <<Field, DrawThing("ship", at[1] \div 10, at[2] \div 10, 3), DrawCircle(540, 260, 80, <<0, 0, 0, 60>>), DrawCircleLines(540, 260, Dead, WHITE), DrawCircleV(StepTo(<<540, 260>>, <<540 + tilt[1], 260 + tilt[2]>>, 80), 14, WHITE), Say("move the mouse within the large ring")>>
Window == [title |-> "Small tilts are small", width |-> 640, height |-> 360, tps |-> 60]
====
