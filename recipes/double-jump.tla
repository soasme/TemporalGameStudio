---- MODULE DoubleJump ----
EXTENDS Kit

Jumps == 2
VARIABLES y, v, left, made
Init == y = 0 /\ v = 0 /\ left = Jumps /\ made = 0
Next == \E taps \in KeysPressed({"space"}) :
    LET jump == "space" \in taps /\ left > 0
        up   == IF jump THEN (IF y = 0 THEN 14 ELSE 12) ELSE v - 1
        land == y + up <= 0
    IN  /\ y' = Max(0, y + up) /\ v' = (IF land THEN 0 ELSE Max(up, -14)) /\ left' = (IF land THEN Jumps ELSE left - One(jump)) /\ made' = IF land THEN 0 ELSE made + One(jump)
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(320, 300 - y, 1, IF y > 0 THEN "jump" ELSE "stand"), [i \in 1..left |-> DrawCircle(300 + 12 * i, 330, 4, GOLD)], Say("space, and space again")>>
Effects == IF v' = 12 /\ y > 0 THEN Burst(<<320, 300 - y>>, 8, WHITE, 120, 300) ELSE <<>>
AlwaysTwoAtMost == made <= Jumps
Window == [title |-> "Double jump", width |-> 640, height |-> 360, tps |-> 60]
====
