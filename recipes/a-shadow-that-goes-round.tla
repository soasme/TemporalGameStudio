---- MODULE AShadowThatGoesRound ----
EXTENDS Kit

Wait == <<60, 180, 400>>
Keys == <<"z", "x", "c">>
VARIABLE left
Init == left = <<0, 0, 0>>
Next == \E taps \in KeysPressed({"z", "x", "c"}) : left' = [i \in 1..3 |-> IF left[i] = 0 /\ Keys[i] \in taps THEN Wait[i] + 6 ELSE Max(0, left[i] - 1)]
Draw == <<Room, [i \in 1..3 |-> LET x == 170 + 150 * (i - 1) IN <<DrawCircle(x, 190, 52, IF left[i] \in 1..6 THEN WHITE ELSE <<90, 96, 150>>), DrawThing(<<"sword", "bomb", "star">>[i], x, 190, 7), IF left[i] > 6 THEN DrawCircleSector(<<x, 190>>, 52, -90, -90 + (360 * (left[i] - 6)) \div Wait[i], 36, <<0, 0, 0, 170>>) ELSE <<>>, DrawTextCentered(Keys[i], x, 256, 20, GOLD)>>], Say("z, x, c")>>
Window == [title |-> "A shadow that goes round", width |-> 640, height |-> 360, tps |-> 60]
====
