---- MODULE WhyItWentWrong ----
EXTENDS Kit

With == 1
VARIABLES x, t, who, stop
Foes == 3
At(i) == <<(97 * i + t * (2 + i)) % 700, 120 + 50 * i>>
Init == x = 320 /\ t = 0 /\ who = 0 /\ stop = 0
Next == \E keys \in KeysDown({"up", "down"}) :
    LET hit == {i \in 1..Foes : Distance(At(i), <<320, x>>) < 26}
    IN  IF stop > 1 THEN stop' = stop - 1 /\ UNCHANGED <<x, t, who>>
        ELSE IF stop = 1 THEN stop' = 0 /\ x' = 330 /\ who' = 0 /\ t' = (t + 60) % 4200
        ELSE x' = Clamp(x + 4 * Axis(keys, "up", "down"), 60, 330) /\ t' = (t + 1) % 4200 /\ who' = (IF hit = {} THEN 0 ELSE CHOOSE i \in hit : TRUE) /\ stop' = IF hit = {} THEN 0 ELSE IF With = 1 THEN 50 ELSE 2
Draw == <<Room, [i \in 1..Foes |-> DrawThing("bat", At(i)[1], At(i)[2], 4)], DrawHero(320, x + 18, 1, IF stop > 0 THEN "hurt" ELSE "stand"), IF who > 0 THEN <<DrawRing(At(who), 34, 900, 0, 360, 40, <<0, 0, 0, 150>>), DrawTextCentered("the bat", At(who)[1], At(who)[2] - 60, 20, RED)>> ELSE <<>>, Say("up and down, between the bats")>>
Window == [title |-> "Why it went wrong", width |-> 640, height |-> 360, tps |-> 60]
====
