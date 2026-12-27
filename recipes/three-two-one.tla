---- MODULE ThreeTwoOne ----
EXTENDS Kit

VARIABLES t, x
Init == t = 0 /\ x = 60
Next == \E keys \in KeysDown({"right"}), taps \in KeysPressed({"space"}) :
    IF "space" \in taps THEN t' = 0 /\ x' = 60 ELSE t' = Min(400, t + 1) /\ x' = IF t > 180 /\ "right" \in keys THEN Min(600, x + 6) ELSE x
Draw == LET n == t \div 60  a == t % 60 IN <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawThing("car", x, 286, 5), IF n < 3 THEN DrawTextCentered(3 - n, 320, 150 - (90 - a) \div 2, 150 - a, <<255, 255, 255, 255 - 3 * a>>) ELSE IF t < 230 THEN DrawTextCentered("go!", 320, 110, 90, GOLD) ELSE <<>>, Say("right drives, space again")>>
Sound == IF t' \in {1, 61, 121} THEN PlayToneEx("square", 440, 440, 120, 30) ELSE IF t' = 181 THEN PlayToneEx("square", 880, 880, 450, 35) ELSE <<>>
Window == [title |-> "Three, two, one", width |-> 640, height |-> 360, tps |-> 60]
====
