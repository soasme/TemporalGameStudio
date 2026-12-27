---- MODULE OneAfterTheOther ----
EXTENDS Kit

With == 1
VARIABLE t
Init == t = 0
Next == \E taps \in KeysPressed({"space"}) : t' = IF "space" \in taps THEN 0 ELSE Min(t + 1, 120)
Draw == <<Room, {LET s == Clamp(t - With * 5 * i, 0, 20)  size == IF s = 0 THEN 0 ELSE EaseBack(0, 70, s, 20) IN
          <<DrawRectangleRounded(Rectangle(80 + 80 * (i % 7) - size \div 2, 130 + 90 * (i \div 7) - size \div 2, size, size), 30, 6, <<90, 96, 150>>), IF s > 8 THEN DrawThing(<<"coin", "gem", "key", "star", "heart", "potion", "bomb">>[1 + (i % 7)], 80 + 80 * (i % 7), 130 + 90 * (i \div 7), 4) ELSE <<>>>> : i \in 0..13}, Say("space shows them again")>>
Window == [title |-> "One after the other", width |-> 640, height |-> 360, tps |-> 60]
====
