---- MODULE ThreeAlike ----
EXTENDS Kit

Window == [title |-> "Three alike", width |-> 640, height |-> 360, tps |-> 8]
N == 8
VARIABLES board, at, held, score
What == <<"gem", "heart", "star", "potion", "coin">>
Lines(b) == UNION {{c, d, e} : <<c, d, e>> \in {t \in {<<c, <<c[1] + k[1], c[2] + k[2]>>, <<c[1] + 2 * k[1], c[2] + 2 * k[2]>>>> : c \in Cells(N, N), k \in {<<1, 0>>, <<0, 1>>}} : t[3] \in Cells(N, N) /\ b[t[1]] = b[t[2]] /\ b[t[2]] = b[t[3]] /\ b[t[1]] > 0}}
Init == board = [c \in Cells(N, N) |-> 1 + ((c[1] + 2 * c[2]) % 5)] /\ at = <<4, 4>> /\ held = FALSE /\ score = 0
Next == \E taps \in KeysPressed(DOMAIN Toward \cup {"space"}), new \in 1..5 :
    LET gone == Lines(board)  holes == {c \in DOMAIN board : board[c] = 0}
        to == <<Clamp(at[1] + Axis(taps, "left", "right"), 1, N), Clamp(at[2] + Axis(taps, "up", "down"), 1, N)>>
        swap == [board EXCEPT ![at] = board[to], ![to] = board[at]]
    IN  IF gone # {} THEN board' = [c \in DOMAIN board |-> IF c \in gone THEN 0 ELSE board[c]] /\ score' = score + Cardinality(gone) /\ UNCHANGED <<at, held>>
        ELSE IF holes # {} THEN /\ UNCHANGED <<at, held, score>>
             /\ board' = [c \in DOMAIN board |-> LET deep(x) == Cardinality({h \in holes : h[1] = c[1] /\ h[2] > x})  low == {y \in 1..N : board[<<c[1], y>>] = 0} IN
                    IF low = {} THEN board[c] ELSE LET y == CHOOSE y \in low : \A z \in low : z <= y IN IF c[2] > y THEN board[c] ELSE IF c[2] = 1 THEN 1 + ((new + c[1] * 3 + score) % 5) ELSE board[<<c[1], c[2] - 1>>]]
        ELSE IF held /\ to # at THEN held' = FALSE /\ UNCHANGED score /\ (IF Lines(swap) # {} THEN board' = swap /\ at' = to ELSE UNCHANGED <<board, at>>)
        ELSE held' = (IF "space" \in taps THEN ~held ELSE held) /\ at' = (IF held THEN at ELSE to) /\ UNCHANGED <<board, score>>
Draw == <<Room, {IF board[c] = 0 THEN <<>> ELSE DrawThing(What[board[c]], 140 + 40 * c[1], 14 + 38 * c[2], 3) : c \in DOMAIN board}, DrawRectangleLinesEx(Rectangle(121 + 40 * at[1], 38 * at[2] - 5, 38, 38), IF held THEN 4 ELSE 2, IF held THEN GOLD ELSE WHITE), DrawText(score, 520, 160, 40, GOLD), DrawText("space, and then a way", 10, 338, 20, GRAY)>>
====
