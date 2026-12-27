---- MODULE HitStop ----
EXTENDS Kit

With == 1
Stop == 7
VARIABLES t, stop, x
Init == t = 0 /\ stop = 0 /\ x = 400
Next == \E taps \in KeysPressed({"space"}) :
    LET hit == t = 10 /\ stop = 0
    IN  IF stop > 1 THEN stop' = stop - 1 /\ UNCHANGED <<t, x>>
        ELSE /\ stop' = (IF hit /\ stop = 0 THEN 1 + With * Stop ELSE 0) /\ t' = (IF t = 0 THEN One("space" \in taps) ELSE IF hit THEN 11 ELSE (t + 1) % 30)
             /\ x' = IF t \in 11..16 THEN x + 8 ELSE IF x > 400 THEN x - 1 ELSE x
Draw == <<Room, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(320, 300, 1, IF t > 0 THEN "run1" ELSE "stand"), IF t \in 6..18 THEN DrawThing("sword", 330 + 5 * Min(t, 11), 270, 5) ELSE <<>>,
          IF stop > 0 THEN DrawShape("slime", x, 280, -5, WHITE) ELSE DrawThing("slime", x, 280, -5), Say("space strikes")>>
Effects == IF stop' > stop THEN <<Burst(<<385, 270>>, 14, YELLOW, 350, 300), Shake(5, 150)>> ELSE <<>>
Sound == IF stop' > stop THEN PlayToneEx("noise", 700, 120, 140, 80) ELSE <<>>
Window == [title |-> "Hit stop", width |-> 640, height |-> 360, tps |-> 60]
====
