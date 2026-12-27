---- MODULE GoodAndPerfect ----
EXTENDS Kit

Wide == 12
Narrow == 3
VARIABLES t, score, said, age
Init == t = 0 /\ score = 0 /\ said = "" /\ age = 0
Next == \E taps \in KeysPressed({"space"}) :
    LET off == Abs(t - 60)  hit == "space" \in taps
    IN  /\ t' = (IF hit THEN 0 ELSE (t + 1) % 120) /\ said' = (IF hit THEN (IF off <= Narrow THEN "perfect!" ELSE IF off <= Wide THEN "good" ELSE "oh") ELSE said)
        /\ age' = (IF hit THEN 0 ELSE Min(60, age + 1)) /\ score' = score + (IF ~hit THEN 0 ELSE IF off <= Narrow THEN 5 ELSE IF off <= Wide THEN 2 ELSE 0)
Draw == <<Room, DrawRectangle(80, 170, 480, 30, <<70, 74, 120>>), DrawRectangle(320 - 4 * Wide, 170, 8 * Wide, 30, LIME), DrawRectangle(320 - 4 * Narrow, 170, 8 * Narrow, 30, GOLD), DrawRectangle(80 + 4 * t - 3, 160, 6, 50, WHITE), IF age < 40 THEN DrawTextCentered(said, 320, 110 - age \div 2, 30, WHITE) ELSE <<>>, DrawTextCentered(score, 320, 250, 40, GOLD), Say("space in the green, or in the gold")>>
Window == [title |-> "Good, and perfect", width |-> 640, height |-> 360, tps |-> 60]
====
