------------------------------ MODULE Physics -------------------------------
(***************************************************************************)
(* Moving a rectangle among others it cannot enter. EXTENDS Studio,        *)
(* Physics. `solids` is a set of rectangles; for speed give only those     *)
(* that are near, as with CellsUnder of Grid.                              *)
(*                                                                         *)
(* It never tunnels, however fast, and never ends inside a solid that it   *)
(* did not start in: tests/PhysicsTest.tla has the checker try every case. *)
(***************************************************************************)
EXTENDS Studio

-----------------------------------------------------------------------------
(* Moving, and stopping.                                                   *)

LOCAL Least(S)    == CHOOSE a \in S : \A b \in S : a <= b
LOCAL Greatest(S) == CHOOSE a \in S : \A b \in S : a >= b

\* A rectangle, moved sideways by dx, or as far as the first solid in the way.
MoveX(rec, dx, solids) ==
    LET level == {s \in solids : s.y < rec.y + rec.height /\ rec.y < s.y + s.height}
        right == {s.x - rec.width : s \in {s \in level : s.x >= rec.x + rec.width}}
        left  == {s.x + s.width   : s \in {s \in level : s.x + s.width <= rec.x}}
    IN  [rec EXCEPT !.x = IF dx > 0 THEN Least(right \cup {rec.x + dx})
                          ELSE IF dx < 0 THEN Greatest(left \cup {rec.x + dx}) ELSE @]

\* The same, up or down.
MoveY(rec, dy, solids) ==
    LET level == {s \in solids : s.x < rec.x + rec.width /\ rec.x < s.x + s.width}
        below == {s.y - rec.height : s \in {s \in level : s.y >= rec.y + rec.height}}
        above == {s.y + s.height   : s \in {s \in level : s.y + s.height <= rec.y}}
    IN  [rec EXCEPT !.y = IF dy > 0 THEN Least(below \cup {rec.y + dy})
                          ELSE IF dy < 0 THEN Greatest(above \cup {rec.y + dy}) ELSE @]

\* Both: sideways, then up or down, so that it slides along walls and floors.
Move(rec, velocity, solids) == MoveY(MoveX(rec, velocity[1], solids), velocity[2], solids)

\* Is it in one of them?
Overlaps(rec, solids) == \E s \in solids : CheckCollisionRecs(rec, s)
\* Does it stand on one of them?
OnFloor(rec, solids)  == Overlaps([rec EXCEPT !.y = @ + 1], solids)
=============================================================================
