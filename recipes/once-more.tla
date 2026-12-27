---- MODULE OnceMore ----
EXTENDS Kit

Window == [title |-> "Once more?", width |-> 640, height |-> 360, tps |-> 20]
VARIABLES pot, safe, last, turn
Init == pot = 0 /\ safe = 0 /\ last = 6 /\ turn = 0
Next == \E taps \in KeysPressed({"space", "x"}), d \in 1..6 :
    IF turn = 10 THEN (IF "space" \in taps THEN pot' = 0 /\ safe' = 0 /\ turn' = 0 /\ last' = 6 ELSE UNCHANGED <<pot, safe, last, turn>>)
    ELSE IF "x" \in taps /\ pot > 0 THEN safe' = safe + pot /\ pot' = 0 /\ turn' = turn + 1 /\ UNCHANGED last
    ELSE IF "space" \in taps THEN last' = d /\ pot' = (IF d = 1 THEN 0 ELSE pot + d) /\ turn' = (IF d = 1 THEN turn + 1 ELSE turn) /\ UNCHANGED safe ELSE UNCHANGED <<pot, safe, last, turn>>
Draw == <<ClearBackground(IF last = 1 /\ pot = 0 THEN <<90, 30, 40>> ELSE <<30, 70, 60>>), DrawRectangleRounded(Rectangle(270, 100, 100, 100), 20, 6, RAYWHITE), DrawTextCentered(last, 320, 120, 60, IF last = 1 THEN RED ELSE BLACK), DrawTextCentered(pot, 320, 220, 30 + Min(40, pot), GOLD), DrawText(<<"safe:", safe>>, 40, 320, 20, WHITE), DrawText(<<"turn", turn, "of 10">>, 480, 320, 20, WHITE), Say(IF turn = 10 THEN "the end. space" ELSE "space: once more. x: take it. a one takes all")>>
Effects == IF pot > 0 /\ pot' = 0 /\ safe' = safe THEN Shake(10, 300) ELSE <<>>
====
