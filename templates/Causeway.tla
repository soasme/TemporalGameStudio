------------------------------ MODULE Causeway ------------------------------
(* Build a causeway from the left bank to the right, a stone at a turn,    *)
(* while the other player builds from top to bottom. Click to put a stone. *)
EXTENDS Studio, Grid

CONSTANTS N,     \* the board is N by N
          Px     \* pixels to a cell
VARIABLE stones  \* what is on each cell: "" nothing, "X" yours, "O" theirs

Window == [title |-> "Causeway", width |-> N * Px, height |-> N * Px + 40, tps |-> 30]
Board  == Cells(N, N)
Empty  == [c \in Board |-> ""]
Free(s) == {c \in Board : s[c] = ""}

\* Your stones must touch side by side. Theirs may touch at a corner too.
\* With that, a full board always has exactly one winner.
TheirTouch(c) == Around(c)

\* The cells that a chain of stones reaches from some cells, a step at a time.
RECURSIVE Grow(_, _, _)
Grow(touch(_), got, open) ==
    LET more == got \cup UNION {touch(c) \cap open : c \in got} IN IF more = got THEN got ELSE Grow(touch, more, open)
Joined(s, who, touch(_), from, to) ==
    LET mine == {c \in Board : s[c] = who} IN Grow(touch, from \cap mine, mine) \cap to # {}

Left   == {c \in Board : c[1] = 1}
Right  == {c \in Board : c[1] = N}
Top    == {c \in Board : c[2] = 1}
Bottom == {c \in Board : c[2] = N}
Across(s) == Joined(s, "X", Beside, Left, Right)
Down(s)   == Joined(s, "O", TheirTouch, Top, Bottom)
Won    == Across(stones)
Lost   == Down(stones)
Over   == Won \/ Lost \/ Free(stones) = {}
Tied   == Over /\ ~Won /\ ~Lost

Init == stones = Empty

\* Their answer, which is any free cell. Make it play well.
Answer(s) == IF Across(s) \/ Free(s) = {} THEN {s} ELSE {[s EXCEPT ![c] = "O"] : c \in Free(s)}

Next ==
    \E taps \in KeysPressed({"mouse_left"}), at \in MousePosition(N * Px, N * Px) :
        /\ "mouse_left" \in taps
        /\ IF Over THEN stones' = Empty
           ELSE LET c == CellAt(at, Px) IN stones[c] = "" /\ stones' \in Answer([stones EXCEPT ![c] = "X"])

Stone(c) ==
    LET r == CellRec(c, Px)  mid == <<r.x + Px \div 2, r.y + Px \div 2>>
    IN  IF stones[c] = "X" THEN DrawCircleV(mid, Px \div 3, BLUE)
        ELSE IF stones[c] = "O" THEN DrawRing(mid, Px \div 5, Px \div 3, 0, 360, 32, RED) ELSE <<>>
Draw == <<
    ClearBackground(RAYWHITE),
    DrawRectangle(0, 0, 6, N * Px, BLUE), DrawRectangle(N * Px - 6, 0, 6, N * Px, BLUE),
    DrawRectangle(0, 0, N * Px, 6, RED), DrawRectangle(0, N * Px - 6, N * Px, 6, RED),
    {DrawRectangleLinesEx(CellRec(c, Px), 1, LIGHTGRAY) : c \in Board},
    {Stone(c) : c \in Board},
    DrawTextCentered(IF Won THEN "you are across" ELSE IF Lost THEN "they are through" ELSE IF Tied THEN "no one wins"
                     ELSE "blue: left to right. red: top to bottom", (N * Px) \div 2, N * Px + 20, 16, DARKGRAY)
  >>
Sound == IF stones' # stones THEN PlayTone(IF Over' THEN 660 ELSE 220, 90) ELSE <<>>

InTurn    == LET n(who) == Cardinality({c \in Board : stones[c] = who}) IN n("X") - n("O") \in {0, 1}
OneWinner == ~(Won /\ Lost)
NoTie     == ~Tied   \* a full board is always won by someone
=============================================================================
