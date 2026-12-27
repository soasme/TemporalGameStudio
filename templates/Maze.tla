-------------------------------- MODULE Maze --------------------------------
(* From your own eyes, in 3D: find the key, then the door. Left and right  *)
(* turn, up and down walk.                                                 *)
EXTENDS Studio, Grid

Level == <<
    "###########",
    "#@  #   #k#",
    "### # # # #",
    "#   # #   #",
    "# ### #####",
    "#     #  D#",
    "# ##### ###",
    "#         #",
    "###########" >>

VARIABLES at, facing, key, out
vars == <<at, facing, key, out>>

Lens   == 65         \* degrees: more is wider
Window == [title |-> "Maze", width |-> 640, height |-> 400, tps |-> 30]
Walls  == CellsWith(Level, {"#"})
Keys   == CellsWith(Level, {"k"})
Door   == CellsWith(Level, {"D"})
Won    == out
\* The ways to face, clockwise.
Way    == <<Toward["up"], Toward["right"], Toward["down"], Toward["left"]>>
Init   == at = (CHOOSE c \in CellsWith(Level, {"@"}) : TRUE) /\ facing = 2 /\ key = FALSE /\ out = FALSE

Next ==
    \E taps \in KeysPressed(DOMAIN Toward) :
        LET ahead == IF "up" \in taps THEN 1 ELSE IF "down" \in taps THEN -1 ELSE 0
            to    == <<at[1] + ahead * Way[facing][1], at[2] + ahead * Way[facing][2]>>
            shut  == Walls \cup (IF key THEN {} ELSE Door)
        IN  /\ ~out /\ taps # {}
            /\ at' = IF to \in shut THEN at ELSE to
            /\ facing' = Wrap(facing + (IF "right" \in taps THEN 1 ELSE 0) - (IF "left" \in taps THEN 1 ELSE 0), 1, 5)
            /\ key' = (key \/ at' \in Keys)
            /\ out' = (at' \in Door)

\* A cell is 200 by 200, and your eyes are at 100.
In(c, y) == <<c[1] * 200, y, c[2] * 200>>
Eyes == LET w == Way[facing]
        IN  Camera3D(<<at[1] * 200 - w[1] * 60, 110, at[2] * 200 - w[2] * 60>>, <<at[1] * 200 + w[1] * 300, 95, at[2] * 200 + w[2] * 300>>,
                     <<0, 1, 0>>, Lens, CAMERA_PERSPECTIVE)
Paint(c) == IF (c[1] + c[2]) % 2 = 0 THEN <<150, 110, 100>> ELSE <<165, 125, 110>>

Draw == <<
    ClearBackground(<<20, 20, 34>>),
    SmoothMode3D("eyes", 200, Eyes, <<
        DrawPlane(<<1200, 0, 1000>>, <<2400, 2000>>, DARKBROWN),
        {DrawCube(In(c, 100), 200, 200, 200, Paint(c)) : c \in Walls},
        {DrawCube(In(c, 100), 200, 200, 200, IF key THEN LIME ELSE BLUE) : c \in Door},
        IF key THEN <<>>
        ELSE {Animation(90, [i \in 1..12 |-> Turn3D(In(c, 0), <<0, 1, 0>>, i * 30,
                 << DrawCube(In(c, 80), 12, 50, 12, GOLD), DrawSphere(In(c, 115), 18, GOLD), DrawCube(Vector3Add(In(c, 62), <<12, 0, 0>>), 20, 10, 10, GOLD) >>)]) : c \in Keys} >>),
    DrawText(IF out THEN "out!" ELSE IF key THEN "you have the key" ELSE "find the key", 12, 12, 20, WHITE)
  >>
Sound == IF out' THEN PlayToneEx("sine", 300, 900, 400, 80) ELSE IF key' # key THEN PlayToneEx("triangle", 600, 1200, 200, 90)
         ELSE IF at' # at THEN PlayToneEx("noise", 500, 300, 40, 30) ELSE <<>>

NotInAWall == at \notin Walls
=============================================================================
