---- MODULE ALineRoundEverything ----
EXTENDS Kit

With == 1
VARIABLE x
Init == x = 200
Next == \E keys \in KeysDown({"left", "right"}) : x' = Clamp(x + 4 * Axis(keys, "left", "right"), 20, 620)
Out(name, a, b, s) == <<IF With = 1 THEN {DrawShape(name, a + 3 * d[1], b + 3 * d[2], s, WHITE) : d \in Around(<<0, 0>>)} ELSE <<>>, DrawThing(name, a, b, s)>>
Draw == <<Night, DrawSolids({Rectangle(0, 300, 640, 60)}), {DrawThing("tree", 80 * i, 262, 8) : i \in 0..8}, Out("bat", 420, 180, 5), Out("bomb", 520, 276, 5), IF With = 1 THEN {DrawHeroShape(x + 3 * d[1], 300 + 3 * d[2], 1, "stand", WHITE) : d \in Around(<<0, 0>>)} ELSE <<>>, DrawHero(x, 300, 1, "stand"), Say("walk through the wood")>>
Window == [title |-> "A line round everything", width |-> 640, height |-> 360, tps |-> 60]
====
