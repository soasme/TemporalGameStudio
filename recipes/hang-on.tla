---- MODULE HangOn ----
EXTENDS Kit

With == 1
Rocks == {Rectangle(0, 320, 300, 40), Rectangle(380, 170, 260, 190)}
VARIABLES man, v, hangs
Init == man = Man(60, 286) /\ v = 0 /\ hangs = FALSE
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"up", "down", "space"}) :
    LET up   == IF taps \cap {"space", "up"} # {} /\ OnFloor(man, Rocks) THEN -16 ELSE Min(v + 1, 12)
        to   == Move(man, <<4 * Axis(keys, "left", "right"), up>>, Rocks)
        grab == With = 1 /\ up > 0 /\ to.x = 356 /\ "right" \in keys /\ man.y < 170 /\ to.y >= 170
    IN  IF hangs
        THEN /\ hangs' = (taps = {}) /\ v' = 0
             /\ man' = IF taps \cap {"up", "space"} # {} THEN Man(384, 136) ELSE man
        ELSE /\ hangs' = grab /\ v' = IF grab \/ to.y # man.y + up THEN 0 ELSE up
             /\ man' = IF to.y > 380 \/ to.x > 600 THEN Man(60, 200) ELSE IF grab THEN Man(356, 170) ELSE to
Draw == <<Meadow, DrawSolids(Rocks), IF hangs THEN DrawHero(man.x + 12, man.y + 34, 1, "run1") ELSE DrawMan(man, 1, v), Say(IF hangs THEN "up to climb, down to let go" ELSE "jump over to the high ground")>>
Window == [title |-> "Hang on", width |-> 640, height |-> 360, tps |-> 60]
====
