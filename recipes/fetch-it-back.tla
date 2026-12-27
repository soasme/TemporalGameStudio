---- MODULE FetchItBack ----
EXTENDS Kit

VARIABLES x, coins, lost, wait
Init == x = 60 /\ coins = 5 /\ lost = [x |-> 0, n |-> 0] /\ wait = 0
Next == \E keys \in KeysDown({"left", "right"}) :
    LET to == Clamp(x + 5 * Axis(keys, "left", "right"), 20, 620)  dies == x \in 480..484 \/ x \in 500..504
        got == lost.n > 0 /\ Abs(lost.x - x) < 20 /\ wait = 0
    IN  /\ wait' = Max(0, IF dies THEN 40 ELSE wait - 1) /\ x' = (IF dies THEN 60 ELSE to)
        /\ coins' = (IF dies THEN 0 ELSE IF got THEN coins + lost.n ELSE coins) /\ lost' = IF dies THEN [x |-> x - 40, n |-> coins + 0] ELSE IF got THEN [lost EXCEPT !.n = 0] ELSE lost
Draw == <<Night, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawTriangle(<<476, 300>>, <<516, 300>>, <<496, 262>>, RED), IF lost.n > 0 THEN <<DrawThing("coin", lost.x, 280, 4), DrawText(lost.n, lost.x - 5, 240, 20, GOLD)>> ELSE <<>>, DrawHero(x, 300, 1, "stand"), Say("coins: " \o ToString(coins))>>
AlwaysAtMostFive == coins + lost.n <= 5
Window == [title |-> "Fetch it back", width |-> 640, height |-> 360, tps |-> 60]
====
