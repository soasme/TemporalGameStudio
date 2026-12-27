-------------------------------- MODULE Grid --------------------------------
(***************************************************************************)
(* Games on squares, and levels drawn as text. A cell is <<column, row>>,  *)
(* counted from 1, at the top left. EXTENDS Studio, Grid.                  *)
(***************************************************************************)
EXTENDS Studio

Cells(cols, rows) == (1..cols) \X (1..rows)

\* A level is a sequence of strings, one for a row, each as long as the first.
CellsWith(level, chars) ==
    {cell \in Cells(Len(level[1]), Len(level)) : SubSeq(level[cell[2]], cell[1], cell[1]) \in chars}

\* What to add to a cell, or a position, to go that way. Its DOMAIN is the four keys.
Toward == [left |-> <<-1, 0>>, right |-> <<1, 0>>, up |-> <<0, -1>>, down |-> <<0, 1>>]

Beside(cell) == {<<cell[1] - 1, cell[2]>>, <<cell[1] + 1, cell[2]>>,    \* the four with a side in common
                 <<cell[1], cell[2] - 1>>, <<cell[1], cell[2] + 1>>}
Around(cell) == ((cell[1]-1 .. cell[1]+1) \X (cell[2]-1 .. cell[2]+1)) \ {cell}     \* the eight that touch it
Steps(from, to) == Abs(to[1] - from[1]) + Abs(to[2] - from[2])

\* The cells that can be walked to from some cells without leaving `open`.
RECURSIVE Reachable(_, _)
Reachable(from, open) ==
    LET more == (from \cup UNION {Beside(cell) : cell \in from}) \cap open
    IN  IF more \subseteq from THEN from ELSE Reachable(from \cup more, open)

-----------------------------------------------------------------------------
(* Between cells and pixels.                                               *)

CellRec(cell, size)    == Rectangle((cell[1] - 1) * size, (cell[2] - 1) * size, size, size)
CellAt(position, size) == <<position[1] \div size + 1, position[2] \div size + 1>>
CellsUnder(rec, size)  ==       \* all that a rectangle covers some of
    (rec.x \div size + 1 .. (rec.x + rec.width - 1) \div size + 1) \X
    (rec.y \div size + 1 .. (rec.y + rec.height - 1) \div size + 1)

\* Draw a level from a sprite sheet: tiles gives the index in the sheet for a character.
DrawTiles(texture, columns, size, level, tiles) ==
    {DrawTextureRec(texture, SheetRec(tiles[SubSeq(level[cell[2]], cell[1], cell[1])], columns, size, size),
                    <<(cell[1] - 1) * size, (cell[2] - 1) * size>>, WHITE) : cell \in CellsWith(level, DOMAIN tiles)}
=============================================================================
