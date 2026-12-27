---- MODULE ABoxToBeFreeIn ----
EXTENDS Kit

With == 1
Half == 90
VARIABLES x, cam
Init == x = 900 /\ cam = 900
Next == \E keys \in KeysDown({"left", "right"}) :
    LET to == Clamp(x + 5 * Axis(keys, "left", "right"), 330, 2900)
    IN  x' = to /\ cam' = Clamp(cam, to - With * Half, to + With * Half)
Draw == <<Meadow, Mode2D(Camera2D(<<320, 0>>, <<cam, 0>>, 0, 100), <<DrawSolids({Rectangle(0, 300, 3300, 60)}), {DrawThing(IF i % 3 = 0 THEN "tree" ELSE "bush", 150 * i + Scatter(i), IF i % 3 = 0 THEN 262 ELSE 288, IF i % 3 = 0 THEN 8 ELSE 5) : i \in 0..21}, DrawHero(x, 300, 1, IF (x \div 14) % 2 = 0 THEN "run1" ELSE "run2")>>), DrawRectangleLines(320 - Half, 180, 2 * Half, 130, <<255, 255, 255, 140>>), Say("step to and fro in the box")>>
AlwaysInTheBox == Abs(x - cam) <= Half
Window == [title |-> "A box to be free in", width |-> 640, height |-> 360, tps |-> 60]
====
