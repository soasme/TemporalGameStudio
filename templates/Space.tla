------------------------------- MODULE Space --------------------------------
(* A ball to roll about in 3D, and stars to take. The camera follows.      *)
EXTENDS Studio, Grid

Level == <<
    "############",
    "#@   #   * #",
    "#    #     #",
    "#  *   ##  #",
    "#      ##  #",
    "###        #",
    "#    *   * #",
    "############" >>

VARIABLES ball, stars
vars == <<ball, stars>>

High   == 700        \* the camera, over the ball
Lens   == 45         \* degrees: more is wider
Window == [title |-> "Space", width |-> 640, height |-> 400, tps |-> 8]
Walls  == CellsWith(Level, {"#"})
Won    == stars = {}
Init   == ball = (CHOOSE c \in CellsWith(Level, {"@"}) : TRUE) /\ stars = CellsWith(Level, {"*"})

Next ==
    \E keys \in KeysDown(DOMAIN Toward) :
        /\ ball' = LET dx == (IF "right" \in keys THEN 1 ELSE 0) - (IF "left" \in keys THEN 1 ELSE 0)
                       dy == (IF "down" \in keys THEN 1 ELSE 0) - (IF "up" \in keys THEN 1 ELSE 0)
                       across == <<ball[1] + dx, ball[2]>>
                       at     == IF across \in Walls THEN ball ELSE across
                       along  == <<at[1], at[2] + dy>>
                   IN  IF along \in Walls THEN at ELSE along
        /\ stars' = stars \ {ball'}

\* A cell is 100 by 100 on the ground: x goes right, y goes up, z comes towards you.
At(c, y) == <<c[1] * 100, y, c[2] * 100>>
Camera   == Camera3D(Vector3Add(At(ball, 0), <<0, High, 700>>), At(ball, 0), <<0, 1, 0>>, Lens, CAMERA_PERSPECTIVE)

Draw == <<
    ClearBackground(<<30, 40, 80>>),
    SmoothMode3D("camera", 300, Camera, <<
        DrawPlane(<<650, 0, 450>>, <<1200, 800>>, DARKGREEN),
        {DrawCube(At(c, 50), 100, 100, 100, BEIGE) : c \in Walls},
        {Animation(150, [i \in 1..6 |-> Turn3D(At(s, 0), <<0, 1, 0>>, i * 15, DrawCube(At(s, 40), 40, 40, 40, GOLD))]) : s \in stars},
        Smooth("ball", 125, DrawSphere(At(ball, 45), 45, RED)) >>),
    DrawText(IF Won THEN "all of them!" ELSE "stars left: " \o ToString(Cardinality(stars)), 12, 12, 20, WHITE)
  >>
Sound == IF stars' # stars THEN PlayToneEx("sine", 600, 1200, 150, 80) ELSE <<>>

NotInAWall == ball \notin Walls
=============================================================================
