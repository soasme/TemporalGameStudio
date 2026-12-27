---- MODULE GroundPound ----
EXTENDS Kit

VARIABLES y, v, wait, box
Init == y = 0 /\ v = 0 /\ wait = 0 /\ box = 0
Next == \E taps \in KeysPressed({"space", "down"}) :
    LET begin == "down" \in taps /\ y > 20 /\ wait = 0 /\ v > -20
        up    == IF wait > 1 \/ begin THEN 0 ELSE IF wait = 1 THEN -22 ELSE IF y = 0 THEN (IF "space" \in taps THEN 16 ELSE 0) ELSE IF v = -22 THEN v ELSE v - 1
        land  == y + up <= 0
    IN  /\ y' = Max(0, y + up) /\ v' = (IF land THEN 0 ELSE up) /\ wait' = (IF begin THEN 12 ELSE Max(0, wait - 1))
        /\ box' = IF land /\ up = -22 THEN 40 ELSE Max(0, box - 1)
Draw == <<Room, DrawSolids({Rectangle(0, 300, 640, 60)}), {DrawThing("crate", 320 + d, 285 - (box * (40 - box)) \div 8, 3) : d \in {-90, -140, 90, 140}}, DrawHero(320, 300 - y, 1, IF wait > 0 THEN "run2" ELSE IF y > 0 THEN "jump" ELSE "stand"), Say("jump, then down")>>
Effects == IF box' = 40 THEN <<Shake(12, 250), Burst(<<320, 300>>, 30, BEIGE, 300, 400)>> ELSE <<>>
Sound == IF box' = 40 THEN PlayToneEx("noise", 300, 60, 250, 90) ELSE <<>>
Window == [title |-> "Ground pound", width |-> 640, height |-> 360, tps |-> 60]
====
