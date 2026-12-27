---- MODULE SlowerToLearnIt ----
EXTENDS Kit

Slow == 2      \* one step in so many ticks
VARIABLES t, clock, y, v
Init == t = 0 /\ clock = 0 /\ y = 0 /\ v = 0
Next == \E keys \in KeysDown({"space"}) :
    IF clock + 1 < Slow THEN clock' = clock + 1 /\ UNCHANGED <<t, y, v>>
    ELSE LET up == IF y = 0 THEN (IF "space" \in keys THEN 13 ELSE 0) ELSE v - 1 IN clock' = 0 /\ t' = (t + 1) % 560 /\ y' = Max(0, y + up) /\ v' = IF y + up <= 0 THEN 0 ELSE up
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), {LET x == 160 + 280 * k - 5 * (t % 56) IN DrawThing("slime", x, 284, 4) : k \in 0..2}, DrawHero(160, 300 - y, 1, IF y > 0 THEN "jump" ELSE IF (t \div 5) % 2 = 0 THEN "run1" ELSE "run2"), Say("jump over the slimes. set Slow to 1 when you can")>>
Window == [title |-> "Slower, to learn it", width |-> 640, height |-> 360, tps |-> 60]
====
