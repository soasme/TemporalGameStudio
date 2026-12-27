---- MODULE ItEasesOff ----
EXTENDS Kit

With == 1
VARIABLES hard, falls, t, x
Init == hard = 5 /\ falls = 0 /\ t = 0 /\ x = 320
Rock(i) == <<(Scatter(i + 13 * (t \div 90)) * 6) + 20, (t % 90) * 4 - 20 * i>>
Next == \E keys \in KeysDown({"left", "right"}) :
    LET hit == \E i \in 1..hard : Abs(Rock(i)[1] - x) < 24 /\ Rock(i)[2] \in 270..300
    IN  x' = Clamp(x + 5 * Axis(keys, "left", "right"), 20, 620) /\ t' = (t + 1) % 9000 /\ falls' = (IF t % 90 = 89 THEN 0 ELSE IF hit THEN 1 ELSE falls)
        /\ hard' = IF t % 90 = 89 /\ With = 1 THEN Clamp(hard + (IF falls > 0 THEN -1 ELSE 1), 2, 9) ELSE hard
Draw == <<Room, DrawSolids({Rectangle(0, 300, 640, 60)}), {DrawThing("bomb", Rock(i)[1], Rock(i)[2], 3) : i \in 1..hard}, DrawHero(x, 300, 1, IF falls > 0 THEN "hurt" ELSE "stand"), Say("get out of the way. now " \o ToString(hard) \o " at a time")>>
AlwaysWithinReason == hard \in 2..9
Window == [title |-> "It eases off", width |-> 640, height |-> 360, tps |-> 60]
====
