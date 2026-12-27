---- MODULE BeltsAndBoxes ----
EXTENDS Kit

Window == [title |-> "Belts and boxes", width |-> 640, height |-> 360, tps |-> 6]
Belt == <<<<2, 3>>, <<3, 3>>, <<4, 3>>, <<5, 3>>, <<6, 3>>, <<7, 3>>, <<7, 4>>, <<7, 5>>, <<7, 6>>, <<8, 6>>, <<9, 6>>, <<10, 6>>, <<11, 6>>, <<12, 6>>, <<13, 6>>, <<14, 6>>>>
VARIABLES has, next, sent, shut
Init == has = [i \in DOMAIN Belt |-> 0] /\ next = 1 /\ sent = 0 /\ shut = FALSE
Next == \E taps \in KeysPressed({"space"}) :
    LET last == Len(Belt)  RECURSIVE Free(_)  Free(i) == IF i > last THEN ~shut ELSE has[i] = 0 \/ Free(i + 1)
        make == Free(1) /\ next % 2 = 1
    IN  /\ shut' = (IF "space" \in taps THEN ~shut ELSE shut) /\ next' = (next + 1) % 1000 /\ sent' = (IF has[last] # 0 /\ ~shut THEN (sent + 1) % 1000 ELSE sent)
        /\ has' = [i \in DOMAIN Belt |-> IF ~Free(i) THEN has[i] ELSE IF i = 1 THEN (IF make THEN next ELSE 0) ELSE has[i - 1]]
Draw == <<Room, [i \in DOMAIN Belt |-> <<DrawRectangleRec(CellRec(Belt[i], 40), DARKGRAY), DrawRectangleLines(Belt[i][1] * 40 - 40, Belt[i][2] * 40 - 40, 40, 40, BLACK)>>], [i \in DOMAIN Belt |-> IF has[i] = 0 THEN <<>> ELSE Smooth(<<"box", has[i]>>, 160, DrawThing("crate", Belt[i][1] * 40 - 20, Belt[i][2] * 40 - 20, 3))], DrawRectangle(560, 192, 60, 56, IF shut THEN RED ELSE LIME), DrawTextCentered(sent, 590, 206, 30, BLACK), Say("space shuts the door at the end")>>
AlwaysApart == \A i, j \in DOMAIN has : i # j /\ has[i] # 0 => has[i] # has[j]
====
