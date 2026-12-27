---- MODULE BothAtOnce ----
EXTENDS Kit

Window == [title |-> "Both at once", width |-> 640, height |-> 360, tps |-> 20]
What == <<"shield", "potion", "sword">>      \* each beats the one after it, and the last the first
VARIABLES me, he, score, liked
Init == me = 0 /\ he = 0 /\ score = <<0, 0>> /\ liked = <<0, 0, 0>>
Often == CHOOSE i \in 1..3 : \A j \in 1..3 : liked[i] >= liked[j]
Beats(a, b) == b = (a % 3) + 1
Next == \E taps \in KeysPressed({"1", "2", "3"}), any \in 1..3, clever \in BOOLEAN :
    LET n == IF "1" \in taps THEN 1 ELSE IF "2" \in taps THEN 2 ELSE 3  h == IF clever THEN ((Often + 1) % 3) + 1 ELSE any IN
    IF taps = {} THEN UNCHANGED <<me, he, score, liked>> ELSE me' = n /\ he' = h /\ liked' = [liked EXCEPT ![n] = Min(@ + 1, 20)] /\ score' = IF Beats(n, h) THEN <<score[1] + 1, score[2]>> ELSE IF Beats(h, n) THEN <<score[1], score[2] + 1>> ELSE score
Draw == <<Room, DrawHero(100, 240, 1, "stand"), DrawThing("brute", 540, 210, -5), IF me = 0 THEN <<>> ELSE <<DrawThing(What[me], 220, 200, 10), DrawThing(What[he], 420, 200, 10), DrawTextCentered(IF Beats(me, he) THEN ">" ELSE IF Beats(he, me) THEN "<" ELSE "=", 320, 170, 60, GOLD)>>, DrawTextCentered(ToString(score[1]) \o " : " \o ToString(score[2]), 320, 60, 40, WHITE), DrawText("1 shield    2 potion    3 sword", 140, 310, 20, WHITE), Say("he remembers what you like")>>
Small == score[1] + score[2] < 4
====
