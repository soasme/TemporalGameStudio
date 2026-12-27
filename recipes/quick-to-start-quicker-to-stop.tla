---- MODULE QuickToStartQuickerToStop ----
EXTENDS Kit

With == 1
Fast == 50     \* tenths of a pixel a tick
Start == 9
Stop  == 12
Turn  == 20
VARIABLES x, v
Init == x = 3200 /\ v = 0
Next == \E keys \in KeysDown({"left", "right"}) :
    LET go == Axis(keys, "left", "right")
        by == IF With = 0 THEN 2 ELSE IF go = 0 THEN Stop ELSE IF go * v < 0 THEN Turn ELSE Start
    IN  v' = Approach(v, go * Fast, by) /\ x' = Clamp(x + v', 200, 6200)
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(x \div 10, 300, IF v < 0 THEN -1 ELSE 1, IF v = 0 THEN "stand" ELSE IF (x \div 120) % 2 = 0 THEN "run1" ELSE "run2"), DrawBar(270, 330, 100, 8, Abs(v), Fast, GOLD), Say("run, stop, turn")>>
Window == [title |-> "Quick to start, quicker to stop", width |-> 640, height |-> 360, tps |-> 60]
====
