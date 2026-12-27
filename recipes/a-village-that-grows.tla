---- MODULE AVillageThatGrows ----
EXTENDS Kit

VARIABLES coins, houses, t
Init == coins = 0 /\ houses = 0 /\ t = 0
Next == \E taps \in KeysPressed({"space"}) :
    LET buy == "space" \in taps /\ coins >= 3 * (houses + 1) IN t' = (t + 1) % 40 /\ houses' = (IF buy THEN (houses + 1) % 9 ELSE houses) /\ coins' = (IF buy THEN 0 ELSE Min(99, coins + (IF t = 0 THEN 1 + houses ELSE 0) + One("space" \in taps)))
House(i) == LET x == 60 + 72 * ((i * 5) % 8)  h == 30 + 7 * (i % 4) IN <<DrawRectangle(x, 300 - h, 44, h, <<226, 200, 160>>), DrawTriangle(<<x - 6, 300 - h>>, <<x + 50, 300 - h>>, <<x + 22, 270 - h>>, IF i % 2 = 0 THEN RED ELSE BLUE), DrawRectangle(x + 16, 282, 12, 18, BROWN)>>
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), [i \in 1..houses |-> House(i)], DrawHero(20, 300, 1, "stand"), DrawThing("coin", 24, 56, 4), DrawText(<<coins, "of", 3 * (houses + 1)>>, 50, 46, 20, WHITE), Say("space works, and builds as soon as there is enough")>>
Window == [title |-> "A village that grows", width |-> 640, height |-> 360, tps |-> 60]
====
