---- MODULE HeSaysWhatHeWillDo ----
EXTENDS Kit

With == 1
Warn == 32
VARIABLES t, y, v, hits
Init == t = 0 /\ y = 0 /\ v = 0 /\ hits = 0
Next == \E taps \in KeysPressed({"space"}) :
    LET up == IF y = 0 THEN (IF "space" \in taps THEN 14 ELSE 0) ELSE v - 1  now == (t + 1) % 130
    IN  t' = now /\ y' = Max(0, y + up) /\ v' = (IF y + up <= 0 THEN 0 ELSE up) /\ hits' = IF now = 70 + Warn /\ y < 30 THEN hits + 1 ELSE hits
Draw == LET warns == t \in 70..(69 + Warn)  hits_ == t \in (70 + Warn)..(80 + Warn) IN
    <<Room, DrawSolids({Rectangle(0, 300, 640, 60)}), IF warns /\ With = 1 THEN <<DrawShape("brute", 430, 264, -6, <<255, 210, 110>>), DrawRectangle(170, 292, 230, 8, <<255, 90, 70, 60 + 5 * (t - 70)>>)>> ELSE DrawThing("brute", 430, 264, -6),
      IF hits_ THEN DrawRectangle(170, 276, 240, 24, ORANGE) ELSE <<>>, DrawHero(240, 300 - y, 1, IF hits_ /\ y < 30 THEN "hurt" ELSE IF y > 0 THEN "jump" ELSE "stand"), Say("jump over the fire. hit " \o ToString(hits) \o " times")>>
Window == [title |-> "He says what he will do", width |-> 640, height |-> 360, tps |-> 60]
====
