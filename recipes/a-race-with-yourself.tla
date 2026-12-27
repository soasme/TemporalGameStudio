---- MODULE ARaceWithYourself ----
EXTENDS Kit

VARIABLES x, v, run, last
Init == x = 40 /\ v = 0 /\ run = <<>> /\ last = <<>>
Next == \E keys \in KeysDown({"right", "left"}) :
    LET w == IF v = 0 /\ x < 45 /\ "right" \notin keys THEN 0 ELSE Clamp(v + (IF "right" \in keys THEN 1 ELSE -1), 0, 40) IN
    IF x >= 600 \/ Len(run) > 600 THEN x' = 40 /\ v' = 0 /\ run' = <<>> /\ last' = (IF last = <<>> \/ Len(run) < Len(last) THEN run ELSE last)
    ELSE x' = x + w \div 5 /\ v' = w /\ run' = (IF x' = 40 THEN <<>> ELSE Append(run, x')) /\ UNCHANGED last
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawThing("flag", 610, 270, 8), IF last = <<>> THEN <<>> ELSE DrawHeroShape(IF run = <<>> THEN 40 ELSE last[Min(Len(run), Len(last))], 300, 1, "run1", <<255, 255, 255, 130>>), DrawHero(x, 300, 1, IF v = 0 THEN "stand" ELSE IF (x \div 14) % 2 = 0 THEN "run1" ELSE "run2"), DrawText(<<"best", Len(last)>>, 12, 40, 20, DARKBLUE), Say("hold right")>>
Window == [title |-> "A race with yourself", width |-> 640, height |-> 360, tps |-> 60]
====
