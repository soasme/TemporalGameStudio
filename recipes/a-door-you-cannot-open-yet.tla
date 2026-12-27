---- MODULE ADoorYouCannotOpenYet ----
EXTENDS Kit

Rocks == {Rectangle(0, 300, 1400, 60)}
VARIABLES x, has, open
Init == x = 100 /\ has = FALSE /\ open = FALSE
Next == \E keys \in KeysDown({"left", "right"}) :
    LET to == Clamp(x + 6 * Axis(keys, "left", "right"), 20, 1380)  blocked == ~has /\ to < 60
    IN  x' = (IF blocked THEN x ELSE to) /\ has' = (has \/ x > 1250) /\ open' = (open \/ (has /\ x < 80))
Draw == <<Room, Mode2D(Camera2D(<<320, 0>>, <<Clamp(x, 320, 1080), 0>>, 0, 100), <<DrawSolids(Rocks), IF open THEN DrawShape("door", 50, 250, 10, <<255, 236, 160>>) ELSE DrawThing("door", 50, 250, 10), IF has THEN <<>> ELSE DrawThing("key", 1290, 270, 4), DrawHero(x, 300, 1, IF (x \div 14) % 2 = 0 THEN "run1" ELSE "run2")>>),
          IF has THEN DrawThing("key", 610, 56, 4) ELSE <<>>, Say(IF open THEN "home again" ELSE IF has THEN "where was that door?" ELSE IF x < 110 THEN "it is locked" ELSE "go on")>>
Window == [title |-> "A door you cannot open yet", width |-> 640, height |-> 360, tps |-> 60]
====
