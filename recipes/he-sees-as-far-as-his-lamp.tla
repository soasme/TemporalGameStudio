---- MODULE HeSeesAsFarAsHisLamp ----
EXTENDS Kit

Far == 210
Wall == Rectangle(300, 150, 40, 100)
VARIABLES me, t
Init == me = <<560, 300>> /\ t = 0
Eye == <<160, 200>>
Way == (Sin(t) * 50) \div 1000
Clear(a, b) == \A k \in 1..9 : ~CheckCollisionPointRec(<<Lerp(a[1], b[1], 10 * k), Lerp(a[2], b[2], 10 * k)>>, Wall)
Sees == Distance(Eye, me) < Far /\ (\E d \in -22..22 : Distance(Polar(Eye, Way + d, Distance(Eye, me)), me) < 10) /\ Clear(Eye, me)
Next == \E keys \in KeysDown({"left", "right", "up", "down"}) : t' = (t + 1) % 360 /\ me' = <<Clamp(me[1] + 3 * Axis(keys, "left", "right"), 20, 620), Clamp(me[2] + 3 * Axis(keys, "up", "down"), 60, 340)>>
Draw == <<Room, DrawCircleSector(Eye, Far, Way - 22, Way + 22, 20, IF Sees THEN <<255, 90, 70, 150>> ELSE <<255, 230, 130, 110>>), DrawRectangleRec(Wall, <<120, 84, 70>>), DrawThing("ghost", Eye[1], Eye[2], 4), DrawHero(me[1], me[2] + 18, -1, "stand"), IF Sees THEN DrawText("!", 150, 130, 40, RED) ELSE <<>>, Say("go past him, behind the wall")>>
Window == [title |-> "He sees as far as his lamp", width |-> 640, height |-> 360, tps |-> 60]
====
