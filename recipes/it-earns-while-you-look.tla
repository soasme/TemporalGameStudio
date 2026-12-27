---- MODULE ItEarnsWhileYouLook ----
EXTENDS Kit

VARIABLES gold, mills, t
Cost(n) == 10 + 6 * n * n
Init == gold = 0 /\ mills = 0 /\ t = 0
Next == \E taps \in KeysPressed({"space", "x"}) :
    LET buy == "x" \in taps /\ gold >= Cost(mills) /\ mills < 12
    IN  t' = (t + 1) % 30 /\ mills' = (IF buy THEN mills + 1 ELSE mills) /\ gold' = Min(99999, gold - (IF buy THEN Cost(mills) ELSE 0) + One("space" \in taps) + (IF t = 0 THEN mills ELSE 0))
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), [i \in 1..mills |-> <<DrawRectangle(44 * i + 8, 250, 14, 50, BEIGE), {DrawLineEx(<<44 * i + 15, 252>>, Polar(<<44 * i + 15, 252>>, 90 * k + 3 * t, 24), 5, WHITE) : k \in 0..3}>>], DrawTextCentered(gold, 320, 70, 50, GOLD), DrawTextCentered("x: a mill for " \o ToString(Cost(mills)), 320, 140, 20, IF gold >= Cost(mills) THEN LIME ELSE GRAY), Say("space earns one")>>
Window == [title |-> "It earns while you look", width |-> 640, height |-> 360, tps |-> 60]
====
