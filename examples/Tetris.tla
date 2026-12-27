------------------------------- MODULE Tetris -------------------------------
EXTENDS Studio

CONSTANTS Cols, Rows,
          Bag,         \* the pieces in play, a subset of DOMAIN Shape
          Gravity      \* ticks between drops

VARIABLES board,       \* board[row][col] is a piece name, or "" where empty
          piece,       \* [kind, cells, at]: the falling piece
          coming,      \* the kind of the next piece
          clock, lines, phase
vars == <<board, piece, coming, clock, lines, phase>>

Px     == 24
Window == [title |-> "Tetris", width |-> (Cols + 6) * Px, height |-> Rows * Px, tps |-> 20]
Moves  == {"left", "right", "up", "space"}

\* Cells relative to the point the piece turns around.
Shape == [
    I |-> {<<-1, 0>>, <<0, 0>>, <<1, 0>>, <<2, 0>>},
    O |-> {<<0, 0>>, <<1, 0>>, <<0, 1>>, <<1, 1>>},
    T |-> {<<-1, 0>>, <<0, 0>>, <<1, 0>>, <<0, 1>>},
    S |-> {<<-1, 1>>, <<0, 1>>, <<0, 0>>, <<1, 0>>},
    Z |-> {<<-1, 0>>, <<0, 0>>, <<0, 1>>, <<1, 1>>},
    J |-> {<<-1, 0>>, <<0, 0>>, <<1, 0>>, <<1, 1>>},
    L |-> {<<-1, 0>>, <<0, 0>>, <<1, 0>>, <<-1, 1>>} ]
Paint == [I |-> SKYBLUE, O |-> GOLD, T |-> VIOLET, S |-> LIME,
          Z |-> RED, J |-> BLUE, L |-> ORANGE]

EmptyRow == [c \in 1..Cols |-> ""]
Fresh(k) == [kind |-> k, cells |-> Shape[k], at |-> <<Cols \div 2, 1>>]

Init ==
    /\ board = [r \in 1..Rows |-> EmptyRow]
    /\ \E k \in Bag : piece = Fresh(k)
    /\ coming \in Bag
    /\ clock = 0 /\ lines = 0 /\ phase = "play"

-----------------------------------------------------------------------------
Placed(p)  == {<<p.at[1] + c[1], p.at[2] + c[2]>> : c \in p.cells}
Fits(b, p) == \A c \in Placed(p) : c[1] \in 1..Cols /\ c[2] \in 1..Rows /\ b[c[2]][c[1]] = ""

Shift(p, dx, dy) == [p EXCEPT !.at = <<@[1] + dx, @[2] + dy>>]
Turn(p)          == IF p.kind = "O" THEN p ELSE [p EXCEPT !.cells = {<<-c[2], c[1]>> : c \in @}]
Try(p, q)        == IF Fits(board, q) THEN q ELSE p

RECURSIVE Fallen(_)
Fallen(p) == IF Fits(board, Shift(p, 0, 1)) THEN Fallen(Shift(p, 0, 1)) ELSE p

Steered(taps) ==
    LET a == IF "left"  \in taps THEN Try(piece, Shift(piece, -1, 0)) ELSE piece
        b == IF "right" \in taps THEN Try(a, Shift(a, 1, 0)) ELSE a
        c == IF "up"    \in taps THEN Try(b, Turn(b)) ELSE b
    IN  IF "space" \in taps THEN Fallen(c) ELSE c

Stamp(p) ==
    [r \in 1..Rows |-> [c \in 1..Cols |-> IF <<c, r>> \in Placed(p) THEN p.kind ELSE board[r][c]]]

Full(row) == \A c \in 1..Cols : row[c] # ""

\* The piece has landed: write it to the board, clear full rows, bring in the next one.
Land(p) ==
    LET stamped == Stamp(p)
        kept    == SelectSeq(stamped, LAMBDA row : ~Full(row))
        cleared == Rows - Len(kept)
        new     == [r \in 1..cleared |-> EmptyRow] \o kept
    IN  /\ board' = new
        /\ lines' = lines + cleared
        /\ piece' = Fresh(coming)
        /\ coming' \in Bag
        /\ phase' = IF Fits(new, Fresh(coming)) THEN "play" ELSE "over"

Tick(keys, taps) ==
    /\ phase = "play"
    /\ LET p     == Steered(taps)
           drops == clock + 1 >= Gravity \/ "down" \in keys \/ "space" \in taps
       IN  /\ clock' = IF drops THEN 0 ELSE clock + 1
           /\ IF ~drops THEN piece' = p /\ UNCHANGED <<board, coming, lines, phase>>
              ELSE IF Fits(board, Shift(p, 0, 1))
              THEN piece' = Shift(p, 0, 1) /\ UNCHANGED <<board, coming, lines, phase>>
              ELSE Land(p)

Restart ==
    /\ phase = "over"
    /\ board' = [r \in 1..Rows |-> EmptyRow]
    /\ \E k \in Bag : piece' = Fresh(k)
    /\ coming' \in Bag
    /\ clock' = 0 /\ lines' = 0 /\ phase' = "play"

Next ==
    \/ \E keys \in KeysDown({"down"}), taps \in KeysPressed(Moves) : Tick(keys, taps)
    \/ \E taps \in KeysPressed({"enter"}) : "enter" \in taps /\ Restart

Spec == Init /\ [][Next]_vars

-----------------------------------------------------------------------------
Tile(x, y, color) ==
    DrawRectangleRounded(Rectangle((x - 1) * Px + 1, (y - 1) * Px + 1, Px - 2, Px - 2), 25, 8, color)
Filled == {c \in (1..Cols) \X (1..Rows) : board[c[2]][c[1]] # ""}
Side   == Cols * Px + 16

Draw == <<
    ClearBackground(<<14, 14, 22>>),
    DrawRectangle(Cols * Px, 0, 6 * Px, Rows * Px, <<30, 30, 44>>),
    {Tile(c[1], c[2], Paint[board[c[2]][c[1]]]) : c \in Filled},
    IF phase = "play"
    THEN << {Tile(c[1], c[2], <<48, 48, 66>>) : c \in Placed(Fallen(piece))},
            {Tile(c[1], c[2], Paint[piece.kind]) : c \in Placed(piece)} >>
    ELSE <<>>,
    DrawText("next", Side, 16, 20, GRAY),
    {Tile(Cols + 3 + c[1], 3 + c[2], Paint[coming]) : c \in Shape[coming]},
    DrawText("lines", Side, 140, 20, GRAY),
    DrawText(lines, Side, 164, 30, RAYWHITE),
    IF phase = "over"
    THEN << DrawRectangle(0, (Rows * Px) \div 2 - 30, Cols * Px, 60, <<0, 0, 0, 200>>),
            DrawTextCentered("enter to restart",
                             (Cols * Px) \div 2, (Rows * Px) \div 2 - 10, 20, RAYWHITE) >>
    ELSE <<>>
  >>

Sound ==
    IF phase = "play" /\ phase' = "over" THEN PlayTone(110, 600)
    ELSE IF lines' > lines THEN PlayTone(440 + 110 * (lines' - lines), 200)
    ELSE IF board' # board THEN PlayTone(180, 40)
    ELSE <<>>

\* Rows that go, go with a burst from every tile.
Going == {r \in 1..Rows : \A c \in 1..Cols : board[r][c] # "" \/ <<c, r>> \in Placed(Fallen(piece))}
Effects ==
    IF lines' <= lines THEN <<>>
    ELSE << Shake(3 * (lines' - lines), 250),
            {Burst(<<c * Px - Px \div 2, r * Px - Px \div 2>>, 6, GOLD, 200, 500) : c \in 1..Cols, r \in Going} >>

-----------------------------------------------------------------------------
PieceFits   == phase = "play" => Fits(board, piece)
NoFullRows  == \A r \in 1..Rows : ~Full(board[r])
RightShape  == Len(board) = Rows /\ \A r \in 1..Rows : Len(board[r]) = Cols
FourCells   == Cardinality(piece.cells) = 4

\* `lines` grows for ever; Tetris.cfg tells TLC when to stop.
FewLines    == lines <= 4
=============================================================================
