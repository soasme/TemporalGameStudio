---- MODULE TheGrassBends ----
EXTENDS Kit

VARIABLES x, t
Init == x = 100 /\ t = 0
Next == \E keys \in KeysDown({"left", "right"}) : x' = Clamp(x + 4 * Axis(keys, "left", "right"), 10, 630) /\ t' = (t + 1) % 720
Blade(i) == LET at == 8 * i  near == at - x  push == IF Abs(near) < 30 THEN (Sign(near) * (30 - Abs(near))) \div 2 ELSE 0
                sway == (Sin(2 * t + 25 * i) * 4) \div 1000 IN DrawTriangle(<<at - 3, 302>>, <<at + 3, 302>>, <<at + sway + push, 270 + Abs(push) \div 2 - Scatter(i) \div 12>>, <<70, 170, 90>>)
Draw == <<Meadow, DrawHero(x, 302, 1, IF (x \div 12) % 2 = 0 THEN "run1" ELSE "run2"), {Blade(i) : i \in 0..80}, DrawRectangle(0, 300, 640, 60, <<96, 170, 100>>), Say("walk through the grass")>>
Window == [title |-> "The grass bends", width |-> 640, height |-> 360, tps |-> 60]
====
