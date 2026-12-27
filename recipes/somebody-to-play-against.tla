---- MODULE SomebodyToPlayAgainst ----
EXTENDS Kit

Window == [title |-> "Somebody to play against", width |-> 640, height |-> 360, tps |-> 20]
Lines == {{1, 2, 3}, {4, 5, 6}, {7, 8, 9}, {1, 4, 7}, {2, 5, 8}, {3, 6, 9}, {1, 5, 9}, {3, 5, 7}}
Has(s) == \E l \in Lines : l \subseteq s
VARIABLES mine, his, wait, at
RECURSIVE Value(_, _)
\* How good it is for whoever has `me` and is to move: 1 wins, 0 is even, -1 loses.
Value(me, you) ==
    LET free == TLCEval(1..9 \ (me \cup you))  wins == TLCEval({c \in free : Has(me \cup {c})})  musts == TLCEval({c \in free : Has(you \cup {c})}) IN
    IF free = {} THEN 0 ELSE IF wins # {} THEN 1
    ELSE LET vs == TLCEval({-Value(you, TLCEval(me \cup {c})) : c \in IF musts = {} THEN free ELSE {CHOOSE c \in musts : TRUE}}) IN CHOOSE v \in vs : \A u \in vs : u <= v
Best ==
    LET free == 1..9 \ (mine \cup his)  wins == {c \in free : Has(his \cup {c})}  musts == {c \in free : Has(mine \cup {c})} IN
    IF wins # {} THEN wins ELSE IF musts # {} THEN musts ELSE IF Cardinality(free) = 8 THEN (IF 5 \in free THEN {5} ELSE {1, 3, 7, 9})
    ELSE LET worth == TLCEval([c \in free |-> Value(mine, his \cup {c})]) IN {c \in free : \A d \in free : worth[c] <= worth[d]}
Over == Has(mine) \/ Has(his) \/ mine \cup his = 1..9
Init == mine = {} /\ his = {} /\ wait = 0 /\ at = 5
Next == \E taps \in KeysPressed({"left", "right", "up", "down", "space"}) :
    IF wait > 1 THEN wait' = wait - 1 /\ UNCHANGED <<mine, his, at>>
    ELSE IF wait = 1 THEN wait' = 0 /\ UNCHANGED <<mine, at>> /\ \E b \in Best : his' = his \cup {b}
    ELSE IF "space" \notin taps THEN at' = 1 + Clamp(((at - 1) % 3) + Axis(taps, "left", "right"), 0, 2) + 3 * Clamp(((at - 1) \div 3) + Axis(taps, "up", "down"), 0, 2) /\ UNCHANGED <<mine, his, wait>>
    ELSE IF Over THEN mine' = {} /\ his' = {} /\ UNCHANGED <<wait, at>>
    ELSE IF at \in mine \cup his THEN UNCHANGED <<mine, his, wait, at>>
    ELSE mine' = mine \cup {at} /\ UNCHANGED <<his, at>> /\ wait' = IF Has(mine') \/ mine' \cup his = 1..9 THEN 0 ELSE 8
Draw == <<Room, {LET x == 220 + 100 * ((c - 1) % 3)  y == 95 + 100 * ((c - 1) \div 3) IN <<DrawRectangleRounded(Rectangle(x - 46, y - 46, 92, 92), 16, 6, IF c = at THEN <<120, 126, 190>> ELSE <<80, 84, 130>>), IF c \in mine THEN DrawThing("star", x, y, 8) ELSE IF c \in his THEN DrawThing("skull", x, y, 8) ELSE <<>>>> : c \in 1..9}, Say(IF Has(his) THEN "he has it. space" ELSE IF Over THEN "nobody. space" ELSE "arrows, and space. can you win?")>>
AlwaysTheEqual == ~Has(mine)
====
