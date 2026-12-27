---- MODULE JumpBuffering ----
EXTENDS Kit

With == 1
Early == 8     \* ticks for which a press is remembered
VARIABLES y, v, press
Init == y = 0 /\ v = 0 /\ press = 0
Next == \E taps \in KeysPressed({"space"}) :
    LET asked == IF "space" \in taps THEN 1 + With * Early ELSE Max(0, press - 1)
        jump  == asked > 0 /\ y = 0
        up    == IF jump THEN 14 ELSE v - 1
    IN  /\ y' = Max(0, y + up) /\ v' = IF y' = 0 THEN 0 ELSE up
        /\ press' = IF jump THEN 0 ELSE asked
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(320, 300 - y, 1, IF y > 0 THEN "jump" ELSE "stand"),
          IF press > 0 /\ y > 0 THEN DrawCircle(320, 240 - y, 6, GOLD) ELSE <<>>, Say("press space again just before the ground")>>
Window == [title |-> "Jump buffering", width |-> 640, height |-> 360, tps |-> 60]
====
