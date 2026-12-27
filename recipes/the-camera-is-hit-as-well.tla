---- MODULE TheCameraIsHitAsWell ----
EXTENDS Kit

With == 1
VARIABLE t
Init == t = 0
Next == \E taps \in KeysPressed({"space"}) : t' = IF "space" \in taps THEN 12 ELSE Max(0, t - 1)
Draw == <<Mode2D(Camera2D(<<320, 220>>, <<320, 220>>, 0, 100 + (With * t * t) \div 12), <<Room, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(270, 300, 1, IF t > 0 THEN "run1" ELSE "stand"), IF t > 8 THEN DrawShape("brute", 380, 264, -6, WHITE) ELSE DrawThing("brute", 380 + t, 264, -6)>>), Say("space")>>
Sound == IF t' = 12 THEN PlayToneEx("noise", 600, 80, 150, 80) ELSE <<>>
Window == [title |-> "The camera is hit as well", width |-> 640, height |-> 360, tps |-> 60]
====
