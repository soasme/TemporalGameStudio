------------------------------- MODULE Board --------------------------------
(* Three in a row, against a player who puts a stone anywhere. Move with   *)
(* the arrows and put a stone with space. Then make it play well.          *)
EXTENDS Studio, Grid

VARIABLES stones,    \* what is on each cell: "" nothing, "X" yours, "O" theirs
          hand       \* the cell that you point at
vars == <<stones, hand>>

Board  == Cells(3, 3)
Lines  == {{<<1, i>>, <<2, i>>, <<3, i>>} : i \in 1..3} \cup {{<<i, 1>>, <<i, 2>>, <<i, 3>>} : i \in 1..3}
          \cup {{<<1, 1>>, <<2, 2>>, <<3, 3>>}, {<<3, 1>>, <<2, 2>>, <<1, 3>>}}
Has(s, who) == \E l \in Lines : \A c \in l : s[c] = who
Free(s)     == {c \in Board : s[c] = ""}
Won    == Has(stones, "X")
Lost   == Has(stones, "O")
Over   == Won \/ Lost \/ Free(stones) = {}
Window == [title |-> "Board", width |-> 300, height |-> 350, tps |-> 30]

Empty == [c \in Board |-> ""]
Init  == stones = Empty /\ hand = <<2, 2>>

Answer(s) == IF Has(s, "X") \/ Free(s) = {} THEN {s} ELSE {[s EXCEPT ![c] = "O"] : c \in Free(s)}

Next ==
    \E taps \in KeysPressed(DOMAIN Toward \cup {"space"}) :
        IF "space" \in taps
        THEN /\ UNCHANGED hand
             /\ IF Over THEN stones' = Empty
                ELSE stones[hand] = "" /\ stones' \in Answer([stones EXCEPT ![hand] = "X"])
        ELSE /\ \E k \in taps : hand' = <<Clamp(hand[1] + Toward[k][1], 1, 3), Clamp(hand[2] + Toward[k][2], 1, 3)>>
             /\ UNCHANGED stones

Stone(c) ==
    LET x == c[1] * 100 - 50  y == c[2] * 100 - 50
    IN  IF stones[c] = "X" THEN << DrawLineEx(<<x - 28, y - 28>>, <<x + 28, y + 28>>, 10, BLUE), DrawLineEx(<<x + 28, y - 28>>, <<x - 28, y + 28>>, 10, BLUE) >>
        ELSE IF stones[c] = "O" THEN DrawRing(<<x, y>>, 22, 33, 0, 360, 32, RED) ELSE <<>>
Draw == <<
    ClearBackground(RAYWHITE),
    Smooth("hand", 60, DrawRectangleRec(CellRec(hand, 100), <<255, 235, 150>>)),
    {<<DrawRectangle(i * 100 - 2, 0, 4, 300, GRAY), DrawRectangle(0, i * 100 - 2, 300, 4, GRAY)>> : i \in 1..2},
    {Stone(c) : c \in Board},
    DrawTextCentered(IF Won THEN "you win" ELSE IF Lost THEN "you lose" ELSE IF Over THEN "nobody wins" ELSE "arrows and space", 150, 315, 20, DARKGRAY)
  >>
Sound == IF stones' # stones THEN PlayTone(IF Over' THEN 660 ELSE 220, 90) ELSE <<>>

InTurn     == LET n(who) == Cardinality({c \in Board : stones[c] = who}) IN n("X") - n("O") \in {0, 1}
OneWinner  == ~(Won /\ Lost)
=============================================================================
