---- MODULE BronzeSilverGold ----
EXTENDS Kit

Marks == <<240, 150, 95>>
VARIABLES x, t, last
Init == x = 40 /\ t = 0 /\ last = 0
Next == \E keys \in KeysDown({"right"}), taps \in KeysPressed({"space"}) :
    LET to == x + 4 * One("right" \in keys) + 24 * One("space" \in taps) IN IF to >= 600 THEN x' = 40 /\ t' = 0 /\ last' = t ELSE x' = to /\ t' = (IF x = 40 /\ to = 40 THEN 0 ELSE t + 1) /\ UNCHANGED last
Medal(n) == IF n = 0 THEN 0 ELSE Cardinality({i \in DOMAIN Marks : n <= Marks[i]})
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawThing("flag", 610, 250, 10), DrawHero(x, 300, 1, IF (x \div 14) % 2 = 0 THEN "run1" ELSE "run2"), DrawText(t, 300, 60, 40, WHITE),
          [i \in 1..3 |-> <<DrawCircle(220 + 100 * (i - 1), 160, 26, IF Medal(last) >= i THEN <<<<190, 120, 60>>, <<200, 206, 216>>, GOLD>>[i] ELSE <<0, 0, 0, 50>>), DrawTextCentered(Marks[i], 220 + 100 * (i - 1), 194, 20, WHITE)>>], Say("run with right, and leap with space. last: " \o ToString(last))>>
Window == [title |-> "Bronze, silver, gold", width |-> 640, height |-> 360, tps |-> 60]
====
