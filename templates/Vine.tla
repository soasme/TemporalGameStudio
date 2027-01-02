------------------------------- MODULE Vine ---------------------------------
(* A vine that keeps growing and gets longer by drinking dew. Space cuts. *)
EXTENDS Studio, Grid

CONSTANTS Level,     \* # is a thorn, . is open ground, @ is where the vine starts
          Goal       \* how long it must be
VARIABLES vine,      \* its cells, head first
          way,       \* the way it grows: "left", "right", "up" or "down"
          dew        \* the cell of the one drop there is
vars == <<vine, way, dew>>

Px     == 40
Wide   == Len(Level[1]) * Px
High   == Len(Level) * Px
Cut    == 2          \* how many cells of tail a cut takes off
Window == [title |-> "Vine", width |-> Wide, height |-> High + 30, tps |-> 6]
Ground == CellsWith(Level, {".", "@"})
Start  == CHOOSE c \in CellsWith(Level, {"@"}) : TRUE
Won    == Len(vine) >= Goal

Small == << "@...#", ".#...", ".....", "....." >>
Big   == << "@.........#...", "..##......#...", "..#....##.....", "......#...##..", ".###..#.......", ".....##..###..", "..#.......#...", "..#..####.....", "..............", "#...##....#..." >>

Init == vine = <<Start>> /\ way = "right" /\ dew \in Ground \ {Start}

\* It never turns back on itself. Into a thorn or into itself it does not go: it waits.
Grow(keys) ==
    LET back == IF Len(vine) > 1 THEN {k \in DOMAIN Toward : Vector2Add(vine[1], Toward[k]) = vine[2]} ELSE {}
        ok   == keys \ back
    IN  \E h \in IF ok = {} THEN {way} ELSE ok :
        LET to   == Vector2Add(vine[1], Toward[h])
            more == <<to>> \o vine
        IN  /\ way' = h
            /\ IF to \notin Ground \/ to \in Range(vine) THEN UNCHANGED <<vine, dew>>
               ELSE IF to = dew THEN vine' = more /\ dew' \in Ground \ Range(more)
               ELSE vine' = <<to>> \o SubSeq(vine, 1, Len(vine) - 1) /\ UNCHANGED dew

\* A cut takes the tail off, but the head stays. It is the way out of a coil or a dead end.
Snip == vine' = SubSeq(vine, 1, Max(1, Len(vine) - Cut)) /\ UNCHANGED <<way, dew>>

Next ==
    \E keys \in KeysDown(DOMAIN Toward), taps \in KeysPressed({"space"}) :
        IF Won THEN "space" \in taps /\ vine' = <<Start>> /\ way' = "right" /\ dew' \in Ground \ {Start}
        ELSE IF "space" \in taps THEN Snip
        ELSE Grow(keys)

At(c) == <<c[1] * Px - Px \div 2, c[2] * Px - Px \div 2>>
Draw == <<
    ClearBackground(<<22, 40, 28>>),
    {DrawRectangleRec(CellRec(c, Px), <<30, 56, 38>>) : c \in Ground},
    {DrawTriangle(<<At(c)[1], At(c)[2] - 15>>, <<At(c)[1] - 13, At(c)[2] + 12>>, <<At(c)[1] + 13, At(c)[2] + 12>>, MAROON) : c \in CellsWith(Level, {"#"})},
    Smooth("dew", 100, DrawCircleV(At(dew), 9, SKYBLUE)),
    DrawCircleV(<<At(dew)[1] - 3, At(dew)[2] - 3>>, 3, WHITE),
    {DrawCircleV(At(vine[i]), 16 - (7 * (i - 1)) \div Len(vine), IF i = 1 THEN LIME ELSE GREEN) : i \in DOMAIN vine},
    DrawText(<<"length", Len(vine), "of", Goal>>, 10, High + 5, 20, WHITE),
    IF Won THEN DrawTextCentered("space to grow again", Wide \div 2, High \div 2, 20, WHITE) ELSE <<>>
  >>
Sound   == IF Len(vine') > Len(vine) THEN PlayTone(880, 90)
           ELSE IF Len(vine') < Len(vine) /\ ~Won THEN PlayToneEx("noise", 900, 200, 120, 50) ELSE <<>>
Effects == IF Len(vine') > Len(vine) THEN Burst(At(dew), 10, SKYBLUE, 120, 400)
           ELSE IF Len(vine') < Len(vine) /\ ~Won THEN {Burst(At(vine[i]), 5, BROWN, 90, 400) : i \in Len(vine') + 1 .. Len(vine)}
           ELSE <<>>

InTheGarden == Range(vine) \subseteq Ground /\ Cardinality(Range(vine)) = Len(vine) /\ Len(vine) <= Goal
DewIsFree   == dew \in Ground /\ dew \notin Range(vine)
=============================================================================
