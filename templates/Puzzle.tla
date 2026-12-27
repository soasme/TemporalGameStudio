------------------------------- MODULE Puzzle -------------------------------
(* Lights out: a click turns a light and those beside it. Put them all out.*)
EXTENDS Studio, Grid

CONSTANTS N,     \* N by N lights
          Px     \* pixels to a light
VARIABLES lit, clicks
vars == <<lit, clicks>>

Window  == [title |-> "Puzzle", width |-> N * Px, height |-> N * Px + 40, tps |-> 30]
Board   == Cells(N, N)
Turn(s, c)   == LET near == {c} \cup (Beside(c) \cap Board) IN (s \ near) \cup (near \ s)
Won     == lit = {}

\* Begin from no lights, and three clicks: so that it can be solved.
Starts == {Turn(Turn(Turn({}, a), b), c) : a, b, c \in Board} \ {{}}
Init == lit \in Starts /\ clicks = 0

Next ==
    \E taps \in KeysPressed({"mouse_left"}), at \in MousePosition(N * Px, N * Px) :
        /\ "mouse_left" \in taps
        /\ IF Won THEN lit' \in Starts /\ clicks' = 0 ELSE lit' = Turn(lit, CellAt(at, Px)) /\ clicks' = clicks + 1

Draw == <<
    ClearBackground(DARKBLUE),
    {LET r == CellRec(c, Px)
     IN  DrawRectangleRounded(Rectangle(r.x + 4, r.y + 4, Px - 8, Px - 8), 20, 6, IF c \in lit THEN GOLD ELSE <<0, 60, 130>>) : c \in Board},
    DrawText(IF Won THEN "out! click for another" ELSE "clicks: " \o ToString(clicks), 12, N * Px + 10, 20, WHITE)
  >>
Sound == PlayTone(IF Won' THEN 880 ELSE 300 + 40 * Cardinality(lit'), 70)

OnTheBoard == lit \subseteq Board
Lights     == lit     \* what the checker is to tell apart: not how many clicks it took
=============================================================================
