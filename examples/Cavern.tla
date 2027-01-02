------------------------------- MODULE Cavern -------------------------------
(* Take every gem, then the door. The checker has finished every level, and
   the time to beat is the shortest there is:

       tgstudio solve --each Cavern.tla                                      *)
EXTENDS Studio, Grid, Physics

CONSTANTS Starts,   \* the levels to start from: all of them, to check that each can be done
          Keys

VARIABLES level,
          man,      \* a rectangle
          v,        \* how fast he falls, in halves of a unit a tick
          gems,     \* the cells of those still to take
          ticks,    \* since the level began
          phase     \* "play", "done" (jump still held from playing) or "next"
vars == <<level, man, v, gems, ticks, phase>>

\* # rock   ^ spikes   * gem   D door   @ start
Levels == <<
  << "                    ",
     "                    ",
     "                 *  ",
     "               #### ",
     "                    ",
     "          ##        ",
     "    *               ",
     "   ###  ##        D ",
     "                 ###",
     "@            *      ",
     "####################" >>,
  << "                    ",
     "  *              D  ",
     " ###          ##### ",
     "                    ",
     "     ##   *         ",
     "         ###        ",
     "              ##    ",
     "  ###               ",
     "       #          * ",
     "@   #  #^^^^^^^#^^# ",
     "####################" >>,
  << "D        #        * ",
     "###      #       ###",
     "    #^   #   #      ",
     "    ##       #      ",
     "        ^^   #   #  ",
     " ##    ####  #      ",
     "             #     #",
     "   #   #     #  #   ",
     " *           #      ",
     "^#^^#^^^^^#  *   @  ",
     "####################" >>,
  << "        *           ",
     "                    ",
     "  #   ###  ## #  ## ",
     "  #          ##     ",
     "# #   ^      #    # ",
     "  #  ####    #  *   ",
     "* #          ## ##  ",
     "##                  ",
     "      ## ##      #  ",
     " @   ### ###^^^##  D",
     "########*###########" >> >>

\* The shortest possible, in ticks. Cavern.test holds them to what the checker finds.
Best == <<98, 128, 125, 178>>

\* A tile is 4 units across, and a unit is Scale pixels. That is coarse, to give the
\* checker fewer places to think of; Smooth keeps it from showing.
Tile   == 4
Scale  == 8
Cols   == 20
Rows   == 11
Window == [title |-> "Cavern", width |-> Cols * Tile * Scale, height |-> (Rows + 1) * Tile * Scale, tps |-> 20]
Px     == Tile * Scale

Per(chars) == [l \in DOMAIN Levels |-> CellsWith(Levels[l], chars)]
Open   == Per({" ", "^", "*", "D", "@"})    \* where there is no rock. Outside the level is rock.
Spikes == Per({"^"})
Gems   == Per({"*"})
Door   == Per({"D"})

Man(l) == LET c == CHOOSE c \in Cells(Cols, Rows) : c \in CellsWith(Levels[l], {"@"})
          IN  Rectangle((c[1] - 1) * Tile, c[2] * Tile - 3, 3, 3)

Begin(l) == [level |-> l, man |-> Man(l), v |-> 0, gems |-> Gems[l], ticks |-> 0, phase |-> "play"]
Init == \E l \in Starts :
    /\ level = l /\ man = Man(l) /\ v = 0 /\ gems = Gems[l] /\ ticks = 0 /\ phase = "play"
Won  == phase # "play"      \* what `solve` looks for: a level done

-----------------------------------------------------------------------------
Jump == -6      \* three tiles high
Fall == 6       \* and no faster than this
Hop  == -2      \* what is left of a jump when the key is let go

\* The rock near a rectangle.
Rock(rec) ==
    {CellRec(c, Tile) : c \in CellsUnder(Rectangle(rec.x - 3, rec.y - 3, rec.width + 6, rec.height + 6), Tile) \ Open[level]}

Restart(l) ==
    /\ level' = l /\ man' = Man(l) /\ v' = 0 /\ gems' = Gems[l] /\ ticks' = 0 /\ phase' = "play"

Play(down) ==
    LET jump  == "up" \in down \/ "space" \in down
        rock  == Rock(man)
        floor == v >= 0 /\ OnFloor(man, rock)
        fall  == IF floor THEN IF jump THEN Jump ELSE 0
                 ELSE Min(Fall, 1 + IF jump THEN v ELSE Max(v, Hop))
        dx    == (IF "right" \in down THEN 1 ELSE 0) - (IF "left" \in down THEN 1 ELSE 0)
        dy    == fall \div 2
        to    == Move(man, <<dx, dy>>, rock)
        under == CellsUnder(to, Tile)
        left  == gems \ under
    IN  IF under \cap Spikes[level] # {} THEN Restart(level)
        ELSE /\ man' = to
             /\ v' = IF to.y = man.y + dy THEN fall ELSE 0
             /\ gems' = left
             /\ ticks' = ticks + 1
             /\ phase' = IF left = {} /\ under \cap Door[level] # {} THEN "done" ELSE "play"
             /\ UNCHANGED level

\* Let go of the jump key, and press it again, for the next level.
Rest(down) ==
    LET jump == "up" \in down \/ "space" \in down
    IN  IF jump /\ phase = "next" THEN Restart((level % Len(Levels)) + 1)
        ELSE /\ phase' = IF jump THEN phase ELSE "next"
             /\ UNCHANGED <<level, man, v, gems, ticks>>

Next ==
    \E down \in KeysDown(Keys) : IF phase = "play" THEN Play(down) ELSE Rest(down)

\* What the checker plays: a level, to its end.
OneLevel == \E down \in KeysDown(Keys) : phase = "play" /\ Play(down)

Spec == Init /\ [][Next]_vars

-----------------------------------------------------------------------------
Seconds(t) == ToString(t \div 20) \o "." \o ToString((t % 20) \div 2)

Gem(c) == LET x == (c[1] - 1) * Px + 16  y == (c[2] - 1) * Px + 16
          IN  Animation(140, <<DrawPoly(<<x, y>>, 4, 11, 0, SKYBLUE), DrawPoly(<<x, y - 1>>, 4, 11, 0, WHITE),
                               DrawPoly(<<x, y - 2>>, 4, 11, 0, SKYBLUE), DrawPoly(<<x, y - 1>>, 4, 11, 0, SKYBLUE)>>)
Spike(c) == LET x == (c[1] - 1) * Px  y == c[2] * Px
            IN  {DrawTriangle(<<x + i, y - 18>>, <<x + i - 8, y>>, <<x + i + 8, y>>, LIGHTGRAY) : i \in {8, 24}}
Him == LET x == man.x * Scale  y == man.y * Scale
       IN  << DrawRectangleRounded(Rectangle(x, y, 24, 24), 45, 6, GOLD),
              DrawRectangle(x + 6, y + 8, 4, 7, BLACK), DrawRectangle(x + 14, y + 8, 4, 7, BLACK) >>

Draw == <<
    ClearBackground(<<28, 24, 38>>),
    {LET r == CellRec(c, Px) IN DrawRectangleRec(r, <<82, 70, 104>>) : c \in Cells(Cols, Rows) \ Open[level]},
    {LET r == CellRec(c, Px) IN DrawRectangle(r.x, r.y, Px, 5, <<128, 112, 156>>) :
        c \in {c \in Cells(Cols, Rows) \ Open[level] : <<c[1], c[2] - 1>> \in Open[level]}},
    {Spike(c) : c \in Spikes[level]},
    {LET r == CellRec(c, Px)
     IN  << DrawRectangleRounded(Rectangle(r.x + 4, r.y, 24, Px), 40, 6, IF gems = {} THEN LIME ELSE DARKGRAY),
            DrawCircle(r.x + 22, r.y + 18, 2, BLACK) >> : c \in Door[level]},
    {Gem(c) : c \in gems},
    Smooth(<<"man", level>>, 50, Him),
    DrawText("level " \o ToString(level), 8, Rows * Px + 7, 20, LIGHTGRAY),
    DrawText("time " \o Seconds(ticks), 200, Rows * Px + 7, 20, IF Won THEN GOLD ELSE LIGHTGRAY),
    DrawText("best possible " \o Seconds(Best[level]), 400, Rows * Px + 7, 20, GRAY),
    IF Won THEN DrawTextCentered("done!  jump for the next", (Cols * Px) \div 2, 3 * Px, 30, RAYWHITE) ELSE <<>>
  >>

Died == phase = "play" /\ ticks' = 0
Sound ==
    IF Died THEN PlayTone(110, 250)
    ELSE IF phase = "play" /\ phase' = "done" THEN <<PlayTone(660, 300), PlayTone(880, 300)>>
    ELSE IF gems' # gems /\ level' = level THEN PlayTone(990, 80)
    ELSE IF v' = Jump THEN PlayTone(330, 50)
    ELSE <<>>

\* Four chords, broken into notes, and quieter while the level is done.
Chord(a, b, c, d) == <<MidiNote(a), MidiNote(b), MidiNote(c), MidiNote(d), MidiNote(c), MidiNote(b)>>
Tune  == Chord(45, 57, 60, 64) \o Chord(43, 55, 59, 62) \o Chord(41, 53, 57, 60) \o Chord(43, 55, 59, 64)
Music == PlayTune(Tune, 170, "triangle", IF Won THEN 10 ELSE 30)

Effects ==
    IF Died THEN <<Shake(8, 250), Burst(<<man.x * Scale + 12, man.y * Scale + 12>>, 30, GOLD, 220, 500)>>
    ELSE IF level' = level THEN {Burst(<<c[1] * Px - 16, c[2] * Px - 16>>, 14, SKYBLUE, 160, 400) : c \in gems \ gems'}
    ELSE <<>>

-----------------------------------------------------------------------------
NotInRock  == ~Overlaps(man, Rock(man))
InTheLevel == man.x \in 0..Cols * Tile - 3 /\ man.y \in 0..Rows * Tile - 3
NeverFasterThanBest == Won => ticks >= Best[level]

\* The checker need not tell apart times.
Position == <<level, man, v, gems, phase>>
=============================================================================
