---- MODULE MakeOneFromTwo ----
EXTENDS Kit

Can == << [name |-> "torch", of |-> <<1, 0, 1>>], [name |-> "sword", of |-> <<1, 2, 0>>], [name |-> "bomb", of |-> <<0, 1, 3>>] >>      \* wood, iron, coal
VARIABLES has, made
Init == has = <<2, 2, 2>> /\ made = <<>>
Next == \E taps \in KeysPressed({"1", "2", "3", "space"}), i \in 1..3 :
    LET n == IF "1" \in taps THEN 1 ELSE IF "2" \in taps THEN 2 ELSE IF "3" \in taps THEN 3 ELSE 0
        can == n > 0 /\ \A k \in 1..3 : has[k] >= Can[n].of[k]
    IN  IF can THEN has' = [k \in 1..3 |-> has[k] - Can[n].of[k]] /\ made' = Append(IF Len(made) > 7 THEN Tail(made) ELSE made, Can[n].name)
        ELSE has' = (IF "space" \in taps THEN [has EXCEPT ![i] = Min(9, @ + 1)] ELSE has) /\ UNCHANGED made
Draw == <<Room, [i \in 1..3 |-> <<DrawThing(<<"tree", "sword", "bomb">>[i], 90 + 90 * i, 70, 3), DrawText(has[i], 84 + 90 * i, 90, 20, WHITE)>>], [n \in 1..3 |-> LET ok == \A k \in 1..3 : has[k] >= Can[n].of[k] IN <<DrawText(n, 130 + 150 * (n - 1), 200, 20, GRAY), IF ok THEN DrawThing(Can[n].name, 180 + 150 * (n - 1), 190, 7) ELSE DrawShape(Can[n].name, 180 + 150 * (n - 1), 190, 7, <<70, 74, 110>>), DrawTextCentered(Can[n].of, 180 + 150 * (n - 1), 236, 20, IF ok THEN LIME ELSE RED)>>],
          [i \in DOMAIN made |-> DrawThing(made[i], 40 + 60 * (i - 1), 320, 4)], Say("space finds something. 1, 2, 3 make")>>
AlwaysEnough == \A k \in 1..3 : has[k] >= 0
Window == [title |-> "Make one from two", width |-> 640, height |-> 360, tps |-> 60]
====
