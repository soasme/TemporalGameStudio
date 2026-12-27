---- MODULE LegsThatGoWithTheGround ----
EXTENDS Kit

With == 1
VARIABLES x, t
Init == x = 100 /\ t = 0
Next == \E keys \in KeysDown({"left", "right", "x"}) : t' = (t + 1) % 240 /\ x' = Wrap(x + Axis(keys, "left", "right") * (IF "x" \in keys THEN 6 ELSE 1), 0, 640)
Draw == LET step == IF With = 1 THEN x \div 12 ELSE t \div 6 IN
    <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), {DrawRectangle(24 * i, 308, 12, 4, <<90, 60, 50>>) : i \in 0..26}, DrawHero(x, 300, 1, IF step % 2 = 0 THEN "run1" ELSE "run2"), Say("walk slowly, then hold x and run")>>
Window == [title |-> "Legs that go with the ground", width |-> 640, height |-> 360, tps |-> 60]
====
