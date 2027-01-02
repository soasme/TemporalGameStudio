------------------------------- MODULE Shuffle ------------------------------
(* Slide pucks up a table with bumper pegs, and stay off the edge.          *)
EXTENDS Studio, Grid

CONSTANTS Map, Rounds       \* Rounds: throws each
VARIABLES pucks,    \* <<number, side, column, row>>: side 1 is you, 2 is them. Row 1 is by the far edge
          throw,    \* throws made so far: even is yours, odd is theirs
          lane, power,      \* your aim: where you start, and how many rows you slide
          pause,    \* ticks until they throw
          foe       \* who you play, chosen by the dice
vars == <<pucks, throw, lane, power, pause, foe>>

\* r and l are pegs that knock a puck one lane right or left as it slides over.
Big   == << ".....", "..r..", ".....", "l...r", ".....", "..l..", ".....", "....." >>
Small == << "...", ".r.", "...", "l..", "..." >>
Cols  == Len(Map[1])
Rows  == Len(Map)
Rights == CellsWith(Map, {"r"})
Lefts  == CellsWith(Map, {"l"})
Push(c, r) == IF <<c, r>> \in Rights THEN 1 ELSE IF <<c, r>> \in Lefts THEN -1 ELSE 0
Pause  == 6
Foes   == {"Pip", "Moss"}                  \* Pip throws anything, Moss never too hard
Tries(f) == IF f = "Pip" THEN 1..(Rows + 1) ELSE Max(1, Rows - 2)..Rows
W      == 44
Window == [title |-> "Shuffle", width |-> Cols * W + 260, height |-> (Rows + 1) * W + 90, tps |-> 10]

\* The bands of the table: the bull by the edge is worth 5, and the rows behind it 3 and 1.
In(side, a, b) == Cardinality({p \in pucks : p[2] = side /\ p[4] \in a..b})
Score(side) == 5 * In(side, 1, 1) + 3 * In(side, 2, 3) + In(side, 4, 5)
Over   == throw = 2 * Rounds
Won    == Over /\ Score(1) > Score(2)
Lost   == Over /\ Score(2) > Score(1)
Drawn  == Over /\ Score(1) = Score(2)

Init == pucks = {} /\ throw = 0 /\ lane = (Cols + 1) \div 2 /\ power = Rows \div 2 + 1 /\ pause = 0 /\ \E f \in Foes : foe = f

\* A puck slides n rows from row r. A peg pushes it aside. It falls off an edge. It stops where it hits a puck,
\* and that one jumps a row ahead, or falls if there is no room.
RECURSIVE Go(_, _, _, _)
Go(n, c, r, others) ==
    IF n = 0 THEN [c |-> c, r |-> r, others |-> others]
    ELSE LET r2  == r - 1
             c2  == c + Push(c, r2)
             hit == {o \in others : o[3] = c2 /\ o[4] = r2}
             o   == CHOOSE o \in hit : TRUE
             room == r2 > 1 /\ \A q \in others : q[3] # c2 \/ q[4] # r2 - 1
         IN  IF r2 < 1 \/ c2 < 1 \/ c2 > Cols THEN [c |-> 0, r |-> 0, others |-> others]
             ELSE IF hit = {} THEN Go(n - 1, c2, r2, others)
             ELSE [c |-> c2, r |-> r2, others |-> (others \ {o}) \cup (IF room THEN {<<o[1], o[2], c2, r2 - 1>>} ELSE {})]

Throw(side, c, p) ==
    LET go == Go(p, c, Rows + 1, pucks)
    IN  /\ pucks' = go.others \cup (IF go.c = 0 THEN {} ELSE {<<throw, side, go.c, go.r>>})
        /\ throw' = throw + 1
        /\ pause' = IF throw + 1 = 2 * Rounds THEN 0 ELSE Pause
        /\ UNCHANGED <<lane, power, foe>>

Next ==
    IF Over THEN \E taps \in KeysPressed({"space"}) : /\ "space" \in taps /\ pucks' = {} /\ throw' = 0 /\ pause' = 0 /\ UNCHANGED <<lane, power>> /\ foe' \in Foes
    ELSE IF pause > 0 THEN pause' = pause - 1 /\ UNCHANGED <<pucks, throw, lane, power, foe>>
    ELSE IF throw % 2 = 1 THEN \E c \in 1..Cols, p \in Tries(foe) : Throw(2, c, p)
    ELSE \E taps \in KeysPressed({"left", "right", "up", "down", "space"}) :
         IF "space" \in taps THEN Throw(1, lane, power)
         ELSE /\ lane' = Clamp(lane + (IF "right" \in taps THEN 1 ELSE 0) - (IF "left" \in taps THEN 1 ELSE 0), 1, Cols)
              /\ power' = Clamp(power + (IF "up" \in taps THEN 1 ELSE 0) - (IF "down" \in taps THEN 1 ELSE 0), 1, Rows + 1)
              /\ UNCHANGED <<pucks, throw, pause, foe>>

Ox == 20
Oy == 50
Mid(c, r) == <<Ox + (c - 1) * W + W \div 2, Oy + (r - 1) * W + W \div 2>>
Tint == <<ORANGE, SKYBLUE>>
Disc(c, r, side) == << DrawCircleV(Mid(c, r), 17, Tint[side]), DrawCircleV(Mid(c, r), 10, WHITE), DrawCircleV(Mid(c, r), 6, Tint[side]) >>
Bumper(cell, dir) ==
    LET m == Mid(cell[1], cell[2])
    IN  << DrawCircleV(m, 15, GOLD), DrawCircleV(m, 11, BROWN),
           DrawTriangle(<<m[1] + 7 * dir, m[2]>>, <<m[1] - 5 * dir, m[2] - 7>>, <<m[1] - 5 * dir, m[2] + 7>>, GOLD) >>
Band(a, b, color, points) ==
    << DrawRectangle(Ox, Oy + (a - 1) * W, Cols * W, (b - a + 1) * W, color),
       DrawText(points, Ox + Cols * W + 10, Oy + (a - 1) * W + 10, 24, GOLD) >>
Draw == <<
    ClearBackground(<<24, 24, 48>>),
    DrawRectangle(Ox, Oy, Cols * W, (Rows + 1) * W, <<30, 110, 120>>),
    DrawRectangle(Ox, Oy + Rows * W, Cols * W, W, <<60, 70, 100>>),
    Band(1, 1, <<210, 170, 50>>, 5), Band(2, 3, <<70, 160, 150>>, 3), Band(4, 5, <<50, 130, 135>>, 1),
    DrawText("the edge", Ox, Oy - 24, 18, RED),
    {Bumper(c, 1) : c \in Rights}, {Bumper(c, -1) : c \in Lefts},
    {Smooth(<<"puck", p[1]>>, 300, Disc(p[3], p[4], p[2])) : p \in pucks},
    IF Over \/ throw % 2 = 1 THEN <<>>
    ELSE << Smooth("aim", 80, DrawRectangleLinesEx(Rectangle(Ox + (lane - 1) * W, Oy + (Max(1, Rows + 1 - power) - 1) * W, W, W), 3, IF power > Rows THEN RED ELSE WHITE)),
            Smooth("ghost", 80, Disc(lane, Rows + 1, 1)),
            IF power > Rows THEN DrawText("too hard", Ox + 4, Oy + 4, 16, RED) ELSE <<>> >>,
    DrawText(<<"you", Score(1)>>, Ox + Cols * W + 60, 60, 28, ORANGE),
    DrawText(<<foe, Score(2)>>, Ox + Cols * W + 60, 100, 28, SKYBLUE),
    DrawText(<<"throw", Min(throw \div 2 + 1, Rounds), "of", Rounds>>, Ox + Cols * W + 60, 150, 20, LIGHTGRAY),
    DrawText("arrows aim", Ox + Cols * W + 60, 200, 16, GRAY), DrawText("space throws", Ox + Cols * W + 60, 222, 16, GRAY),
    IF Over THEN DrawTextCentered(IF Won THEN "you win! space" ELSE IF Lost THEN "they win. space" ELSE "a draw. space", Ox + (Cols * W) \div 2, 12, 24, WHITE) ELSE <<>>
  >>
Sound   == IF throw' > throw /\ Cardinality(pucks') <= Cardinality(pucks) THEN PlayToneEx("square", 300, 80, 200, 60)
           ELSE IF throw' > throw THEN PlayToneEx("triangle", 200, 90, 150, 70) ELSE <<>>
Effects == IF throw' > throw /\ Cardinality(pucks') <= Cardinality(pucks) THEN Shake(6, 250) ELSE <<>>

OnTheTable == \A p \in pucks : p[3] \in 1..Cols /\ p[4] \in 1..Rows
OneToACell == Cardinality({<<p[3], p[4]>> : p \in pucks}) = Cardinality(pucks)
NotTooLong == throw <= 2 * Rounds
=============================================================================
