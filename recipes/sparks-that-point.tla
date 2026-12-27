---- MODULE SparksThatPoint ----
EXTENDS Kit

VARIABLE bits
Init == bits = <<>>
Next == \E taps \in KeysPressed({"space"}) :
    LET old == [i \in DOMAIN bits |-> [bits[i] EXCEPT !.x = @ + bits[i].dx, !.y = IF @ + bits[i].dy > 2950 THEN 2950 ELSE @ + bits[i].dy, !.dx = (@ * 92) \div 100, !.dy = IF bits[i].y + @ > 2950 THEN -(@ \div 2) ELSE @ + 4, !.t = @ - 1]]
        new == [i \in 1..14 |-> [x |-> 2600, y |-> 2300, dx |-> 60 + 2 * Scatter(i * 3), dy |-> 60 - 2 * Scatter(i * 7), t |-> 30 + Scatter(i) \div 3]]
    IN  bits' = SelectSeq(old, LAMBDA b : b.t > 0) \o (IF "space" \in taps THEN new ELSE <<>>)
Draw == <<Room, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawThing("shield", 250, 240, 6), [i \in DOMAIN bits |-> DrawCircle(bits[i].x \div 10, bits[i].y \div 10, Max(1, bits[i].t \div 9), IF bits[i].t > 20 THEN YELLOW ELSE ORANGE)], Say("space strikes from the left")>>
Window == [title |-> "Sparks that point", width |-> 640, height |-> 360, tps |-> 60]
====
