---- MODULE NeverTwiceTheSame ----
EXTENDS Kit

With == 1
VARIABLES x, last
Init == x = 100 /\ last = 1
Next == \E keys \in KeysDown({"left", "right"}), n \in 1..4 :
    LET to == Wrap(x + 4 * Axis(keys, "left", "right"), 0, 640)
    IN  x' = to /\ IF to \div 40 # x \div 40 THEN (n # last /\ last' = n) ELSE last' = last
Draw == <<Night, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(x, 300, 1, IF (x \div 20) % 2 = 0 THEN "run1" ELSE "run2"), Say("walk, and listen to the steps")>>
Sound == IF x' \div 40 # x \div 40 THEN PlayToneEx("noise", 400 + With * 45 * last', 120, 50 + With * 5 * last', 45) ELSE <<>>
Window == [title |-> "Never twice the same", width |-> 640, height |-> 360, tps |-> 60]
====
