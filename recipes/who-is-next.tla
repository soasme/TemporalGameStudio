---- MODULE WhoIsNext ----
EXTENDS Kit

Window == [title |-> "Who is next?", width |-> 640, height |-> 360, tps |-> 20]
Who == <<[name |-> "bird", wait |-> 3], [name |-> "slime", wait |-> 5], [name |-> "brute", wait |-> 8]>>
VARIABLE when
Init == when = <<3, 5, 8>>
First(w) == CHOOSE i \in DOMAIN w : \A j \in DOMAIN w : w[i] < w[j] \/ (w[i] = w[j] /\ i <= j)
After(w) == LET i == First(w) IN [j \in DOMAIN w |-> (IF j = i THEN w[j] + Who[j].wait ELSE w[j]) - w[i]]
RECURSIVE Row(_, _)
Row(w, n) == IF n = 0 THEN <<>> ELSE <<First(w)>> \o Row(After(w), n - 1)
Next == \E taps \in KeysPressed({"space", "x"}) :
    when' = IF "space" \in taps THEN After(when) ELSE IF "x" \in taps THEN [when EXCEPT ![First(when)] = @ + 6] ELSE when
Draw == <<Room, LET r == Row(when, 9) IN [i \in DOMAIN r |-> <<DrawRectangleRounded(Rectangle(20 + 68 * (i - 1), 60, 60, 60), 20, 6, IF i = 1 THEN GOLD ELSE <<80, 84, 130>>), DrawThing(Who[r[i]].name, 50 + 68 * (i - 1), 90, 3)>>], [i \in DOMAIN Who |-> DrawThing(Who[i].name, 160 * i, IF i = First(when) THEN 220 ELSE 250, 7)], Say("space: do it. x: wait, and come later")>>
====
