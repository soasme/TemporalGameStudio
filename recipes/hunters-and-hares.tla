---- MODULE HuntersAndHares ----
EXTENDS Kit

Window == [title |-> "Hunters and hares", width |-> 640, height |-> 360, tps |-> 8]
VARIABLES hares, foxes, t, past
W == 30
H == 15
Init == hares = {c \in Cells(W, H) : Scatter(c[1] * 5 + c[2] * 23) < 25} /\ foxes = {[at |-> <<5 * i, 3 * i - 1>>, fed |-> 12] : i \in 1..5} /\ t = 0 /\ past = <<>>
Step(c, n) == LET k == <<"left", "right", "up", "down">>[1 + (Scatter(c[1] * 3 + c[2] * 7 + n) % 4)] IN <<Clamp(c[1] + Toward[k][1], 1, W), Clamp(c[2] + Toward[k][2], 1, H)>>
Next ==
    LET near(f) == Beside(f.at) \cap hares
        moved == {LET n == near(f) IN IF n # {} THEN [at |-> CHOOSE c \in n : TRUE, fed |-> f.fed + 5] ELSE [at |-> Step(f.at, t), fed |-> f.fed - 1] : f \in foxes}
        eaten == {f.at : f \in moved}
        born == {[at |-> Step(f.at, t + 3), fed |-> 8] : f \in {f \in moved : f.fed > 24}}
        grown == {Step(c, t + 5) : c \in {c \in hares : Scatter(c[1] * 11 + c[2] + t) < 22}}
    IN  IF hares = {} \/ foxes = {} THEN (hares' = {c \in Cells(W, H) : Scatter(c[1] * 5 + c[2] * 23 + t) < 25} /\ foxes' = {[at |-> <<5 * i, 3 * i - 1>>, fed |-> 12] : i \in 1..5} /\ t' = (t + 1) % 97 /\ past' = <<>>)
        ELSE hares' = (hares \cup grown) \ eaten /\ foxes' = {[f EXCEPT !.fed = IF @ > 24 THEN 10 ELSE @] : f \in {f \in moved : f.fed > 0}} \cup born /\ t' = (t + 1) % 997 /\ past' = Append(IF Len(past) > 120 THEN Tail(past) ELSE past, <<Cardinality(hares), Cardinality(foxes)>>)
Draw == <<ClearBackground(<<112, 176, 120>>), {DrawCircle(c[1] * 21 - 6, c[2] * 20, 6, WHITE) : c \in hares}, {DrawCircle(f.at[1] * 21 - 6, f.at[2] * 20, 8, ORANGE) : f \in foxes}, DrawRectangle(0, 310, 640, 50, <<28, 30, 52>>), [i \in DOMAIN past |-> <<DrawRectangle(5 * i, 356 - past[i][1] \div 6, 4, 2, WHITE), DrawRectangle(5 * i, 356 - past[i][2], 4, 2, ORANGE)>>]>>
====
