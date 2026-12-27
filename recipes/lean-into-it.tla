---- MODULE LeanIntoIt ----
EXTENDS Kit

With == 1
VARIABLES x, v, lean
Init == x = 3200 /\ v = 0 /\ lean = 0
Next == \E keys \in KeysDown({"left", "right"}) :
    LET go == Axis(keys, "left", "right")
    IN  v' = Approach(v, 70 * go, 4) /\ x' = Wrap(x + v, 0, 6400) /\ lean' = Approach(lean, 14 * go - v \div 12, 1)
Draw == <<Field, DrawRectanglePro(Rectangle(x \div 10, 300, 70, 90), <<35, 90>>, With * lean, RED), DrawRectanglePro(Rectangle(x \div 10, 300, 50, 26), <<25, 82>>, With * lean, SKYBLUE), DrawCircle(x \div 10 - 22, 300, 12, BLACK), DrawCircle(x \div 10 + 22, 300, 12, BLACK), Say("drive, and brake")>>
Window == [title |-> "Lean into it", width |-> 640, height |-> 360, tps |-> 60]
====
