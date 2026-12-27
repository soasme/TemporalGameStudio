---- MODULE ItLiesButItIsNotFixedYet ----
EXTENDS Kit

With == 1
Window == [title |-> "It lies, but it is not fixed yet", width |-> 640, height |-> 360, tps |-> 20]
Wait == 10     \* ticks until it is fixed
Most == 8      \* pushes that set the clock back
VARIABLES x, y, clock, pushes, fixed
Floor(c) == IF c \in 5..7 THEN 6 ELSE 8
Init == x = 6 /\ y = 1 /\ clock = 0 /\ pushes = 0 /\ fixed = {}
Next == \E taps \in KeysPressed({"left", "right"}) :
    LET to   == Clamp(x + Axis(taps, "left", "right"), 1, 11)
        nx   == IF y <= Floor(to) THEN to ELSE x
        lies == y = Floor(nx)
        push == nx # x /\ pushes < Most
        done == lies /\ clock >= With * Wait /\ ~push
    IN  /\ x' = (IF done THEN 6 ELSE nx) /\ y' = IF done THEN 1 ELSE IF lies THEN y ELSE y + 1
        /\ clock' = IF done \/ ~lies \/ push THEN 0 ELSE clock + 1
        /\ pushes' = IF done THEN 0 ELSE IF lies /\ push THEN pushes + 1 ELSE pushes
        /\ fixed' = IF done THEN (IF Cardinality(fixed) > 5 THEN {} ELSE fixed \cup {<<nx, y>>}) ELSE fixed
Block(c, color) == DrawRectangle(100 + 38 * c[1], 20 + 34 * c[2], 36, 32, color)
Draw == <<Room, {Block(<<c, Floor(c) + 1>>, GRAY) : c \in 1..11}, {Block(c, PURPLE) : c \in fixed}, Block(<<x, y>>, IF clock > 0 THEN <<255, 255 - 12 * clock, 120>> ELSE GOLD), Say("push it off the step after it has landed")>>
AlwaysFixedInTime == pushes <= Most /\ clock <= Wait
Small == Cardinality(fixed) < 2
====
