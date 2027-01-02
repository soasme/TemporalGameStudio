------------------------------ MODULE Lantern -------------------------------
(* Two on one keyboard: arrows carry the lantern, W A S D walks in its light. *)
EXTENDS Studio, Grid

CONSTANT Map
VARIABLES lamp, shade,   \* where each stands, as a cell
          open           \* the door, once both have stood on their plates
vars == <<lamp, shade, open>>

Glow == 2        \* how many cells the lantern lights
Px   == 40

\* # wall, . floor, a the lantern, b the shade, p its plate, q the shade's plate, c a crack, D the door, e the way out
Big   == << "################", "#ab....#.......#", "#......#...p...#", "###.####.#######",
            "#..............#", "######.#######.#", "#...qc.#.......#", "##############D#", "#e.............#" >>
Small == << "##########", "#ab.pcq..#", "###D######", "#....e...#", "##########" >>

Cols   == Len(Map[1])
Rows   == Len(Map)
Window == [title |-> "Lantern", width |-> Cols * Px, height |-> Rows * Px + 40, tps |-> 8]

Spot(ch) == CHOOSE c \in CellsWith(Map, {ch}) : TRUE
Walls    == CellsWith(Map, {"#"})
Cracks   == CellsWith(Map, {"c"})
Shut     == IF open THEN {} ELSE {Spot("D")}
Wasd     == [w |-> "up", a |-> "left", s |-> "down", d |-> "right"]
Ground   == Cells(Cols, Rows) \ Walls
Lit(l)   == {c \in Cells(Cols, Rows) : Steps(l, c) <= Glow}
Won      == open /\ lamp = Spot("e") /\ shade = Spot("e")

Init  == lamp = Spot("a") /\ shade = Spot("b") /\ open = FALSE
Begin == lamp' = Spot("a") /\ shade' = Spot("b") /\ open' = FALSE

\* Where one can go: to a cell beside, if it is allowed. With none, it stays.
Goes(at, ways, allowed) ==
    LET to == {Vector2Add(at, Toward[d]) : d \in ways} \cap allowed
    IN  IF to = {} THEN {at} ELSE to

Next ==
    \E keys \in KeysDown(DOMAIN Toward \cup DOMAIN Wasd \cup {"space"}) :
        IF Won THEN "space" \in keys /\ Begin
        ELSE \E l \in Goes(lamp, keys \cap DOMAIN Toward, (Ground \ Cracks) \ Shut) :
             \E s \in Goes(shade, {Wasd[k] : k \in keys \cap DOMAIN Wasd}, (Ground \ Shut) \cap Lit(l)) :
                 /\ lamp' = l /\ shade' = s
                 /\ open' = (open \/ (l = Spot("p") /\ s = Spot("q")))

Mix(a, b, f) == [i \in 1..3 |-> a[i] + (((b[i] - a[i]) * f) \div 100)]
Tile(c) ==
    LET d == Steps(lamp, c)  f == IF d <= Glow THEN 100 - 25 * d ELSE 0
        r == CellRec(c, Px)
    IN  <<DrawRectangleRec(r, IF c \in Walls THEN Mix(<<20, 18, 32>>, <<120, 100, 140>>, f) ELSE Mix(<<12, 12, 24>>, <<200, 170, 110>>, f)),
          IF c \in Cracks /\ f > 0 THEN DrawRectangle(r.x + 6, r.y + 17, Px - 12, 6, BLACK) ELSE <<>>>>
Thing(c) ==
    LET x == CellRec(c, Px).x + 20  y == CellRec(c, Px).y + 20
    IN  CASE c = Spot("p") -> DrawCircleLines(x, y, 13, GOLD)
          [] c = Spot("q") -> DrawCircleLines(x, y, 13, VIOLET)
          [] c = Spot("e") -> DrawPoly(<<x, y>>, 5, 13, 0, LIME)
          [] c = Spot("D") -> IF open THEN DrawRectangleLines(x - 14, y - 20, 28, 40, BROWN) ELSE DrawRectangle(x - 14, y - 20, 28, 40, BROWN)
          [] OTHER -> <<>>
Ghost == << "..ppp..", ".ppppp.", ".pwpwp.", ".ppppp.", ".ppppp.", ".p.p.p." >>
Draw == <<
    ClearBackground(BLACK),
    {Tile(c) : c \in Cells(Cols, Rows)},
    {Thing(c) : c \in Lit(lamp) \ Walls},
    Smooth("glow", 100, DrawCircleGradient(CellRec(lamp, Px).x + 20, CellRec(lamp, Px).y + 20, (Glow + 1) * Px, <<255, 220, 120, 70>>, <<255, 220, 120, 0>>)),
    Smooth("lamp", 100, DrawCircle(CellRec(lamp, Px).x + 20, CellRec(lamp, Px).y + 20, 9, GOLD)),
    Smooth("shade", 100, DrawPixels(Ghost, CellRec(shade, Px).x + 6, CellRec(shade, Px).y + 8, 4, [p |-> <<190, 160, 255>>, w |-> BLACK])),
    DrawTextCentered(IF Won THEN "both out! space: again" ELSE IF open THEN "the door is open" ELSE "arrows: lantern.  w a s d: shade, in the light",
                     (Cols * Px) \div 2, Rows * Px + 10, 20, RAYWHITE)
  >>
Sound   == IF open' /\ ~open THEN PlayToneEx("sine", 300, 700, 300, 70) ELSE <<>>
Effects == IF open' /\ ~open THEN Flash(<<255, 220, 120>>, 300) ELSE <<>>

InTheLevel == lamp \notin Walls /\ shade \notin Walls /\ lamp \notin Cracks
TheDoorHolds == ~open => Spot("D") \notin {lamp, shade}
=============================================================================
