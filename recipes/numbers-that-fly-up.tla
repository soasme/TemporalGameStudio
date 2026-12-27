---- MODULE NumbersThatFlyUp ----
EXTENDS Kit

VARIABLES notes, n
Init == notes = <<>> /\ n = 0
Next == \E taps \in KeysPressed({"space"}), d \in {3, 5, 7, 24} :
    LET old == SelectSeq([i \in DOMAIN notes |-> [notes[i] EXCEPT !.t = @ + 1]], LAMBDA a : a.t < 45)
    IN  IF "space" \in taps THEN notes' = Append(old, [x |-> 300 + Scatter(n) \div 2, d |-> d, t |-> 0]) /\ n' = (n + 1) % 100 ELSE notes' = old /\ UNCHANGED n
Draw == <<Room, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawThing("brute", 320, 262, 6), [i \in DOMAIN notes |-> DrawTextCentered(notes[i].d, notes[i].x, EaseOut(210, 120, notes[i].t, 45), IF notes[i].d > 10 THEN 50 ELSE 20, IF notes[i].d > 10 THEN GOLD ELSE WHITE)], Say("space. one in four is a lucky one")>>
Window == [title |-> "Numbers that fly up", width |-> 640, height |-> 360, tps |-> 60]
====
