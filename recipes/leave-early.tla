---- MODULE LeaveEarly ----
EXTENDS Kit

With == 1
VARIABLES x, t      \* t: ticks of the stroke, 0 is none. 1 to 8 start, to 14 it cuts, to 40 he recovers
Init == x = 200 /\ t = 0
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"space"}) :
    LET go   == Axis(keys, "left", "right")
        free == t = 0 \/ (With = 1 /\ t > 14)
    IN  /\ x' = Clamp(x + (IF free THEN 4 * go ELSE 0), 20, 620)
        /\ t' = IF free /\ "space" \in taps THEN 1 ELSE IF t = 0 \/ t = 40 \/ (free /\ go # 0) THEN 0 ELSE t + 1
Draw == <<Room, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(x, 300, 1, IF t \in 1..14 THEN "run1" ELSE "stand"),
          IF t \in 9..40 THEN DrawThing("sword", x + 34, 284 - Max(0, 12 - t) * 4, 4) ELSE <<>>, DrawBar(x - 30, 320, 60, 8, 40 - t, 40, IF t \in 1..14 THEN RED ELSE LIME), Say("space strikes. then walk on at once")>>
Window == [title |-> "Leave early", width |-> 640, height |-> 360, tps |-> 60]
====
