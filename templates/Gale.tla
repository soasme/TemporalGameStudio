-------------------------------- MODULE Gale --------------------------------
(* Gusts sweep whole rows and columns of a field. Step out of their way.   *)
EXTENDS Studio, Grid

CONSTANTS Cols, Rows,
          Goal       \* how many calm ticks in a row win it
VARIABLES me,        \* your cell
          warn,      \* the lines that will be swept next tick: <<"row", 3>> or <<"col", 5>>
          calm       \* ticks in a row that no gust has caught you
vars == <<me, warn, calm>>

Px     == 48
Window == [title |-> "Gale", width |-> Cols * Px, height |-> Rows * Px + 30, tps |-> 4]
Field  == Cells(Cols, Rows)
Won    == calm >= Goal
Lines  == {<<"row", r>> : r \in 1..Rows} \cup {<<"col", c>> : c \in 1..Cols}
Swept(c, lines) == <<"row", c[2]>> \in lines \/ <<"col", c[1]>> \in lines

\* Where you can be a tick from now: here, or one step on.
Options(c) == ({c} \cup {Vector2Add(c, Toward[k]) : k \in DOMAIN Toward}) \cap Field
\* Up to two gusts at once. Only those that leave you a way out are ever sent.
Gusts(c) == {w \in {{}} \cup {{l} : l \in Lines} \cup {{l, m} : l \in Lines, m \in Lines} : \E o \in Options(c) : ~Swept(o, w)}
Mid      == <<(Cols + 1) \div 2, (Rows + 1) \div 2>>

Init == me = Mid /\ calm = 0 /\ warn \in Gusts(Mid)

Tick(keys) ==
    LET moves == {Vector2Add(me, Toward[k]) : k \in keys} \cap Field
    IN  \E to \in IF moves = {} THEN {me} ELSE moves :
            /\ me' = to
            /\ calm' = IF Swept(to, warn) THEN 0 ELSE calm + 1      \* the gust that was shown now blows
            /\ warn' \in Gusts(to)

Next ==
    \E keys \in KeysDown(DOMAIN Toward), taps \in KeysPressed({"space"}) :
        IF Won THEN "space" \in taps /\ me' = Mid /\ calm' = 0 /\ warn' \in Gusts(Mid)
        ELSE Tick(keys)

Middle(c) == <<c[1] * Px - Px \div 2, c[2] * Px - Px \div 2>>
Streaks(c) == {DrawLine(c[1] * Px - 40, c[2] * Px - 12 * i, c[1] * Px - 10, c[2] * Px - 12 * i, WHITE) : i \in 1..3}
Draw == <<
    ClearBackground(<<30, 60, 50>>),
    {DrawRectangleRec(CellRec(c, Px), IF (c[1] + c[2]) % 2 = 0 THEN <<40, 76, 62>> ELSE <<36, 70, 57>>) : c \in Field},
    {<<DrawRectangleRec(CellRec(c, Px), <<230, 240, 255, 90>>), Streaks(c)>> : c \in {c \in Field : Swept(c, warn)}},
    Smooth("me", 100, DrawPoly(Middle(me), 3, 15, 270, LIME)),
    DrawText(<<"calm", calm, "of", Goal>>, 8, Rows * Px + 6, 20, WHITE),
    IF Won THEN DrawTextCentered("you rode it out. space to go again", (Cols * Px) \div 2, (Rows * Px) \div 2, 20, WHITE) ELSE <<>>
  >>
Caught  == ~Won /\ Swept(me', warn)
Sound   == IF Caught THEN PlayToneEx("noise", 600, 150, 200, 60) ELSE IF calm' > calm /\ Won' THEN PlayTone(880, 200) ELSE <<>>
Effects == IF Caught THEN <<Shake(6, 200), Burst(Middle(me'), 12, WHITE, 140, 400)>> ELSE <<>>

InTheField == me \in Field
SafeStep   == \E o \in Options(me) : ~Swept(o, warn)     \* whatever blows, there is a cell to step to
=============================================================================
