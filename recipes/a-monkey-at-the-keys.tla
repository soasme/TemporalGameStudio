---- MODULE AMonkeyAtTheKeys ----
EXTENDS Kit

Holes == {<<150, 210>>, <<330, 370>>, <<480, 580>>}
VARIABLES x, y, v, graves, n
Init == x = 20 /\ y = 0 /\ v = 0 /\ graves = <<0, 0, 0>> /\ n = 0
Over(a) == \E h \in Holes : a \in h[1]..h[2]
Next == \E luck \in 1..14 :
    LET up == IF y = 0 THEN (IF luck = 1 THEN 11 ELSE 0) ELSE v - 1  dead == y = 0 /\ Over(x) /\ v <= 0  end == x > 630
        g == IF x < 280 THEN 1 ELSE IF x < 430 THEN 2 ELSE 3
    IN  IF dead \/ end THEN x' = 20 /\ y' = 0 /\ v' = 0 /\ n' = (n + 1) % 1000 /\ graves' = (IF dead THEN [graves EXCEPT ![g] = Min(@ + 1, 99)] ELSE graves)
        ELSE x' = x + 5 /\ y' = Max(0, y + up) /\ v' = (IF y + up <= 0 THEN 0 ELSE up) /\ UNCHANGED <<n, graves>>
Draw == <<Night, DrawRectangle(0, 300, 640, 60, <<84, 90, 130>>), {DrawRectangle(h[1], 300, h[2] - h[1], 60, <<16, 16, 34>>) : h \in Holes}, DrawHero(x, 300 - y, 1, IF y > 0 THEN "jump" ELSE "run1"), [i \in 1..3 |-> <<DrawThing("skull", <<180, 350, 530>>[i], 150, 4), DrawTextCentered(graves[i], <<180, 350, 530>>[i], 180, 30, WHITE)>>], DrawText(<<"tries", n>>, 12, 40, 20, GRAY), Say("nobody is playing. look where it dies")>>
Window == [title |-> "A monkey at the keys", width |-> 640, height |-> 360, tps |-> 60]
====
