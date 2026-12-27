---- MODULE SeeYourselfGetBetter ----
EXTENDS Kit

Window == [title |-> "See yourself get better", width |-> 640, height |-> 360, tps |-> 30]
VARIABLES x, line, best, wait
Init == x = 20 /\ line = <<>> /\ best = <<>> /\ wait = 0
Next == \E taps \in KeysPressed({"left", "right"}) :
    LET ok == IF Len(line) % 2 = 0 THEN "left" \in taps ELSE "right" \in taps  to == x + (IF taps # {} THEN 14 ELSE 0)
    IN  IF wait > 0 THEN wait' = wait - 1 /\ UNCHANGED <<x, line, best>>
        ELSE IF to >= 600 THEN x' = 20 /\ line' = <<>> /\ best' = (IF best = <<>> \/ Len(line) < Len(best) THEN line ELSE best) /\ wait' = 20
        ELSE x' = to /\ line' = Append(line, to) /\ UNCHANGED <<best, wait>>
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawThing("flag", 610, 250, 10), IF Len(line) + 1 \in DOMAIN best THEN DrawHeroShape(best[Len(line) + 1], 300, 1, "run1", <<255, 255, 255, 130>>) ELSE <<>>, DrawHero(x, 300, 1, IF (x \div 14) % 2 = 0 THEN "run1" ELSE "run2"), Say("left, right, left, right. best: " \o (IF best = <<>> THEN "none" ELSE ToString(Len(best) \div 3)))>>
====
