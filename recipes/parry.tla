---- MODULE Parry ----
EXTENDS Kit

Perfect == 6
VARIABLES t, up, said, open
Init == t = 0 /\ up = 0 /\ said = "" /\ open = 0
Next == \E keys \in KeysDown({"space"}) :
    LET now == (t + 1) % 90  held == IF "space" \in keys THEN Min(99, up + 1) ELSE 0
    IN  /\ up' = held /\ t' = (IF open > 0 THEN 0 ELSE now) /\ said' = (IF now = 60 THEN (IF held = 0 THEN "hit" ELSE IF held <= Perfect THEN "PARRY" ELSE "blocked") ELSE said)
        /\ open' = IF now = 60 /\ held \in 1..Perfect THEN 70 ELSE Max(0, open - 1)
Draw == <<Room, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(260, 300, 1, "stand"), IF up > 0 THEN DrawThing("shield", 296, 276, 5) ELSE <<>>, IF t \in 30..59 THEN DrawShape("brute", 400, 264, -6, <<255, 220 - 4 * (t - 30), 120>>) ELSE DrawThing("brute", IF t \in 60..70 THEN 360 ELSE 400, IF open > 0 THEN 280 ELSE 264, -6), DrawTextCentered(said, 330, 120, 40, IF said = "PARRY" THEN GOLD ELSE IF said = "hit" THEN RED ELSE WHITE), Say("raise the shield with space just before the blow")>>
Effects == IF open' = 70 THEN <<Burst(<<310, 270>>, 30, WHITE, 400, 300), Flash(<<255, 255, 255, 60>>, 120)>> ELSE <<>>
Sound == IF t' = 60 \/ open' = 70 THEN (IF open' = 70 THEN PlayToneEx("sine", 1800, 2600, 300, 60) ELSE PlayToneEx("noise", 500, 90, 140, 60)) ELSE <<>>
Window == [title |-> "Parry", width |-> 640, height |-> 360, tps |-> 60]
====
