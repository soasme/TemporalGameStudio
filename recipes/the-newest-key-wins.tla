---- MODULE TheNewestKeyWins ----
EXTENDS Kit

With == 1
VARIABLES x, last
Init == x = 320 /\ last = 1
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"left", "right"}) :
    LET now  == IF Cardinality(taps) = 1 THEN Axis(taps, "left", "right") ELSE last
        both == {"left", "right"} \subseteq keys
    IN  last' = now /\ x' = Clamp(x + 5 * (IF both THEN With * now ELSE Axis(keys, "left", "right")), 20, 620)
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(x, 300, last, IF (x \div 14) % 2 = 0 THEN "run1" ELSE "run2"), Say("hold one, then press the other as well")>>
Window == [title |-> "The newest key wins", width |-> 640, height |-> 360, tps |-> 60]
====
