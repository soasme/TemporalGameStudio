---------------------------- MODULE PhysicsTest -----------------------------
(* Every small rectangle, sent every way, among every two solids.          *)
EXTENDS Studio, Physics, Grid

VARIABLES rec, velocity, solids, to
N == 6
Recs(sizes) == {Rectangle(x, y, w, h) : x \in 0..N, y \in 0..N, w \in sizes, h \in sizes}

Init ==
    /\ rec \in {r \in Recs({1, 2}) : r.x = 3 /\ r.y = 3}
    /\ velocity \in (-4..4) \X (-4..4)
    /\ solids \in {{Rectangle(2, y, 1, 2), s} : y \in {1, 5}, s \in Recs({1, 3})}
    /\ ~Overlaps(rec, solids)
    /\ to = rec
Next == to = rec /\ to' = Move(rec, velocity, solids) /\ UNCHANGED <<rec, velocity, solids>>

Toward1(a, b, d) == \/ d >= 0 /\ b \in a..a+d
                    \/ d <= 0 /\ b \in a+d..a
NeverInside   == ~Overlaps(to, solids)
NeverTooFar   == Toward1(rec.x, to.x, velocity[1]) /\ Toward1(rec.y, to.y, velocity[2])
SameSize      == to.width = rec.width /\ to.height = rec.height
\* It stops short only where one step more would be into a solid; and there is no solid on the way it went.
StopsForAWall ==
    LET s == Rectangle(Min(rec.x, to.x), rec.y, rec.width + Abs(to.x - rec.x), rec.height)
        d == Rectangle(to.x, Min(rec.y, to.y), rec.width, rec.height + Abs(to.y - rec.y))
    IN  /\ ~Overlaps(s, solids) /\ ~Overlaps(d, solids)
        /\ to = rec \/ to.y = rec.y + velocity[2] \/ Overlaps([to EXCEPT !.y = @ + Sign(velocity[2])], solids)
        /\ to = rec \/ to.x = rec.x + velocity[1] \/ Overlaps([to EXCEPT !.y = rec.y, !.x = @ + Sign(velocity[1])], solids)

\* Grid, where a cell or two says it all.
ASSUME /\ CellsUnder(Rectangle(7, 8, 2, 8), 8) = {<<1, 2>>, <<2, 2>>}
       /\ \A c \in Cells(3, 3) : CellsUnder(CellRec(c, 5), 5) = {c} /\ CellAt(<<c[1] * 5 - 1, c[2] * 5 - 5>>, 5) = c
       /\ CellsWith(<<"#. ", ".#.">>, {"."}) = {<<2, 1>>, <<1, 2>>, <<3, 2>>}
       /\ Reachable({<<1, 1>>}, CellsWith(<<"..#", "#.#", "#.#", "##.">>, {"."})) = {<<1, 1>>, <<2, 1>>, <<2, 2>>, <<2, 3>>}
       /\ Cardinality(Around(<<2, 2>>)) = 8 /\ \A c \in Beside(<<2, 2>>) : Steps(c, <<2, 2>>) = 1
       /\ {<<2 + Toward[k][1], 2 + Toward[k][2]>> : k \in DOMAIN Toward} = Beside(<<2, 2>>)
=============================================================================
