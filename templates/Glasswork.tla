----------------------------- MODULE Glasswork ------------------------------
(* A ball breaks panes of glass that hang in rows. Steer the paddle.       *)
EXTENDS Studio, Grid

CONSTANTS Cols, Rows,
          Wall,      \* the glass: o is a pane, O a thick one that takes two hits
          Every,     \* the glass comes down a row after so many bounces on the paddle
          Lives
VARIABLES thick,     \* the cells of panes that take two hits
          thin,      \* the cells of panes that take one: whole, or cracked
          ball,      \* where it is and which way it goes: x, y, dx, dy
          paddle,    \* the column of its left end
          bounces, lives
vars == <<thick, thin, ball, paddle, bounces, lives>>

Px     == 36
Wide   == 3          \* the paddle, in cells
Limit  == Rows - 3   \* the lowest row of glass. What is pushed past it falls and breaks
Window == [title |-> "Glasswork", width |-> Cols * Px, height |-> Rows * Px + 30, tps |-> 8]

Small  == << "Oo.o.", ".oO.o" >>
Big    == << "oooo.OO.oooo", "oO.oooooo.Oo", ".oOo....oOo.", "..oo.OO.oo.." >>
Panes  == thick \cup thin
Won    == Panes = {}
Over   == Won \/ lives = 0

Served(p, d) == [x |-> p + 1, y |-> Rows - 1, dx |-> d, dy |-> -1]
Mid    == (Cols - Wide) \div 2 + 1
Init   == /\ thick = CellsWith(Wall, {"O"}) /\ thin = CellsWith(Wall, {"o"})
          /\ ball \in {Served(Mid, d) : d \in {-1, 1}} /\ paddle = Mid /\ bounces = 0 /\ lives = Lives

\* A row down. What was on the last row falls, and each pane that falls costs a life.
Down(cells) == {<<c[1], c[2] + 1>> : c \in {c \in cells : c[2] < Limit}}
Falls       == Cardinality({c \in Panes : c[2] = Limit})

Tick(keys) ==
    LET p    == Clamp(paddle + (IF "right" \in keys THEN 1 ELSE 0) - (IF "left" \in keys THEN 1 ELSE 0), 1, Cols - Wide + 1)
        dx   == IF ball.x + ball.dx \in 1..Cols THEN ball.dx ELSE -ball.dx
        dy   == IF ball.y + ball.dy >= 1 THEN ball.dy ELSE -ball.dy
        at   == <<ball.x + dx, ball.y + dy>>
        turn == IF at[1] = p THEN -1 ELSE IF at[1] = p + Wide - 1 THEN 1 ELSE dx     \* the ends of the paddle send it sideways
    IN  /\ paddle' = p
        /\ IF at \in Panes
           THEN /\ thick' = thick \ {at}                  \* it does not go in: it turns
                /\ thin' = IF at \in thick THEN thin \cup {at} ELSE thin \ {at}
                /\ ball' = [ball EXCEPT !.dx = dx, !.dy = -dy]
                /\ UNCHANGED <<bounces, lives>>
           ELSE IF at[2] < Rows
           THEN /\ ball' = [x |-> at[1], y |-> at[2], dx |-> dx, dy |-> dy]
                /\ UNCHANGED <<thick, thin, bounces, lives>>
           ELSE IF at[1] \in p..p + Wide - 1
           THEN /\ ball' = [x |-> at[1], y |-> Rows - 1, dx |-> turn, dy |-> -1]
                /\ bounces' = (bounces + 1) % Every
                /\ IF bounces' = 0
                   THEN thick' = Down(thick) /\ thin' = Down(thin) /\ lives' = Max(0, lives - Falls)
                   ELSE UNCHANGED <<thick, thin, lives>>
           ELSE /\ lives' = lives - 1                     \* missed: serve again
                /\ ball' \in {Served(p, d) : d \in {-1, 1}}
                /\ UNCHANGED <<thick, thin, bounces>>

Next ==
    \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"space"}) :
        IF ~Over THEN Tick(keys)
        ELSE /\ "space" \in taps
             /\ thick' = CellsWith(Wall, {"O"}) /\ thin' = CellsWith(Wall, {"o"})
             /\ paddle' = Mid /\ bounces' = 0 /\ lives' = Lives
             /\ ball' \in {Served(Mid, d) : d \in {-1, 1}}

Middle(c) == <<c[1] * Px - Px \div 2, c[2] * Px - Px \div 2>>
Pane(c) == <<
    DrawRectangleRec(CellRec(c, Px), IF c \in thick THEN <<70, 140, 200, 230>> ELSE <<150, 210, 235, 190>>),
    DrawRectangleLinesEx(CellRec(c, Px), 2, WHITE),
    IF c \in thin /\ c \in CellsWith(Wall, {"O"}) THEN DrawLine(c[1] * Px - 30, c[2] * Px - 30, c[1] * Px - 16, c[2] * Px - 10, WHITE) ELSE <<>> >>
Draw == <<
    ClearBackground(<<16, 20, 40>>),
    {Pane(c) : c \in Panes},
    DrawLine(0, Limit * Px, Cols * Px, Limit * Px, <<60, 70, 110>>),
    Smooth("ball", 110, DrawCircleV(Middle(<<ball.x, ball.y>>), 7, WHITE)),
    DrawRectangleRounded(Rectangle((paddle - 1) * Px, Rows * Px - 14, Wide * Px, 10), 100, 6, ORANGE),
    DrawText(<<"lowers in", Every - bounces>>, 6, Rows * Px + 6, 20, LIGHTGRAY),
    {DrawCircle(Cols * Px - 16 * i, Rows * Px + 16, 5, RED) : i \in 1..lives},
    IF Over THEN DrawTextCentered(IF Won THEN "all clear" ELSE "space to try again", (Cols * Px) \div 2, Limit * Px, 20, WHITE) ELSE <<>>
  >>
Broke   == ~Over /\ bounces' = bounces /\ <<thick', thin'>> # <<thick, thin>>     \* a hit, not a row coming down
Sound   == IF lives' < lives THEN PlayToneEx("square", 200, 50, 300, 70)
           ELSE IF Broke THEN PlayToneEx("sine", 1600, 2400, 120, 50)
           ELSE IF bounces' # bounces THEN PlayTone(330, 40) ELSE <<>>
Effects == IF lives' < lives THEN Shake(6, 250)
           ELSE IF Broke THEN Burst(Middle(<<ball.x, ball.y>>), 10, SKYBLUE, 140, 400) ELSE <<>>

InTheRoom  == ball.x \in 1..Cols /\ ball.y \in 1..Rows - 1 /\ paddle \in 1..Cols - Wide + 1 /\ lives \in 0..Lives
NoneInBall == <<ball.x, ball.y>> \notin Panes
=============================================================================
