------------------------------- MODULE Tumble -------------------------------
(* Roll the block to the hole, and in on its end. In space: the state is no
   more than where the block lies, and the picture is worked out from it.
   The last two levels were found by a search for ones that take long.     *)
EXTENDS Studio, Grid

CONSTANTS Starts, Through     \* as in Delve: the levels to begin at, and whether one leads to the next

VARIABLES level,
          block,    \* the cells it lies on: one if it stands, else two
          way,      \* the way it rolled last, or ""
          moves,
          phase     \* "play", "fell" or "in"
vars == <<level, block, way, moves, phase>>

\* # floor   o hole   @ start   = thin floor, which breaks if the block stands on it
Levels == <<
  << "####    ",
     "#@###   ",
     "######  ",
     " #######",
     "   ##o##",
     "    ### " >>,
  << " # # ##  ",
     "= =#=###o",
     " =##=== #",
     "   = ### ",
     "#= #  #  ",
     "@#=#    #" >>,
  << "# #  ####",
     "### #####",
     " ## # ###",
     " # # ## #",
     "@#######o",
     "### # ## " >>,
  << "=  =##=   ",
     "@==## # # ",
     "###### #=#",
     " #=  ###=#",
     "=#== #### ",
     "=    =# = ",
     "   ## ##=o" >> >>

\* The fewest moves there are. Tumble.test holds them to what the checker finds.
Best == <<5, 12, 18, 34>>

Per(chars) == [l \in DOMAIN Levels |-> CellsWith(Levels[l], chars)]
Floor      == Per({"#", "o", "@", "="})
Thin       == Per({"="})
Hole       == Per({"o"})
Begin      == Per({"@"})
Window     == [title |-> "Tumble", width |-> 640, height |-> 400, tps |-> 30]
Won        == phase = "in"

Init ==
    /\ level \in Starts
    /\ block = Begin[level]
    /\ way = "" /\ moves = 0 /\ phase = "play"

-----------------------------------------------------------------------------
Shift(cells, d, n) == {<<c[1] + n * d[1], c[2] + n * d[2]>> : c \in cells}

\* Where it is after rolling. Standing, it falls over two cells. Lying along the way it stands up; across it, it rolls.
Rolled(b, d) ==
    IF Cardinality(b) = 1 THEN Shift(b, d, 1) \cup Shift(b, d, 2)
    ELSE IF Shift(b, d, 1) \cap b = {} THEN Shift(b, d, 1)
    ELSE Shift(b, d, 1) \ b

Holds(b) == b \subseteq Floor[level] /\ ~(Cardinality(b) = 1 /\ b \subseteq Thin[level])

Roll(k) ==
    LET b == Rolled(block, Toward[k])
    IN  /\ block' = b
        /\ way' = k
        /\ moves' = moves + 1
        /\ phase' = IF b = Hole[level] THEN "in" ELSE IF Holds(b) THEN "play" ELSE "fell"
        /\ UNCHANGED level

Enter(l) == level' = l /\ block' = Begin[l] /\ way' = "" /\ moves' = 0 /\ phase' = "play"

Next ==
    \E taps \in KeysPressed(DOMAIN Toward \cup {"space"}) :
        IF phase = "play" THEN \E k \in taps \ {"space"} : Roll(k)
        ELSE /\ "space" \in taps
             /\ Enter(IF phase = "in" /\ Through THEN (level % Len(Levels)) + 1 ELSE level)

\* For the checker: one level, without beginning again.
OneLevel == \E taps \in KeysPressed(DOMAIN Toward) : phase = "play" /\ \E k \in taps : Roll(k)

Spec == Init /\ [][Next]_vars

-----------------------------------------------------------------------------
\* From cells to space, where a cell is 100 by 100, and the level is about the middle.
MidX == (Len(Levels[level][1]) + 1) * 50
MidZ == (Len(Levels[level]) + 1) * 50
At(c, y) == <<c[1] * 100 - MidX, y, c[2] * 100 - MidZ>>

Eye == Camera3D(<<250, 900, 900>>, <<0, 0, 60>>, <<0, 1, 0>>, 40, CAMERA_PERSPECTIVE)

Tile(c) == IF c \in Hole[level] THEN DrawCubeWires(At(c, -10), 96, 20, 96, GOLD)
           ELSE DrawCube(At(c, -10), 96, 20, 96, IF c \in Thin[level] THEN ORANGE
                                                 ELSE IF (c[1] + c[2]) % 2 = 0 THEN LIGHTGRAY ELSE GRAY)

\* The block is two cells tall. Lying down, it is as long as the two cells that it covers.
Low     == IF phase = "play" THEN 0 ELSE -300
Longest == [x |-> 100 * (Cardinality({c[1] : c \in block}) - 1), z |-> 100 * (Cardinality({c[2] : c \in block}) - 1)]
Corner  == CHOOSE c \in block : \A d \in block : c[1] <= d[1] /\ c[2] <= d[2]
Block ==
    LET size == <<Longest.x + 94, IF Cardinality(block) = 1 THEN 194 ELSE 94, Longest.z + 94>>
        at   == Vector3Add(At(Corner, size[2] \div 2 + 3 + Low), <<Longest.x \div 2, 0, Longest.z \div 2>>)
    IN  << DrawCubeV(at, size, RED), DrawCubeWiresV(at, size, MAROON) >>

Draw == <<
    ClearBackground(<<28, 34, 66>>),
    SmoothMode3D("eye", 400, Eye, << {Tile(c) : c \in Floor[level]}, Smooth(<<"block", level>>, 140, Block) >>),
    DrawText("level " \o ToString(level), 12, 12, 20, RAYWHITE),
    DrawText("moves " \o ToString(moves), 12, 36, 20, RAYWHITE),
    DrawText("fewest " \o ToString(Best[level]), 12, 60, 20, GRAY),
    IF phase = "play" THEN <<>>
    ELSE DrawTextCentered(IF Won THEN "in!  space for the next" ELSE "space to try again", 320, 360, 20, GOLD)
  >>

Sound ==
    IF phase' = "in" THEN PlayToneEx("sine", 300, 900, 400, 80)
    ELSE IF phase' = "fell" THEN PlayToneEx("triangle", 400, 60, 500, 100)
    ELSE IF moves' > moves THEN PlayToneEx("noise", 600, 200, 70, 60) ELSE <<>>

Effects == IF phase' = "fell" THEN Shake(6, 250) ELSE <<>>

-----------------------------------------------------------------------------
OneOrTwo    == Cardinality(block) \in 1..2
OnTheFloor  == phase = "play" => Holds(block)
NoneFewer   == Won => moves >= Best[level]

\* The checker need not tell apart how he came there.
Position == <<level, block, phase>>
=============================================================================
