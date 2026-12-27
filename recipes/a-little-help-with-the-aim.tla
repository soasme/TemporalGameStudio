---- MODULE ALittleHelpWithTheAim ----
EXTENDS Kit

With == 1
Cone == 14     \* degrees
Foes == {<<520, 80>>, <<560, 190>>, <<500, 300>>}
Me == <<80, 200>>
VARIABLES way, shot, t
Init == way = 0 /\ shot = 0 /\ t = 99
Bearing(f) == CHOOSE a \in -60..60 : \A b \in -60..60 : Distance(Polar(Me, a, Distance(Me, f)), f) <= Distance(Polar(Me, b, Distance(Me, f)), f)
Where == [f \in Foes |-> Bearing(f)]
Next == \E keys \in KeysDown({"up", "down"}), taps \in KeysPressed({"space"}) :
    LET near == {f \in Foes : Abs(Where[f] - way) <= Cone}
        best == {f \in near : \A g \in near : Abs(Where[f] - way) <= Abs(Where[g] - way)}
    IN  /\ way' = Clamp(way + Axis(keys, "up", "down"), -50, 50)
        /\ IF "space" \in taps THEN t' = 0 /\ shot' = (IF With = 1 /\ best # {} THEN Where[CHOOSE f \in best : TRUE] ELSE way) ELSE t' = Min(99, t + 1) /\ UNCHANGED shot
Draw == <<Room, {DrawThing("ghost", f[1], f[2], 4) : f \in Foes}, DrawThing("turret", Me[1], Me[2], 5), DrawLineEx(Me, Polar(Me, way, 120), 1, WHITE), IF t < 60 THEN DrawCircleV(Polar(Me, shot, 40 + 10 * t), 7, YELLOW) ELSE <<>>, Say("aim roughly with up and down, and press space")>>
Window == [title |-> "A little help with the aim", width |-> 640, height |-> 360, tps |-> 60]
====
