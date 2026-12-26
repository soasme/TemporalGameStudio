------------------------------ MODULE Sokoban -------------------------------
(* Push every crate onto a goal. Stuck? The model checker can solve it for you:

       tstudio check --cfg Sokoban.solve.cfg --replay Sokoban.tla           *)
EXTENDS Studio

VARIABLES man, crates, steps
vars == <<man, crates, steps>>

\* # wall   . goal   $ crate   @ you
Level == <<
    "########",
    "#  .   #",
    "# $#$  #",
    "#. @ . #",
    "##  $  #",
    "##    ##",
    "########" >>

CONSTANT CountSteps      \* counting steps makes every solution a different state

Px     == 48
Rows   == Len(Level)
Cols   == Len(Level[1])
Window == [title |-> "Sokoban", width |-> Cols * Px, height |-> Rows * Px + 32, tps |-> 30]

At(chars) == {<<x, y>> \in (1..Cols) \X (1..Rows) : SubSeq(Level[y], x, x) \in chars}
Walls     == At({"#"})
Goals     == At({"."})
Delta     == [left |-> <<-1, 0>>, right |-> <<1, 0>>, up |-> <<0, -1>>, down |-> <<0, 1>>]
Add(p, d) == <<p[1] + d[1], p[2] + d[2]>>
Solved    == crates = Goals

Init ==
    /\ man = CHOOSE p \in At({"@"}) : TRUE
    /\ crates = At({"$"})
    /\ steps = 0

-----------------------------------------------------------------------------
Walk(d) ==
    LET to   == Add(man, d)
        past == Add(to, d)
    IN  /\ to \notin Walls
        /\ IF to \in crates
           THEN /\ past \notin Walls \cup crates
                /\ crates' = (crates \ {to}) \cup {past}
           ELSE UNCHANGED crates
        /\ man' = to
        /\ steps' = IF CountSteps THEN steps + 1 ELSE steps

Restart ==
    /\ man' = CHOOSE p \in At({"@"}) : TRUE
    /\ crates' = At({"$"})
    /\ steps' = 0

Next ==
    \E taps \in KeysPressed(DOMAIN Delta \cup {"r"}) :
        IF "r" \in taps THEN Restart
        ELSE ~Solved /\ \E k \in taps : Walk(Delta[k])

Spec == Init /\ [][Next]_vars

-----------------------------------------------------------------------------
X(p) == (p[1] - 1) * Px
Y(p) == (p[2] - 1) * Px

Crate(p) == <<
    DrawRectangleRounded(Rectangle(X(p) + 4, Y(p) + 4, Px - 8, Px - 8), 15, 8,
        IF p \in Goals THEN LIME ELSE BEIGE),
    DrawRectangleLines(X(p) + 11, Y(p) + 11, Px - 22, Px - 22,
        IF p \in Goals THEN DARKGREEN ELSE BROWN) >>

Man(p) == <<
    DrawCircle(X(p) + Px \div 2, Y(p) + Px \div 2, Px \div 2 - 7, GOLD),
    DrawCircle(X(p) + Px \div 2 - 6, Y(p) + Px \div 2 - 3, 3, BLACK),
    DrawCircle(X(p) + Px \div 2 + 6, Y(p) + Px \div 2 - 3, 3, BLACK) >>

Draw == <<
    ClearBackground(<<44, 42, 50>>),
    {DrawRectangle(X(p), Y(p), Px, Px, <<92, 88, 108>>) : p \in Walls},
    {DrawCircle(X(p) + Px \div 2, Y(p) + Px \div 2, 7, RED) : p \in Goals},
    {Crate(p) : p \in crates},
    Man(man),
    DrawText(IF Solved THEN "solved!  r to play again" ELSE "arrows to push, r to restart",
         8, Rows * Px + 7, 20, IF Solved THEN LIME ELSE LIGHTGRAY),
    DrawText(steps, Cols * Px - 44, Rows * Px + 7, 20, LIGHTGRAY)
  >>

Sound ==
    IF steps' = 0 THEN <<>>
    ELSE IF crates' = Goals THEN <<PlayTone(660, 400), PlayTone(880, 400)>>
    ELSE IF crates' # crates THEN PlayTone(200, 60)
    ELSE <<>>

-----------------------------------------------------------------------------
NothingInWalls  == ({man} \cup crates) \cap Walls = {}
NoCrateIsLost   == Cardinality(crates) = Cardinality(Goals)
NotOnACrate     == man \notin crates

\* Not an invariant, we hope: a counterexample is a solution.
Unsolvable == ~Solved
=============================================================================
