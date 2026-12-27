---- MODULE TheOddWallWasOdd ----
EXTENDS Kit

Rocks == {Rectangle(0, 300, 640, 60), Rectangle(420, 40, 20, 180), Rectangle(420, 40, 220, 20)}
False_ == Rectangle(420, 220, 20, 80)
VARIABLES x, found
Init == x = 100 /\ found = FALSE
Next == \E keys \in KeysDown({"left", "right"}) : x' = Clamp(x + 4 * Axis(keys, "left", "right"), 20, 600) /\ found' = (found \/ x > 540)
Draw == <<Room, DrawSolids(Rocks), IF x > 430 THEN <<DrawRectangle(440, 60, 200, 240, <<90, 80, 60>>), DrawThing(IF found THEN "opened" ELSE "chest", 560, 278, 5)>> ELSE DrawRectangle(440, 60, 200, 240, <<30, 30, 50>>), DrawRectangleRec(False_, <<112, 80, 68, IF x > 400 THEN 90 ELSE 255>>), DrawHero(x, 300, 1, IF (x \div 12) % 2 = 0 THEN "run1" ELSE "run2"), Say(IF found THEN "how did you know?" ELSE "there is nothing to see here")>>
Window == [title |-> "The odd wall was odd", width |-> 640, height |-> 360, tps |-> 60]
====
