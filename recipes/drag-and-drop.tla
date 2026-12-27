---- MODULE DragAndDrop ----
EXTENDS Kit

Homes == {<<120, 260>>, <<320, 260>>, <<520, 260>>}
Names == <<"gem", "potion", "star">>
VARIABLES at, hand, by
Init == at = <<<<120, 120>>, <<320, 120>>, <<520, 120>>>> /\ hand = 0 /\ by = <<0, 0>>
Next == \E keys \in KeysDown({"mouse_left"}), m \in MousePosition(640, 360) :
    LET down == "mouse_left" \in keys
        over == {i \in 1..3 : Distance(at[i], m) < 34}
        take == IF hand = 0 /\ down /\ over # {} THEN CHOOSE i \in over : TRUE ELSE hand
        fits == IF take = 0 THEN {} ELSE {h \in Homes : Distance(h, at[take]) < 70 /\ h \notin {at[j] : j \in 1..3 \ {take}}}
    IN  /\ hand' = (IF down THEN take ELSE 0) /\ by' = (IF hand = 0 /\ take # 0 THEN <<at[take][1] - m[1], at[take][2] - m[2]>> ELSE by)
        /\ at' = IF take = 0 THEN at ELSE [at EXCEPT ![take] = IF down THEN <<m[1] + by'[1], m[2] + by'[2]>> ELSE IF fits # {} THEN CHOOSE h \in fits : TRUE ELSE @]
Draw == <<Room, {DrawRectangleLines(h[1] - 40, h[2] - 40, 80, 80, IF hand # 0 /\ Distance(h, at[hand]) < 70 THEN GOLD ELSE GRAY) : h \in Homes}, [i \in 1..3 |-> DrawThing(Names[i], at[i][1], at[i][2], IF hand = i THEN 7 ELSE 6)], Say("drag them into the boxes")>>
Window == [title |-> "Drag and drop", width |-> 640, height |-> 360, tps |-> 60]
====
