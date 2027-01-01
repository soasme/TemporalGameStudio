------------------------------- MODULE Snake --------------------------------
EXTENDS Studio

CONSTANTS Cols, Rows

VARIABLES snake,   \* a sequence of cells, head first
          dir,     \* the way it is going
          food,    \* a cell
          phase,   \* "play", "dead" or "won"
          best     \* the longest it has ever been
vars == <<snake, dir, food, phase, best>>
Kept == {"best"}   \* from one time you play to the next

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
    /\ best = 2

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
        /\ best' = IF eats THEN Max(best, Len(grown)) ELSE best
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
    /\ UNCHANGED best

Next ==
    \/ \E keys \in KeysDown(Arrows) : \E d \in Meant(keys) : Move(d)
    \/ \E taps \in KeysPressed({"space"}) : "space" \in taps /\ Restart

Spec == Init /\ [][Next]_vars

-----------------------------------------------------------------------------
X(cell) == (cell[1] - 1) * Px
Y(cell) == cell[2] * Px

Draw == <<
    ClearBackground(<<24, 28, 24>>),
    DrawRectangle(0, 0, Cols * Px, Px, <<38, 46, 38>>),
    DrawText("length " \o ToString(Len(snake)), 6, 3, 20, LIGHTGRAY),
    DrawText("best " \o ToString(best), Cols * Px - 90, 3, 20, GRAY),
    DrawCircle(X(food) + Px \div 2, Y(food) + Px \div 2, Px \div 2 - 4, RED),
    [i \in DOMAIN snake |-> Smooth(i, 110,      \* glide from cell to cell
        DrawRectangleRounded(Rectangle(X(snake[i]) + 1, Y(snake[i]) + 1, Px - 2, Px - 2), 40, 8,
            IF phase = "dead" THEN GRAY ELSE IF i = 1 THEN LIME ELSE DARKGREEN))],
    IF phase = "play" THEN <<>>
    ELSE DrawTextCentered(
        IF phase = "won" THEN "perfect! space to restart" ELSE "space to try again",
        (Cols * Px) \div 2, (Rows * Px) \div 2, 20, RAYWHITE)
  >>

Sound ==
    IF phase = "play" /\ phase' = "dead" THEN PlayTone(120, 400)
    ELSE IF Len(snake') > Len(snake) THEN PlayTone(660, 80)
    ELSE <<>>

Effects ==
    IF phase = "play" /\ phase' = "dead" THEN Shake(6, 300)
    ELSE IF Len(snake') > Len(snake) THEN Burst(<<X(food) + Px \div 2, Y(food) + Px \div 2>>, 16, RED, 120, 400)
    ELSE <<>>

-----------------------------------------------------------------------------
OnBoard       == Range(snake) \subseteq Cells
NeverOverlaps == Cardinality(Range(snake)) = Len(snake)
FoodIsVisible == phase = "play" => food \in Cells \ Range(snake)
Unbroken      == \A i \in 1..(Len(snake) - 1) :
                    Abs(snake[i][1] - snake[i+1][1]) + Abs(snake[i][2] - snake[i+1][2]) = 1

BestIsBest    == Len(snake) <= best

\* The checker need not tell apart games that differ only in what was best before.
Position == <<snake, dir, food, phase>>

\* A perfect game: tgstudio solve --cfg Snake.win.cfg --replay Snake.tla
Won == phase = "won"
=============================================================================
