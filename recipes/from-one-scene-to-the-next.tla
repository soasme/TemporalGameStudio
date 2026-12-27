---- MODULE FromOneSceneToTheNext ----
EXTENDS Kit

VARIABLES place, t      \* t: 0 is open, 30 is dark
Init == place = 1 /\ t = 0
Next == \E taps \in KeysPressed({"space"}) :
    /\ t' = (IF t = 0 THEN One("space" \in taps) ELSE (t + 1) % 60) /\ place' = IF t = 30 THEN 3 - place ELSE place
Draw == LET open == IF t = 0 THEN 700 ELSE EaseIn(420, 0, IF t < 30 THEN t ELSE 60 - t, 30) IN
    <<IF place = 1 THEN Meadow ELSE Night, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawThing(IF place = 1 THEN "tree" ELSE "skull", 160, 262, 8), DrawHero(400, 300, -1, "stand"), IF t > 0 THEN DrawRing(<<400, 280>>, Max(0, open), 900, 0, 360, 60, BLACK) ELSE <<>>, Say("space goes elsewhere")>>
Window == [title |-> "From one scene to the next", width |-> 640, height |-> 360, tps |-> 60]
====
