---- MODULE ThreeInARow ----
EXTENDS Kit

VARIABLES n, t      \* the stroke, and its ticks
Long == <<18, 18, 34>>
Init == n = 0 /\ t = 0
Next == \E taps \in KeysPressed({"space"}) :
    LET ask == "space" \in taps  open == n # 0 /\ n < 3 /\ t > 10
    IN  \/ (n = 0 \/ (n = 3 /\ t > Long[3])) /\ n' = One(ask) /\ t' = 0
        \/ open /\ ask /\ n' = n + 1 /\ t' = 0
        \/ n # 0 /\ ~(open /\ ask) /\ ~(n = 3 /\ t > Long[3]) /\ (IF t > Long[n] + 14 THEN n' = 0 /\ t' = 0 ELSE n' = n /\ t' = t + 1)
Draw == <<Room, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(260 + 14 * n, 300, 1, IF n > 0 /\ t < 10 THEN "run1" ELSE "stand"),
          IF n > 0 /\ t < 14 THEN DrawThing("sword", 300 + 14 * n + 2 * t, 270 - 10 * n, 3 + 2 * n) ELSE <<>>, [i \in 1..n |-> DrawTextCentered(<<"one", "two", "THREE">>[i], 200 + 60 * i, 80, 20 + 6 * i, GOLD)], Say("space, space, space, in time")>>
Sound == IF n' # 0 /\ t' = 0 THEN PlayToneEx("noise", 500 + 300 * n', 200, 80 + 40 * n', 60) ELSE <<>>
AlwaysAStroke == n \in 0..3
Window == [title |-> "Three in a row", width |-> 640, height |-> 360, tps |-> 60]
====
