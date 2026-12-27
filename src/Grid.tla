-------------------------------- MODULE Grid --------------------------------
(***************************************************************************)
(* Games on squares, and levels drawn as text. A cell is <<column, row>>,  *)
(* counted from 1, at the top left. EXTENDS Studio, Grid.                  *)
(***************************************************************************)
EXTENDS Studio

-----------------------------------------------------------------------------
(* Cells, and levels.                                                      *)

\* All the cells of a board.
Cells(cols, rows) == (1..cols) \X (1..rows)

\* Where a level has one of these characters. A level is a sequence of strings, one for a row, each as long as the first.
CellsWith(level, chars) ==
    {cell \in Cells(Len(level[1]), Len(level)) : SubSeq(level[cell[2]], cell[1], cell[1]) \in chars}

\* What to add to a cell, or a position, to go that way. Its DOMAIN is the four keys.
Toward == [left |-> <<-1, 0>>, right |-> <<1, 0>>, up |-> <<0, -1>>, down |-> <<0, 1>>]

\* The four cells that share a side with this one.
Beside(cell) == {<<cell[1] - 1, cell[2]>>, <<cell[1] + 1, cell[2]>>,
                 <<cell[1], cell[2] - 1>>, <<cell[1], cell[2] + 1>>}
\* The eight that touch it.
Around(cell) == ((cell[1]-1 .. cell[1]+1) \X (cell[2]-1 .. cell[2]+1)) \ {cell}
\* How many steps from one cell to another, with nothing in the way.
Steps(from, to) == Abs(to[1] - from[1]) + Abs(to[2] - from[2])

\* The cells that can be walked to from some cells without leaving `open`.
RECURSIVE Reachable(_, _)
Reachable(from, open) ==   \* `f` and `more` are values, each worked out once, where a LET would be worked out again at every use
    UNION {UNION {IF more \subseteq f THEN f ELSE Reachable(f \cup more, open) :
                  more \in {(f \cup UNION {Beside(cell) : cell \in f}) \cap open}} : f \in {from}}

-----------------------------------------------------------------------------
(* Between cells and pixels.                                               *)

\* The square that a cell is, on a board of squares of a size.
CellRec(cell, size)    == Rectangle((cell[1] - 1) * size, (cell[2] - 1) * size, size, size)
\* The cell at a position.
CellAt(position, size) == <<position[1] \div size + 1, position[2] \div size + 1>>
\* The cells that a rectangle covers some of.
CellsUnder(rec, size)  ==
    (rec.x \div size + 1 .. (rec.x + rec.width - 1) \div size + 1) \X
    (rec.y \div size + 1 .. (rec.y + rec.height - 1) \div size + 1)

\* Draw a level from a sprite sheet: tiles gives the index in the sheet for a character.
DrawTiles(texture, columns, size, level, tiles) ==
    {DrawTextureRec(texture, SheetRec(tiles[SubSeq(level[cell[2]], cell[1], cell[1])], columns, size, size),
                    <<(cell[1] - 1) * size, (cell[2] - 1) * size>>, WHITE) : cell \in CellsWith(level, DOMAIN tiles)}
=============================================================================
