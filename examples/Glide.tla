------------------------------- MODULE Glide --------------------------------
(* On ice you go on until something stops you. Get to the fish.            *)
(*                                                                         *)
(* Nobody drew these levels. With Starts = {0} the game begins on any of   *)
(* thousands of random boards, and                                         *)
(*                                                                         *)
(*     tgstudio levels --cfg Glide.search.cfg --within 8..12 Glide.tla      *)
(*                                                                         *)
(* finds those whose shortest way is as long as you say. The best of each  *)
(* length went into Levels.                                                *)
EXTENDS Studio, Grid, Randomization

CONSTANTS Starts,     \* the levels to begin at, or {0} for random ones
          Boards      \* how many of those

VARIABLES level, rocks, man, side, slides
vars == <<level, rocks, man, side, slides>>

Cols   == 9
Rows   == 7
Px     == 60         \* pixels to a cell
Window == [title |-> "Glide", width |-> Cols * Px, height |-> Rows * Px + 40, tps |-> 30]
Home   == <<1, 1>>
Fish   == <<6, 4>>

Levels == <<
  << "       # ", "    #    ", "#     #  ", "   ## # #", "     #   ", "  #      ", " #   #   " >>,
  << "  #   #  ", "#        ", "       # ", "    #    ", "###  #   ", "   #     ", " #    #  " >>,
  << "    # #  ", "    #   #", "#        ", "   #     ", "         ", "       # ", " # # #  #" >>,
  << "  #  #  #", "         ", " #       ", "#       #", " #     ##", "    #    ", "#       #" >>,
  << "    #   #", "   #   # ", "  #      ", "#     #  ", "         ", "  #      ", " ###     " >>,
  << "  # #   #", "   #  #  ", "#   #  # ", " ##      ", "  #  #   ", "      #  ", "#   #    " >> >>
Best   == <<4, 6, 8, 10, 13, 16>>     \* the fewest slides, says the checker
Rocks  == [l \in 1..Len(Levels) |-> CellsWith(Levels[l], {"#"})]

Won    == man = Fish
Init   == /\ man = Home /\ side = 1 /\ slides = 0
          /\ level \in Starts
          /\ \/ level > 0 /\ rocks = Rocks[level]
             \/ level = 0 /\ rocks \in RandomSetOfSubsets(Boards, 13, Cells(Cols, Rows) \ {Home, Fish})

\* Where he comes to rest.
RECURSIVE Slide(_, _)
Slide(at, d) ==
    LET to == <<at[1] + d[1], at[2] + d[2]>>
    IN  IF at = Fish \/ to \in rocks \/ to \notin Cells(Cols, Rows) THEN at ELSE Slide(to, d)

Next ==
    \E taps \in KeysPressed(DOMAIN Toward \cup {"space"}) :
        IF Won
        THEN /\ "space" \in taps /\ level > 0
             /\ level' = (level % Len(Levels)) + 1 /\ rocks' = Rocks[level'] /\ man' = Home /\ side' = 1 /\ slides' = 0
        ELSE \E k \in taps \ {"space"} :
             /\ man' = Slide(man, Toward[k]) /\ man' # man
             /\ side' = IF k = "left" THEN -1 ELSE IF k = "right" THEN 1 ELSE side
             /\ slides' = slides + 1 /\ UNCHANGED <<level, rocks>>

\* For the checker: one level, without going on to the next.
OneLevel == \E taps \in KeysPressed(DOMAIN Toward) : \E k \in taps :
    ~Won /\ man' = Slide(man, Toward[k]) /\ man' # man /\ slides' = slides + 1 /\ UNCHANGED <<level, rocks, side>>

-----------------------------------------------------------------------------
Penguin == << "...kkkk...", "..kkkkkk..", "..kkwkwk..", "..kkkkoo..", ".kkkwwwk..", "kkkwwwwkk.", "kkkwwwwkk.", "k.kwwwwk.k", "..kwwwwk..", "...oo.oo.." >>
Herring == << "..........", "..........", "b...bbbb..", "bb.bbbbbb.", ".bbbbbbwbb", ".bbbbbbbbb", "bb.bbbbbb.", "b...bbbb..", "..........", ".........." >>
Rock    == << "..........", "....gggg..", "..gglllgg.", ".gglllgggg", ".gllgggggg", "ggggggggdg", "gggggggddg", "ggggdddddg", ".gggddddd.", ".........." >>
Paint   == [k |-> <<24, 28, 48>>, w |-> WHITE, o |-> ORANGE, b |-> <<250, 120, 90>>, g |-> <<110, 126, 160>>, l |-> <<160, 176, 206>>, d |-> <<76, 88, 124>>]

At(c)   == <<(c[1] - 1) * Px, (c[2] - 1) * Px>>
Dot     == Px \div 12
Put(picture, c, way) == DrawPixels(picture, At(c)[1] + Dot, At(c)[2] + Dot, way * Dot, Paint)

Draw == <<
    ClearBackground(<<24, 28, 48>>),
    {DrawRectangle(At(c)[1], At(c)[2], Px, Px, IF (c[1] + c[2]) % 2 = 0 THEN <<206, 232, 246>> ELSE <<196, 225, 242>>) : c \in Cells(Cols, Rows)},
    {Put(Rock, c, 1) : c \in rocks},
    IF Won THEN <<>> ELSE Put(Herring, Fish, 1),
    Smooth(<<"man", level>>, 200, Put(Penguin, man, side)),
    DrawText("level " \o ToString(level), 12, Rows * Px + 11, 20, WHITE),
    DrawText(IF Won THEN "space for the next" ELSE "slides " \o ToString(slides) \o "  of " \o ToString(Best[level]), 300, Rows * Px + 11, 20, GOLD)
  >>

Sound ==
    IF level' # level THEN <<>>
    ELSE IF man' = Fish THEN PlayToneEx("sine", 400, 1000, 250, 80)
    ELSE PlayToneEx("noise", 900, 300, 120, 40)

-----------------------------------------------------------------------------
NotInARock == man \notin rocks
NoneFewer  == Won /\ level > 0 => slides >= Best[level]

\* The checker need not tell apart how he came there.
Position == <<level, rocks, man>>
=============================================================================
