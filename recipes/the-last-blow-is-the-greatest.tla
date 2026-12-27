---- MODULE TheLastBlowIsTheGreatest ----
EXTENDS Kit

VARIABLES hp, stop, dead
Init == hp = 4 /\ stop = 0 /\ dead = 0
Next == \E taps \in KeysPressed({"space"}) :
    IF stop > 0 THEN stop' = stop - 1 /\ UNCHANGED <<hp, dead>>
    ELSE IF dead > 0 THEN dead' = (dead + 1) % 60 /\ hp' = (IF dead = 59 THEN 4 ELSE 0) /\ UNCHANGED stop
    ELSE IF "space" \in taps THEN hp' = hp - 1 /\ stop' = (IF hp = 1 THEN 16 ELSE 4) /\ dead' = One(hp = 1) ELSE UNCHANGED <<hp, stop, dead>>
Draw == <<Room, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(260, 300, 1, IF stop > 0 THEN "run1" ELSE "stand"),
          IF dead > 0 /\ stop = 0 THEN DrawThing("slime", 360 + 5 * dead, 280 - dead * 8 + (dead * dead) \div 5, 5) ELSE IF stop > 0 THEN DrawShape("slime", 360, 280, 5, WHITE) ELSE DrawThing("slime", 360, 280, 5), DrawBar(330, 230, 60, 6, hp, 4, RED), Say("space, four times")>>
Effects == IF hp' < hp THEN (IF hp' = 0 THEN <<Burst(<<360, 270>>, 60, LIME, 500, 700), Shake(14, 350)>> ELSE <<Burst(<<345, 270>>, 10, LIME, 250, 300), Shake(3, 100)>>) ELSE <<>>
Sound == IF hp' < hp THEN (IF hp' = 0 THEN PlayToneEx("noise", 900, 40, 600, 95) ELSE PlayToneEx("noise", 900, 300, 90, 60)) ELSE <<>>
Window == [title |-> "The last blow is the greatest", width |-> 640, height |-> 360, tps |-> 60]
====
