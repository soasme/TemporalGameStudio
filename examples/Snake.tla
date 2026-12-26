------------------------------- MODULE Snake --------------------------------
EXTENDS Studio

CONSTANTS Cols, Rows

VARIABLES snake,   \* a sequence of cells, head first
          dir,     \* the way it is going
          food,    \* a cell
          phase    \* "play", "dead" or "won"
vars == <<snake, dir, food, phase>>

Px     == 24
Window == [title |-> "Snake", width |-> Cols * Px, height |-> (Rows + 1) * Px, tps |-> 9]

Cells  == (1..Cols) \X (1..Rows)
Delta  == [left |-> <<-1, 0>>, right |-> <<1, 0>>, up |-> <<0, -1>>, down |-> <<0, 1>>]
Arrows == DOMAIN Delta

Init ==
    /\ snake = <<<<2, 1>>, <<1, 1>>>>
    /\ dir = "right"
    /\ food \in Cells \ Range(snake)
    /\ phase = "play"

-----------------------------------------------------------------------------
Ahead(d) == <<snake[1][1] + Delta[d][1], snake[1][2] + Delta[d][2]>>

\* The directions these keys can mean. A snake cannot turn back into its own neck.
Meant(keys) ==
    LET ok == {d \in keys : Ahead(d) # snake[2]}
    IN  IF ok = {} THEN {dir} ELSE ok

Move(d) ==
    LET cell  == Ahead(d)
        eats  == cell = food
        body  == IF eats THEN snake ELSE SubSeq(snake, 1, Len(snake) - 1)
        grown == <<cell>> \o body
        free  == Cells \ Range(grown)
    IN  /\ phase = "play"
        /\ dir' = d
        /\ IF cell \notin Cells \/ cell \in Range(body)
           THEN phase' = "dead" /\ UNCHANGED <<snake, food>>
           ELSE /\ snake' = grown
                /\ IF ~eats THEN UNCHANGED <<food, phase>>
                   ELSE IF free = {} THEN phase' = "won" /\ UNCHANGED food
                   ELSE food' \in free /\ UNCHANGED phase

Restart ==
    /\ phase # "play"
    /\ snake' = <<<<2, 1>>, <<1, 1>>>>
    /\ dir' = "right"
    /\ food' \in Cells \ Range(snake')
    /\ phase' = "play"

Next ==
    \/ \E keys \in Held(Arrows) : \E d \in Meant(keys) : Move(d)
    \/ \E taps \in Tapped({"space"}) : "space" \in taps /\ Restart

Spec == Init /\ [][Next]_vars

-----------------------------------------------------------------------------
X(cell) == (cell[1] - 1) * Px
Y(cell) == cell[2] * Px

Draw == <<
    Clear(<<24, 28, 24>>),
    Rect(0, 0, Cols * Px, Px, <<38, 46, 38>>),
    Text("length " \o ToString(Len(snake)), 6, 3, 20, "lightgray"),
    Circle(X(food) + Px \div 2, Y(food) + Px \div 2, Px \div 2 - 4, "red"),
    [i \in DOMAIN snake |->
        Pill(X(snake[i]) + 1, Y(snake[i]) + 1, Px - 2, Px - 2, 40,
             IF phase = "dead" THEN "gray" ELSE IF i = 1 THEN "lime" ELSE "darkgreen")],
    IF phase = "play" THEN <<>>
    ELSE Label(IF phase = "won" THEN "perfect! space to restart" ELSE "space to try again",
               (Cols * Px) \div 2, (Rows * Px) \div 2, 20, "raywhite")
  >>

Sound ==
    IF phase = "play" /\ phase' = "dead" THEN Beep(120, 400)
    ELSE IF Len(snake') > Len(snake) THEN Beep(660, 80)
    ELSE <<>>

-----------------------------------------------------------------------------
OnBoard       == Range(snake) \subseteq Cells
NeverOverlaps == Cardinality(Range(snake)) = Len(snake)
FoodIsVisible == phase = "play" => food \in Cells \ Range(snake)
Unbroken      == \A i \in 1..(Len(snake) - 1) :
                    Abs(snake[i][1] - snake[i+1][1]) + Abs(snake[i][2] - snake[i+1][2]) = 1

\* Not an invariant! Ask the model checker and the counterexample is a perfect game.
Imperfect == phase # "won"
=============================================================================
