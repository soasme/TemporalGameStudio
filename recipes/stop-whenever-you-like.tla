---- MODULE StopWheneverYouLike ----
EXTENDS Kit

VARIABLES on, x, dx
Init == on = TRUE /\ x = 100 /\ dx = 4
Next == \E taps \in KeysPressed({"p"}) :
    /\ on' = (IF "p" \in taps THEN ~on ELSE on) /\ (IF on THEN x' = x + dx /\ dx' = (IF x + dx \in 40..600 THEN dx ELSE -dx) ELSE UNCHANGED <<x, dx>>)
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(x, 300, Sign(dx), IF (x \div 12) % 2 = 0 THEN "run1" ELSE "run2"), IF on THEN <<>> ELSE <<DrawRectangle(0, 0, 640, 360, <<20, 22, 40, 190>>), DrawTextCentered("you were on your way to the mill", 320, 150, 20, WHITE), DrawTextCentered("p: go on", 320, 190, 20, GOLD)>>, Say("p stops the world")>>
Window == [title |-> "Stop whenever you like", width |-> 640, height |-> 360, tps |-> 60]
====
