-------------------------------- MODULE Life --------------------------------
(* Conway's Game of Life. Paint with the mouse, space to run or pause. *)
EXTENDS Studio

CONSTANTS Cols, Rows,
          Px       \* pixels per cell

VARIABLES alive, running

Window == [title |-> "Life", width |-> Cols * Px, height |-> Rows * Px, tps |-> 12]
Cells  == (0..Cols-1) \X (0..Rows-1)

\* The world wraps around.
Around(c) ==
    {<<(c[1] + dx + Cols) % Cols, (c[2] + dy + Rows) % Rows>> : dx, dy \in -1..1} \ {c}
AroundTable == [c \in Cells |-> Around(c)]

Generation ==
    LET near == alive \cup UNION {AroundTable[c] : c \in alive}
        n(c) == Cardinality(AroundTable[c] \cap alive)
    IN  {c \in near : n(c) = 3 \/ (n(c) = 2 /\ c \in alive)}

Glider == {<<2, 1>>, <<3, 2>>, <<1, 3>>, <<2, 3>>, <<3, 3>>}

Init ==
    /\ alive = Glider \cap Cells
    /\ running = FALSE

Next ==
    \E buttons \in Held({"mouse_left", "mouse_right"}),
       taps    \in Tapped({"space", "c"}),
       at      \in Mouse(Cols * Px, Rows * Px) :
        LET cell == <<at[1] \div Px, at[2] \div Px>>
        IN  /\ alive' = IF "mouse_left" \in buttons THEN alive \cup {cell}
                        ELSE IF "mouse_right" \in buttons THEN alive \ {cell}
                        ELSE IF "c" \in taps THEN {}
                        ELSE IF running THEN Generation
                        ELSE alive
            /\ running' = IF "space" \in taps THEN ~running ELSE running

Draw == <<
    Clear(<<16, 18, 30>>),
    {Rect(c[1] * Px + 1, c[2] * Px + 1, Px - 2, Px - 2, IF running THEN "gold" ELSE "skyblue") : c \in alive},
    IF running THEN <<>> ELSE Text("draw with the mouse   space: run   c: clear", 8, 8, 20, "gray")
  >>

InWorld == alive \subseteq Cells
=============================================================================
