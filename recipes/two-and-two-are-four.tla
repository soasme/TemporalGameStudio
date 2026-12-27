---- MODULE TwoAndTwoAreFour ----
EXTENDS Kit

Window == [title |-> "Two and two are four", width |-> 640, height |-> 360, tps |-> 20]
VARIABLE board      \* rows of numbers, 0 is empty
RECURSIVE Join(_)
Join(s) == IF Len(s) < 2 THEN s ELSE IF s[1] = s[2] THEN <<2 * s[1]>> \o Join(SubSeq(s, 3, Len(s))) ELSE <<s[1]>> \o Join(Tail(s))
Push(row) == LET j == Join(SelectSeq(row, LAMBDA v : v > 0)) IN [i \in 1..4 |-> IF i <= Len(j) THEN j[i] ELSE 0]
Turned(b) == [y \in 1..4 |-> [x \in 1..4 |-> b[x][y]]]
Back(b) == [y \in 1..4 |-> [x \in 1..4 |-> b[y][5 - x]]]
Left(b) == [y \in 1..4 |-> Push(b[y])]
Go(b, k) == CASE k = "left" -> Left(b) [] k = "right" -> Back(Left(Back(b))) [] k = "up" -> Turned(Left(Turned(b))) [] OTHER -> Turned(Back(Left(Back(Turned(b)))))
Empty(b) == {c \in Cells(4, 4) : b[c[2]][c[1]] = 0}
Init == board = <<<<0, 2, 0, 0>>, <<0, 0, 0, 0>>, <<0, 0, 2, 0>>, <<0, 0, 0, 0>>>>
Next == \E taps \in KeysPressed(DOMAIN Toward) : \E k \in taps : LET b == Go(board, k) IN b # board /\ \E c \in Empty(b), v \in {2, 2, 4} : board' = [b EXCEPT ![c[2]][c[1]] = v]
Color(v) == IF v = 0 THEN <<70, 74, 120>> ELSE IF v = 2 THEN BEIGE ELSE IF v = 4 THEN GOLD ELSE IF v = 8 THEN ORANGE ELSE IF v < 64 THEN RED ELSE IF v < 256 THEN MAROON ELSE PURPLE
Draw == <<Room, {LET v == board[c[2]][c[1]] IN <<DrawRectangleRounded(Rectangle(100 + 84 * c[1], 76 * c[2] - 34, 78, 70), 16, 6, Color(v)), IF v = 0 THEN <<>> ELSE DrawTextCentered(v, 139 + 84 * c[1], 76 * c[2] - 14, 30, IF v < 8 THEN BLACK ELSE WHITE)>> : c \in Cells(4, 4)}, Say("arrows")>>
AlwaysSomething == Cardinality(Empty(board)) < 16
====
