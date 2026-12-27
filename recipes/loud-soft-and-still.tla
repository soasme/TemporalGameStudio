---- MODULE LoudSoftAndStill ----
EXTENDS Kit

With == 1
VARIABLE x
Init == x = 200
Next == \E keys \in KeysDown({"left", "right"}) : x' = Clamp(x + 4 * Axis(keys, "left", "right"), 20, 620)
Soft(name, a, b, s) == IF With = 1 THEN DrawShape(name, a, b, s, <<132, 196, 196>>) ELSE DrawThing(name, a, b, s)
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), {Soft(<<"tree", "bush", "crate", "flag", "torch">>[1 + (i % 5)], 45 * i, 262 + 4 * (i % 5), 6) : i \in 1..14}, DrawThing("slime", 460, 284, 4), DrawHero(x, 300, 1, "stand"), Say("where are you, and who is dangerous?")>>
Window == [title |-> "Loud, soft and still", width |-> 640, height |-> 360, tps |-> 60]
====
