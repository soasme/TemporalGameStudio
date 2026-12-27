------------------------------- MODULE Stealth ------------------------------
(* Take the gem and get to the door, unseen. The guards step when you do.  *)
EXTENDS Studio, Grid

VARIABLES level, me, gem, seen,
          turn       \* where the guards are is worked out from this
vars == <<level, me, gem, seen, turn>>

Sight  == 2          \* how many cells a guard sees ahead
Glide  == 120        \* milliseconds that a step takes to look at
Round  == 40         \* after so many turns, every guard is where he began
Px     == 48
Window == [title |-> "Stealth", width |-> 9 * Px, height |-> 7 * Px + 30, tps |-> 30]

\* # is a wall, @ you, * the gem, > the door
Levels == <<
    << "#########", "#@..#..*#", "#.#.#.#.#", "#.......#", "#.#.#.#.#", "#>..#...#", "#########" >>,
    << "#########", "#@.....*#", "#.##.##.#", "#.......#", "#.##.##.#", "#......>#", "#########" >> >>
\* The guards of each level: from one cell straight to another, and back
Guards == << { << <<3, 4>>, <<8, 4>> >> },
             { << <<2, 4>>, <<6, 4>> >>, << <<8, 2>>, <<8, 6>> >> } >>

Open(l)     == CellsWith(Levels[l], {".", "@", "*", ">"})
Only(l, ch) == CHOOSE c \in CellsWith(Levels[l], {ch}) : TRUE
Way(a, b)   == <<Sign(b[1] - a[1]), Sign(b[2] - a[2])>>
At(g, t)    == LET n == Steps(g[1], g[2])  k == t % (2 * n)
               IN  Vector2Add(g[1], Vector2Scale(Way(g[1], g[2]), IF k < n THEN k ELSE 2 * n - k))
\* He sees his own cell and those ahead, the way he will go next. In these levels no wall is in between.
Seen(g, t)  == {Vector2Add(At(g, t), Vector2Scale(Way(At(g, t), At(g, t + 1)), i)) : i \in 0..Sight}
Watched(l, t) == Open(l) \cap UNION {Seen(g, t) : g \in Guards[l]}

Won  == gem /\ ~seen /\ me = Only(level, ">")
Init == level \in DOMAIN Levels /\ me = Only(level, "@") /\ turn = 0 /\ gem = FALSE /\ seen = FALSE

Begin(l) == level' = l /\ me' = Only(l, "@") /\ turn' = 0 /\ gem' = FALSE /\ seen' = FALSE
Step(to) ==
    /\ to \in Open(level)
    /\ me' = to
    /\ turn' = (turn + 1) % Round
    /\ gem' = (gem \/ to = Only(level, "*"))
    /\ seen' = (to \in Watched(level, turn + 1))
    /\ UNCHANGED level

Next == \E taps \in KeysPressed(DOMAIN Toward \cup {"space"}) : \E k \in taps :
    IF Won THEN Begin(1 + (level % Len(Levels)))
    ELSE IF seen THEN Begin(level)
    ELSE Step(IF k = "space" THEN me ELSE Vector2Add(me, Toward[k]))

Man(c, coat) == DrawPixels(<<"..hh..", "..hh..", ".cccc.", "c.cc.c", "..cc..", ".c..c.">>, c[1] * Px - 42, c[2] * Px - 42, 6, [h |-> BEIGE, c |-> coat])
Fill(cells, color) == {DrawRectangleRec(CellRec(c, Px), color) : c \in cells}
Draw == <<
    ClearBackground(<<34, 34, 50>>),
    Fill(Open(level), <<70, 72, 96>>),
    Fill(Watched(level, turn), <<255, 220, 90, 110>>),
    DrawRectangleLinesEx(CellRec(Only(level, ">"), Px), 5, IF gem THEN LIME ELSE GRAY),
    IF gem THEN <<>> ELSE LET c == Only(level, "*") IN DrawPoly(<<c[1] * Px - 24, c[2] * Px - 24>>, 4, 14, 0, SKYBLUE),
    {DrawCircle(c[1] * Px - 24, c[2] * Px - 24, 5, ORANGE) : c \in Watched(level, turn + 1)},     \* do not step there
    {Smooth(<<"guard", level, g>>, Glide, Man(At(g, turn), RED)) : g \in Guards[level]},
    Smooth(<<"me", level>>, Glide, Man(me, GREEN)),
    DrawTextCentered(IF Won THEN "away with it!" ELSE IF seen THEN "seen! any key" ELSE "arrows, or space to wait", (9 * Px) \div 2, 7 * Px + 5, 20, WHITE)
  >>
Sound   == IF seen' /\ ~seen THEN PlayToneEx("square", 500, 200, 250, 60) ELSE IF gem' /\ ~gem THEN PlayTone(880, 100) ELSE <<>>
Effects == IF seen' /\ ~seen THEN Shake(6, 200) ELSE <<>>

InTheOpen  == me \in Open(level)
GuardsWalk == \A l \in DOMAIN Levels : \A g \in Guards[l] : Round % (2 * Steps(g[1], g[2])) = 0 /\ \A t \in 0..Round : At(g, t) \in Open(l)
=============================================================================
