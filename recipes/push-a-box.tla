---- MODULE PushABox ----
EXTENDS Kit

Window == [title |-> "Push a box", width |-> 640, height |-> 360, tps |-> 20]
Map == <<"################", "#......#.......#", "#..............#", "#......##......#", "#..............#", "#.......#......#", "#..............#", "################">>
Open == CellsWith(Map, {"."})
VARIABLES me, boxes
Init == me = <<4, 5>> /\ boxes = {<<6, 5>>, <<7, 5>>, <<10, 3>>, <<11, 6>>}
Next == \E taps \in KeysPressed(DOMAIN Toward) : \E k \in taps :
    LET Plus(c) == <<c[1] + Toward[k][1], c[2] + Toward[k][2]>>  to == Plus(me)
    IN  /\ to \in Open
        /\ \/ to \notin boxes /\ boxes' = boxes
           \/ to \in boxes /\ Plus(to) \in Open \ boxes /\ boxes' = (boxes \ {to}) \cup {Plus(to)}
        /\ me' = to
Draw == <<ClearBackground(<<28, 30, 52>>), {DrawRectangle(c[1] * 40 - 40, c[2] * 40 - 8, 39, 39, <<60, 64, 104>>) : c \in Open}, {DrawThing("crate", c[1] * 40 - 21, c[2] * 40 + 11, 3) : c \in boxes}, Smooth("me", 80, DrawHero(me[1] * 40 - 21, me[2] * 40 + 29, 1, "stand")), Say("arrows")>>
AlwaysFourBoxes == Cardinality(boxes) = 4 /\ boxes \subseteq Open /\ me \notin boxes
====
