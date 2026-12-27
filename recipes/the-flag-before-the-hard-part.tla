---- MODULE TheFlagBeforeTheHardPart ----
EXTENDS Kit

Flags == {60, 700, 1300}
Rocks == {Rectangle(0, 300, 400, 60), Rectangle(520, 300, 400, 60), Rectangle(1060, 300, 400, 60), Rectangle(1600, 300, 300, 60)}
VARIABLES man, v, flag
Init == man = Man(60, 266) /\ v = 0 /\ flag = 60
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"space"}) :
    LET up == IF "space" \in taps /\ OnFloor(man, Rocks) THEN -14 ELSE Min(12, v + 1)  to == Move(man, <<5 * Axis(keys, "left", "right"), up>>, Rocks)
    IN  /\ man' = (IF to.y > 400 THEN Man(flag, 200) ELSE [to EXCEPT !.x = Clamp(@, 0, 1870)]) /\ v' = (IF to.y > 400 \/ to.y # man.y + up THEN 0 ELSE up)
        /\ flag' = CHOOSE f \in Flags : f <= Max(flag, man.x) /\ \A g \in Flags : g <= Max(flag, man.x) => g <= f
Draw == <<Meadow, Mode2D(Camera2D(<<320, 0>>, <<Clamp(man.x, 320, 1580), 0>>, 0, 100), <<DrawSolids(Rocks), {IF f <= flag THEN DrawThing("flag", f, 270, 6) ELSE DrawShape("flag", f, 270, 6, GRAY) : f \in Flags}, DrawMan(man, 1, v)>>), Say("fall, once you have passed a flag")>>
Window == [title |-> "The flag before the hard part", width |-> 640, height |-> 360, tps |-> 60]
====
