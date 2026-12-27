---- MODULE NobodyShootsFromOutside ----
EXTENDS Kit

With == 1
VARIABLES x, shots, t
Foes == {-300, 260, 900}
Init == x = 0 /\ shots = {} /\ t = 0
Seen(f) == Abs(f - x) < 310
Next == \E keys \in KeysDown({"left", "right"}) :
    /\ x' = Clamp(x + 5 * Axis(keys, "left", "right"), -320, 920) /\ t' = (t + 1) % 60
    /\ shots' = {[s EXCEPT !.x = @ + 6 * s.d] : s \in {s \in shots : Abs(s.x - x) < 700}} \cup (IF t = 0 THEN {[x |-> f, d |-> IF f > x THEN -1 ELSE 1] : f \in {f \in Foes : With = 0 \/ Seen(f)}} ELSE {})
Draw == <<Room, Mode2D(Camera2D(<<320, 0>>, <<x, 0>>, 0, 100), <<DrawSolids({Rectangle(-700, 300, 2000, 60)}), {DrawThing("turret", f, 282, IF f > x THEN -4 ELSE 4) : f \in Foes}, {DrawCircle(s.x, 272, 6, YELLOW) : s \in shots}, DrawHero(x, 300, 1, "stand")>>),
          {IF Seen(f) THEN <<>> ELSE DrawPoly(<<IF f > x THEN 620 ELSE 20, 180>>, 3, 14, IF f > x THEN 0 ELSE 180, RED) : f \in Foes}, Say("go left and right")>>
Window == [title |-> "Nobody shoots from outside", width |-> 640, height |-> 360, tps |-> 60]
====
