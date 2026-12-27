----------------------------- MODULE Platformer -----------------------------
(* Run, jump, take the coins, reach the flag.                              *)
EXTENDS Studio, Grid, Physics

\* # rock   o coin   ^ spikes   F flag   @ start
Level == <<
    "                    ",
    "              o     ",
    "             ###    ",
    "                    ",
    "      o  ##         ",
    "     ###          F ",
    "                 ###",
    "@  ##    ^^  ##     ",
    "####################" >>

VARIABLES man,      \* a rectangle, in units: a cell is 4 by 4
          v,        \* how fast he falls, in halves of a unit a tick
          coins, done
vars == <<man, v, coins, done>>

Jump   == 6         \* how fast he leaves the ground: 6 is three cells high
Speed  == 1         \* to the sides, in units a tick
Cell   == 4
Zoom   == 8         \* pixels to a unit
Px     == Cell * Zoom
Cols   == Len(Level[1])
Rows   == Len(Level)
Window == [title |-> "Platformer", width |-> Cols * Px, height |-> Rows * Px, tps |-> 20]
Rock   == CellsWith(Level, {"#"})
Spikes == CellsWith(Level, {"^"})
Flag   == CellsWith(Level, {"F"})
Won    == done

Begin == LET r == CellRec(CHOOSE c \in CellsWith(Level, {"@"}) : TRUE, Cell) IN Rectangle(r.x, r.y + 1, 3, 3)
Init  == man = Begin /\ v = 0 /\ coins = CellsWith(Level, {"o"}) /\ done = FALSE

\* The rock near him, and what is outside the level.
Near == LET far   == Max(Cell, Max(Speed, Jump))
            reach == Rectangle(man.x - far, man.y - far, 3 + 2 * far, 3 + 2 * far)
        IN  {CellRec(c, Cell) : c \in {c \in CellsUnder(reach, Cell) : c \in Rock \/ c \notin Cells(Cols, Rows)}}

Tick(keys) ==
    LET floor == v >= 0 /\ OnFloor(man, Near)
        fall  == IF floor THEN IF "up" \in keys THEN -Jump ELSE 0
                 ELSE Min(6, 1 + IF "up" \in keys THEN v ELSE Max(v, -2))    \* let go, and it is lower
        dx    == Speed * ((IF "right" \in keys THEN 1 ELSE 0) - (IF "left" \in keys THEN 1 ELSE 0))
        to    == Move(man, <<dx, fall \div 2>>, Near)
        under == CellsUnder(to, Cell)
    IN  IF under \cap Spikes # {}
        THEN man' = Begin /\ v' = 0 /\ coins' = CellsWith(Level, {"o"}) /\ UNCHANGED done
        ELSE /\ man' = to
             /\ v' = IF to.y = man.y + (fall \div 2) THEN fall ELSE 0
             /\ coins' = coins \ under
             /\ done' = (coins' = {} /\ under \cap Flag # {})

Next == ~done /\ \E keys \in KeysDown({"left", "right", "up"}) : Tick(keys)

Middle(c) == <<(c[1] - 1) * Px + Px \div 2, (c[2] - 1) * Px + Px \div 2>>
Draw == <<
    ClearBackground(SKYBLUE),
    {DrawRectangleRec(CellRec(c, Px), BROWN) : c \in Rock},
    {DrawTriangle(<<Middle(c)[1], c[2] * Px - 20>>, <<(c[1] - 1) * Px, c[2] * Px>>, <<c[1] * Px, c[2] * Px>>, GRAY) : c \in Spikes},
    {DrawCircleV(Middle(c), 9, GOLD) : c \in coins},
    {DrawRectangle((c[1] - 1) * Px + 6, (c[2] - 1) * Px, 20, 14, IF coins = {} THEN RED ELSE GRAY) : c \in Flag},
    {DrawRectangle((c[1] - 1) * Px + 4, (c[2] - 1) * Px, 3, Px, DARKGRAY) : c \in Flag},
    Smooth("man", 50, DrawRectangleRounded(Rectangle(man.x * Zoom, man.y * Zoom, 24, 24), 40, 6, DARKBLUE)),
    IF done THEN DrawTextCentered("there!", (Cols * Px) \div 2, 40, 40, WHITE) ELSE <<>>
  >>
Sound   == IF coins' # coins THEN PlayTone(990, 80) ELSE IF v' = -Jump THEN PlayToneEx("square", 200, 400, 80, 50) ELSE <<>>
Effects == {Burst(Middle(c), 12, GOLD, 150, 300) : c \in coins \ coins'}

NotInRock == ~Overlaps(man, Near)
=============================================================================
