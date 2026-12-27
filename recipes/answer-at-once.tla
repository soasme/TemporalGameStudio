---- MODULE AnswerAtOnce ----
EXTENDS Kit

With == 1
VARIABLES x, line, puff      \* line: the keys of the last ticks
Init == x = 320 /\ line = [i \in 1..8 |-> 0] /\ puff = 0
Next == \E keys \in KeysDown({"left", "right"}) :
    LET go == Axis(keys, "left", "right")  use == IF With = 1 THEN go ELSE line[1]
    IN  line' = Append(Tail(line), go) /\ x' = Clamp(x + 6 * use, 20, 620) /\ puff' = IF use # 0 /\ x' # x THEN 6 ELSE Max(0, puff - 1)
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(x, 300, 1, IF puff = 0 THEN "stand" ELSE IF (x \div 18) % 2 = 0 THEN "run1" ELSE "run2"), DrawCircle(320, 330, 10, IF line[8] # 0 THEN GOLD ELSE DARKGRAY), Say("the light is your key. is he with it?")>>
Window == [title |-> "Answer at once", width |-> 640, height |-> 360, tps |-> 60]
====
