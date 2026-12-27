---- MODULE AHandfulOfDice ----
EXTENDS Kit

Window == [title |-> "A handful of dice", width |-> 640, height |-> 360, tps |-> 20]
VARIABLES dice, kept, throws
Init == dice = <<1, 2, 3, 4, 5>> /\ kept = {} /\ throws = 0
Next == \E taps \in KeysPressed({"space", "1", "2", "3", "4", "5"}), a, b, c, d, e \in 1..6 :
    LET new == <<a, b, c, d, e>>  marks == {i \in 1..5 : ToString(i) \in taps}
    IN  IF "space" \in taps THEN (IF throws = 3 THEN throws' = 0 /\ kept' = {} /\ UNCHANGED dice ELSE throws' = throws + 1 /\ dice' = [i \in 1..5 |-> IF i \in kept THEN dice[i] ELSE new[i]] /\ UNCHANGED kept)
        ELSE kept' = (IF throws = 0 THEN {} ELSE (kept \ marks) \cup (marks \ kept)) /\ UNCHANGED <<dice, throws>>
Pips == <<{5}, {1, 9}, {1, 5, 9}, {1, 3, 7, 9}, {1, 3, 5, 7, 9}, {1, 3, 4, 6, 7, 9}>>
Count(v) == Cardinality({i \in 1..5 : dice[i] = v})
Draw == <<ClearBackground(DARKGREEN), [i \in 1..5 |-> LET x == 60 + 110 * (i - 1)  y == IF i \in kept THEN 190 ELSE 110 IN Smooth(<<"die", i>>, 120, <<DrawRectangleRounded(Rectangle(x, y, 80, 80), 20, 6, IF i \in kept THEN GOLD ELSE RAYWHITE), {DrawCircle(x + 18 + 22 * ((p - 1) % 3), y + 18 + 22 * ((p - 1) \div 3), 7, BLACK) : p \in Pips[dice[i]]}>>)],
          DrawTextCentered(IF throws = 0 THEN "" ELSE IF \E v \in 1..6 : Count(v) = 5 THEN "FIVE!" ELSE IF \E v \in 1..6 : Count(v) = 4 THEN "four alike" ELSE IF \E v, w \in 1..6 : Count(v) = 3 /\ Count(w) = 2 THEN "a full house" ELSE IF \E v \in 1..6 : Count(v) = 3 THEN "three alike" ELSE "", 320, 300, 30, WHITE), Say(IF throws = 3 THEN "space: begin again" ELSE "space throws, 1 to 5 keep")>>
Small == throws < 2
====
