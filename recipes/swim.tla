---- MODULE Swim ----
EXTENDS Kit

Top == 150     \* where the water begins
VARIABLES x, y, dx, v      \* in tenths
Init == x = 3200 /\ y = 1200 /\ dx = 0 /\ v = 0
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"space"}) :
    LET wet == y > 10 * Top
        up  == IF wet THEN (IF "space" \in taps THEN (IF y < 10 * Top + 150 THEN -110 ELSE -45) ELSE Approach(v, 12, 2)) ELSE v + 6
    IN  /\ dx' = Approach(dx, (IF wet THEN 25 ELSE 40) * Axis(keys, "left", "right"), IF wet THEN 1 ELSE 5) /\ x' = Clamp(x + dx, 200, 6200)
        /\ v' = up /\ y' = Clamp(y + up, 300, 3400)
Draw == <<ClearBackground(SKYBLUE), DrawHero(x \div 10, y \div 10, IF dx < 0 THEN -1 ELSE 1, "jump"), DrawRectangle(0, Top, 640, 210, <<40, 110, 200, 130>>), {DrawThing("fish", 80 + 130 * i, 220 + 25 * (i % 3), 3) : i \in 1..4}, Say("space is a stroke, and at the top a leap")>>
Window == [title |-> "Swim", width |-> 640, height |-> 360, tps |-> 60]
====
