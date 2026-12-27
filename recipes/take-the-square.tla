---- MODULE TakeTheSquare ----
EXTENDS Kit

Window == [title |-> "Take the square", width |-> 640, height |-> 360, tps |-> 20]
N == 6
VARIABLES board, turn, at
Init == board = [c \in Cells(N, N) |-> 0] /\ turn = 1 /\ at = <<3, 3>>
Next == \E taps \in KeysPressed(DOMAIN Toward \cup {"space"}) :
    /\ at' = <<Clamp(at[1] + Axis(taps, "left", "right"), 1, N), Clamp(at[2] + Axis(taps, "up", "down"), 1, N)>>
    /\ IF "space" \notin taps \/ board[at] # 0 THEN UNCHANGED <<board, turn>>
       ELSE LET put == [board EXCEPT ![at] = turn]  Mine(c) == Cardinality({d \in Beside(c) \cap Cells(N, N) : put[d] = turn})
                taken == {c \in Beside(at) \cap Cells(N, N) : put[c] = 3 - turn /\ Mine(c) >= 2} IN board' = [c \in Cells(N, N) |-> IF c \in taken THEN turn ELSE put[c]] /\ turn' = 3 - turn
Count(p) == Cardinality({c \in Cells(N, N) : board[c] = p})
Draw == <<Room, {DrawRectangleRounded(Rectangle(136 + 50 * c[1], 50 * c[2] - 8, 46, 46), 20, 4, <<<<80, 84, 130>>, RED, SKYBLUE>>[board[c] + 1]) : c \in Cells(N, N)}, DrawRectangleLinesEx(Rectangle(133 + 50 * at[1], 50 * at[2] - 11, 52, 52), 3, IF turn = 1 THEN PINK ELSE WHITE), DrawText(Count(1), 80, 160, 50, RED), DrawText(Count(2), 540, 160, 50, SKYBLUE), Say("two at one keyboard: arrows and space. two beside it take it")>>
====
