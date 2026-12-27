---- MODULE TakeItBack ----
EXTENDS Kit

VARIABLES board, past
Init == board = <<<<3, 2, 1>>, <<>>, <<>>>> /\ past = <<>>
Held == {<<a, b>> \in (1..3) \X (1..3) : a # b}
Keys == [q |-> <<1, 2>>, w |-> <<1, 3>>, a |-> <<2, 1>>, s |-> <<2, 3>>, z |-> <<3, 1>>, x |-> <<3, 2>>]
Can(m) == board[m[1]] # <<>> /\ (board[m[2]] = <<>> \/ board[m[2]][Len(board[m[2]])] > board[m[1]][Len(board[m[1]])])
Next == \E taps \in KeysPressed(DOMAIN Keys \cup {"space"}) :
    IF "space" \in taps /\ past # <<>> THEN board' = past[Len(past)] /\ past' = SubSeq(past, 1, Len(past) - 1)
    ELSE LET ways == {k \in taps \ {"space"} : Can(Keys[k])} IN IF ways = {} THEN UNCHANGED <<board, past>>
         ELSE LET m == Keys[CHOOSE k \in ways : TRUE]  top == board[m[1]][Len(board[m[1]])] IN
              past' = Append(past, board) /\ board' = [board EXCEPT ![m[1]] = SubSeq(@, 1, Len(@) - 1), ![m[2]] = Append(@, top)]
Won == Len(board[3]) = 3
Draw == <<Room, {<<DrawRectangle(120 + 200 * (p - 1) - 4, 120, 8, 160, BROWN), [i \in DOMAIN board[p] |-> DrawRectangleRounded(Rectangle(120 + 200 * (p - 1) - 24 * board[p][i], 280 - 30 * i, 48 * board[p][i], 28), 50, 6, <<RED, GOLD, LIME>>[board[p][i]])]>> : p \in 1..3}, DrawRectangle(20, 280, 600, 10, BROWN), {DrawTextCentered(<<"q  w", "a  s", "z  x">>[p], 200 * p - 80, 300, 20, GRAY) : p \in 1..3}, DrawText(<<"moves", Len(past)>>, 520, 334, 20, WHITE), Say("all to the right. space takes it back")>>
AlwaysInOrder == \A p \in 1..3 : \A i \in 1..(Len(board[p]) - 1) : board[p][i] > board[p][i + 1]
Small == Len(past) < 8
Window == [title |-> "Take it back", width |-> 640, height |-> 360, tps |-> 60]
====
