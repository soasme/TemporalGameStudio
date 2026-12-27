------------------------------- MODULE Salad --------------------------------
(* They have come for the salad. Frogs, bees and spiders stand in the way. *)
(*                                                                         *)
(* A frog hits the first in the row, and hard. Bees sting all that are     *)
(* near, but get through a shell only once they have grown. A spider hurts *)
(* nobody, and holds them where the others can reach.                      *)
(*                                                                         *)
(* The checker plants a small garden (Plot) in every way there is, and     *)
(* says that it can be saved without the loss of a leaf, but not with one  *)
(* kind alone. That gave a frog its price: for 4 frogs will do by          *)
(* themselves, and for 6 nothing will.                                     *)
EXTENDS Studio, Grid

CONSTANTS Map,       \* a garden: > is where they come in, # the road, @ the salad, o a stone
          Waves      \* who comes, a letter each: a ant, s snail, b beetle, g goat, and . for nobody

VARIABLES phase,     \* "plan", "wave", "won" or "lost"
          wave, due, \* which it is, and who of it is still to come
          foes,      \* [id, kind, at (how far along the road), life, wait (beats until the next step)]
          towers,    \* for each cell with one: [kind, level, rest (beats until it can strike again)]
          hits,      \* <<tower, cell>> for each strike of the last beat, to be drawn
          coins, leaves, hand, pick, clock
vars == <<phase, wave, due, foes, towers, hits, coins, leaves, hand, pick, clock>>

Purse  == 11         \* coins to begin with
Pay    == 5          \* coins for each wave that is over
Leaves == 10         \* on a whole salad
Beat   == 4          \* ticks from one step of the world to the next
Harder == 30         \* percent more life with each wave
MaxLevel == 3

Name  == <<"frog", "bees", "spider">>
Cost  == <<5, 7, 6>>       \* and to grow, as much times the level it has
Reach == <<1, 1, 2>>       \* cells, corners too
Rest  == <<3, 3, 5>>       \* beats between two strikes
Harm  == <<2, 1, 0>>       \* times the level
Hold  == 3                 \* beats that a spider holds one up, times the level

Life  == [a |-> 5, s |-> 16, b |-> 11, g |-> 110]
Pace  == [a |-> 2, s |-> 4, b |-> 3, g |-> 5]        \* beats to a cell
Shell == [a |-> 0, s |-> 0, b |-> 1, g |-> 1]        \* taken off each strike
Coins == [a |-> 1, s |-> 2, b |-> 2, g |-> 20]
Eats  == [a |-> 1, s |-> 2, b |-> 2, g |-> 10]       \* leaves

Garden == << "..o......", ">######..", "......#o.", ".######..", ".#......o", ".#######.", "o......#.", "..@#####." >>
Season == << "a..a..a..a", "a.a.a..s..a.a", "aaaa..aaaa..aaaa", "b...b..s..s..b", "aaaaaaaaa..b..b..aaaaaaaaa", "s..s..s..b..b..b..b",
             "aaaaaaaaaaaaaaaaaa..s..s..s", "b..b..b..s..s..aaaaaaaaa..b..b..b", "aaaaaaaaa..g....s..b..s..b..aaaaaaaaaaaa" >>
\* For the checker.
Plot   == << "oo>###ooo", "ooo..#ooo", "ooo@##ooo" >>
Two    == << "a", "s.ab" >>

Cols   == Len(Map[1])
Rows   == Len(Map)
Lawn   == CellsWith(Map, {"."})
\* The road, in the order in which it is walked.
RECURSIVE Walk(_, _)
Walk(way, rest) == LET next == {c \in rest : Steps(c, way[Len(way)]) = 1}
                   IN  CASE next = {} -> way [] OTHER -> Walk(way \o <<CHOOSE c \in next : TRUE>>, rest \ next)
Road   == Walk(<<CHOOSE c \in CellsWith(Map, {">"}) : TRUE>>, CellsWith(Map, {"#", "@"}))

Won    == phase = "won"
Over   == phase \in {"won", "lost"}
Init   == /\ phase = "plan" /\ wave = 1 /\ due = "" /\ foes = {} /\ towers = <<>> /\ hits = {}
          /\ coins = Purse /\ leaves = Leaves /\ hand = <<Cols \div 2 + 1, Rows \div 2 + 1>> /\ pick = 1 /\ clock = 0
Perfect == Won /\ leaves = Leaves
Only(k) == \A c \in DOMAIN towers : Name[towers[c].kind] = k
Again  == /\ phase' = "plan" /\ wave' = 1 /\ due' = "" /\ foes' = {} /\ towers' = <<>> /\ hits' = {}
          /\ coins' = Purse /\ leaves' = Leaves /\ UNCHANGED <<hand, pick>> /\ clock' = 0

-----------------------------------------------------------------------------
\* What the next one costs in a cell: a new tower, or a larger one.
Price(c, k)   == IF c \in DOMAIN towers THEN Cost[towers[c].kind] * towers[c].level ELSE Cost[k]
CanBuild(c, k) == /\ coins >= Price(c, k)
                  /\ IF c \in DOMAIN towers THEN towers[c].level < MaxLevel ELSE c \in Lawn
Built(c, k)   == [d \in DOMAIN towers \cup {c} |->
                    IF d # c THEN towers[d]
                    ELSE IF c \in DOMAIN towers THEN [towers[c] EXCEPT !.level = @ + 1]
                    ELSE [kind |-> k, level |-> 1, rest |-> 0]]

Full(kind) == (Life[kind] * (100 + Harder * (wave - 1))) \div 100
Far(c, d) == Max(Abs(c[1] - d[1]), Abs(c[2] - d[2]))
Stuck(f)  == f.wait > Pace[f.kind]
\* Of a set of <<what, how much>>, how much in all.
RECURSIVE Sum(_)
Sum(S) == IF S = {} THEN 0 ELSE LET x == CHOOSE x \in S : TRUE IN x[2] + Sum(S \ {x})

\* Whom a tower strikes: bees all that are near, the others the one that is furthest on.
Struck(c, t) ==
    LET near == {f \in foes : Far(c, Road[f.at]) <= Reach[t.kind] /\ (Name[t.kind] = "spider" => ~Stuck(f))}
    IN  IF t.rest > 0 \/ near = {} THEN {}
        ELSE IF Name[t.kind] = "bees" THEN near
        ELSE {CHOOSE f \in near : \A g \in near : f.at > g.at \/ (f.at = g.at /\ f.id >= g.id)}

\* A beat, with these towers and coins: they strike, those who live go on, and one more comes.
March(ts, purse) ==
    LET struck  == [c \in DOMAIN ts |-> Struck(c, ts[c])]
        by(f)   == {c \in DOMAIN ts : f \in struck[c]}
        harm(f) == Sum({<<c, Max(0, Harm[ts[c].kind] * ts[c].level - Shell[f.kind])>> : c \in by(f)})
        held(f) == Sum({<<c, Hold * ts[c].level>> : c \in {c \in by(f) : Name[ts[c].kind] = "spider"}})
        hurt    == {[f EXCEPT !.life = @ - harm(f), !.wait = @ + held(f) - 1] : f \in foes}
        alive   == {f \in hurt : f.life > 0}
        gone    == {IF f.wait > 0 THEN f ELSE [f EXCEPT !.at = @ + 1, !.wait = Pace[f.kind]] : f \in alive}
        there   == {f \in gone : f.at = Len(Road)}
        who     == IF due = "" THEN "." ELSE SubSeq(due, 1, 1)
        left    == Max(0, leaves - Sum({<<f.id, Eats[f.kind]>> : f \in there}))
        done    == foes' = {} /\ due' = ""
    IN  /\ foes' = (gone \ there) \cup (IF who = "." THEN {} ELSE {[id |-> Len(due), kind |-> who, at |-> 1, life |-> Full(who), wait |-> Pace[who]]})
        /\ due' = IF due = "" THEN due ELSE SubSeq(due, 2, Len(due))
        /\ towers' = [c \in DOMAIN ts |-> [ts[c] EXCEPT !.rest = IF struck[c] # {} THEN Rest[ts[c].kind] - 1 ELSE Max(0, @ - 1)]]
        /\ hits' = UNION {{<<c, Road[f.at]>> : f \in struck[c]} : c \in DOMAIN ts}
        /\ leaves' = left
        /\ coins' = purse + Sum({<<f.id, Coins[f.kind]>> : f \in hurt \ alive}) + (IF done /\ left > 0 THEN Pay ELSE 0)
        /\ phase' = IF left = 0 THEN "lost" ELSE IF ~done THEN "wave" ELSE IF wave = Len(Waves) THEN "won" ELSE "plan"
        /\ wave' = IF phase' = "plan" THEN wave + 1 ELSE wave

Send == phase' = "wave" /\ due' = Waves[wave] /\ clock' = 0

-----------------------------------------------------------------------------
\* By key: arrows, space to build, x for another kind, enter to begin. By finger: tap a kind, tap the lawn, and tap a tower twice to grow it.
Px     == 60         \* pixels to a cell
Top    == 40
Wide   == Cols * Px
Bar    == Top + Rows * Px
Window == [title |-> "Salad", width |-> Wide, height |-> Bar + 80, tps |-> 20]

Next ==
    \E taps \in KeysPressed(DOMAIN Toward \cup {"space", "x", "enter", "mouse_left"}), mouse \in MousePosition(Wide, Bar + 80) :
        LET tap   == "mouse_left" \in taps
            cell  == CellAt(<<mouse[1], mouse[2] - Top>>, Px)
            lawn  == tap /\ cell \in Cells(Cols, Rows)
            bar   == IF tap /\ mouse[2] >= Bar THEN Min(4, mouse[1] \div 120 + 1) ELSE 0
            go    == "enter" \in taps \/ bar = 4
            way(k) == IF k \in taps THEN 1 ELSE 0
            at    == IF lawn THEN cell
                     ELSE <<Clamp(hand[1] + way("right") - way("left"), 1, Cols), Clamp(hand[2] + way("down") - way("up"), 1, Rows)>>
            build == ("space" \in taps \/ (lawn /\ (cell = hand \/ cell \notin DOMAIN towers))) /\ CanBuild(at, pick)
            ts    == IF build THEN Built(at, pick) ELSE towers
            purse == IF build THEN coins - Price(at, pick) ELSE coins
        IN  IF Over THEN go /\ Again
            ELSE /\ hand' = at
                 /\ pick' = IF bar \in 1..3 THEN bar ELSE IF "x" \in taps THEN (pick % 3) + 1 ELSE pick
                 /\ IF phase = "wave" /\ clock = 0
                    THEN March(ts, purse) /\ clock' = (clock + 1) % Beat
                    ELSE /\ towers' = ts /\ coins' = purse /\ UNCHANGED <<wave, foes, hits, leaves>>
                         /\ IF phase = "plan" /\ go THEN Send
                            ELSE UNCHANGED <<phase, due>> /\ clock' = (clock + 1) % Beat

\* For the checker: a gardener who plants between the waves, then a beat at a time.
Gardener ==
    /\ UNCHANGED <<hand, pick>>
    /\ \/ /\ phase = "plan"
          /\ \/ Send /\ UNCHANGED <<wave, foes, towers, hits, coins, leaves>>
             \/ \E c \in Lawn, k \in 1..3 :
                  /\ CanBuild(c, k) /\ (c \in DOMAIN towers => k = towers[c].kind)
                  /\ towers' = Built(c, k) /\ coins' = coins - Price(c, k) /\ UNCHANGED <<phase, wave, due, foes, hits, leaves, clock>>
       \/ phase = "wave" /\ March(towers, coins) /\ UNCHANGED clock

-----------------------------------------------------------------------------
Frog   == << "............", ".gg......gg.", "gwkg....gwkg", "gwkggggggwkg", ".gggggggggg.", "gggggggggggg", "gkggggggggkg", "ggkkkkkkkkgg", ".gllllllllg.", "gggllllllggg", "gdgllllllgdg", "ddd.dddd.ddd" >>
Hive   == << ".....hh.....", "...yyyyyy...", "..yyyyyyyy..", "..hhhhhhhh..", ".yyyyyyyyyy.", ".yyyykkyyyy.", ".hhhkkkkhhh.", ".yyykkkkyyy.", ".yyyykkyyyy.", "..hhhhhhhh..", "..yyyyyyyy..", "....hhhh...." >>
Spider == << "p..p....p..p", "p..p....p..p", ".p..pppp..p.", ".pppppppppp.", "...pwwpwwp..", ".ppprwprwpp.", "p..pppppp..p", "p.pppppppp.p", "..pvppppvp..", ".p.pvvvvp.p.", "p...pppp...p", "p..........p" >>
Ant    == << "..........", ".......k.k", "........k.", "..rr...rr.", ".rrrrrrrwk", ".rrrrrrrrr", "..rr.rr.r.", ".k.k.k.k..", "k..k.k..k.", ".........." >>
Snail  == << "..........", "...hhh....", "..hoooh..k", ".hohhhoh.k", ".hohohohll", ".hohoooh.l", ".hhohhhhll", "..lhhhlll.", ".llllllll.", ".........." >>
Beetle == << "..........", "...bbbb...", "..bbcbbb..", ".bcbbkbbb.", ".bbbbkbbkk", ".bbbbkbbkw", ".bbbbkbbkk", "..bbbkbb..", ".k.k..k.k.", ".........." >>
Goat   == << ".........hh.", "........h...", ".......www..", ".......wkww.", "w......wwwwp", "wwwwwwwwww..", ".wwwwwwwww..", ".wewwwewww..", ".wwwwwwww...", ".ww....ww...", ".ee....ee...", ".kk....kk..." >>
Lettuce == << "....l..l....", "..llgllgll..", ".lgglllglgl.", "llgllgllllgl", "lgllglllglll", "lllglllgllgl", "glglllglllgg", "gllgllgllglg", ".gglgllgggg.", ".dgggggggdd.", "..ddggddd...", "....dddd...." >>
Stone  == << "............", "............", "....eeee....", "..eewweeee..", ".eewweeeeee.", ".eeweeeeeed.", "eeeeeeeeeedd", "eeeeeeeeeddd", "eeeeeeedddd.", ".ddddddddd..", "............", "............" >>
Flower == << "............", "............", "...w........", "..wyw.......", "...w........", "............", "........p...", ".......pyp..", "........p...", "............", "............", "............" >>
Paint  == [g |-> <<96, 176, 72>>, d |-> <<52, 104, 60>>, l |-> <<186, 224, 120>>, w |-> <<250, 246, 232>>, k |-> <<38, 32, 48>>, y |-> <<250, 196, 64>>,
           h |-> <<176, 104, 48>>, p |-> <<136, 92, 172>>, v |-> <<232, 120, 160>>, r |-> <<200, 64, 56>>, o |-> <<236, 164, 96>>, b |-> <<52, 96, 168>>,
           c |-> <<150, 196, 240>>, e |-> <<166, 166, 176>>]
Of     == <<Frog, Hive, Spider>>
Likeness == [a |-> Ant, s |-> Snail, b |-> Beetle, g |-> Goat]

Corner(c) == <<(c[1] - 1) * Px, Top + (c[2] - 1) * Px>>
Middle(c) == Vector2Add(Corner(c), <<Px \div 2, Px \div 2>>)
Tile(art, c) == DrawPixels(art, Corner(c)[1], Corner(c)[2], 5, Paint)

Foe(f) ==
    LET at  == Corner(Road[f.at])
        way == IF Road[f.at + 1][1] < Road[f.at][1] THEN -1 ELSE 1
        dot == IF f.kind = "g" THEN 5 ELSE 4
        in  == IF f.kind = "g" THEN 0 ELSE 10
    IN  Smooth(<<"foe", wave, f.id>>, Pace[f.kind] * Beat * 50, <<
          DrawPixels(Likeness[f.kind], at[1] + in, at[2] + in, way * dot, Paint),
          IF Stuck(f) THEN {DrawCircleLines(at[1] + 30, at[2] + 30, r, WHITE) : r \in {10, 17, 24}} ELSE <<>>,
          IF f.life < Full(f.kind)
          THEN <<DrawRectangle(at[1] + 9, at[2] + 1, 42, 7, Paint.k), DrawRectangle(at[1] + 10, at[2] + 2, (40 * f.life) \div Full(f.kind), 5, Paint.l)>>
          ELSE <<>> >>)

Tower(c) ==
    LET t == towers[c]
    IN  << DrawEllipse(Middle(c)[1], Middle(c)[2] + 24, 27, 7, <<0, 0, 0, 60>>),
           DrawPixels(Of[t.kind], Corner(c)[1] + 6, Corner(c)[2] + (IF t.rest = Rest[t.kind] - 1 THEN 3 ELSE 8), 4, Paint),
           {DrawCircle(Corner(c)[1] + 18 + 12 * i, Corner(c)[2] + 57, 4, Paint.y) : i \in 1..(t.level - 1)} >>

\* A tongue, a sting or a thread.
Strike(h) == LET k == towers[h[1]].kind IN
    DrawLineEx(Middle(h[1]), Middle(h[2]), IF k = 1 THEN 7 ELSE 3, IF k = 1 THEN Paint.v ELSE IF k = 2 THEN Paint.y ELSE WHITE)

Button(k) ==
    LET x == (k - 1) * 120 + 4
    IN  << DrawRectangleRounded(Rectangle(x, Bar + 6, 112, 68), 20, 6, IF pick = k THEN <<92, 72, 58>> ELSE <<58, 46, 42>>),
           IF pick = k THEN DrawRectangleRoundedLines(Rectangle(x, Bar + 6, 112, 68), 20, 6, Paint.y) ELSE <<>>,
           DrawPixels(Of[k], x + 8, Bar + 16, 4, Paint),
           DrawCircle(x + 74, Bar + 40, 7, Paint.y),
           DrawText(ToString(Cost[k]), x + 86, Bar + 30, 20, IF coins >= Cost[k] THEN WHITE ELSE GRAY) >>

Draw == <<
    ClearBackground(<<38, 30, 32>>),
    {DrawRectangle(Corner(c)[1], Corner(c)[2], Px, Px, IF (c[1] + c[2]) % 2 = 0 THEN <<122, 178, 92>> ELSE <<114, 170, 86>>) : c \in Cells(Cols, Rows)},
    {Tile(Flower, c) : c \in {c \in Lawn \ DOMAIN towers : (c[1] * 5 + c[2] * 3) % 7 = 0}},
    {DrawRectangle(Corner(c)[1], Corner(c)[2], Px, Px + 4, <<92, 134, 70>>) : c \in Range(Road)},
    {DrawRectangle(Corner(c)[1], Corner(c)[2], Px, Px, <<214, 178, 128>>) : c \in Range(Road)},
    {DrawRectangle(Corner(c)[1] + ((c[1] * 17 + c[2] * 29) % 50), Corner(c)[2] + ((c[1] * 31 + c[2] * 13) % 50), 6, 4, <<190, 150, 104>>) : c \in Range(Road)},
    {Tile(Stone, c) : c \in CellsWith(Map, {"o"})},
    Tile(Lettuce, Road[Len(Road)]),
    IF hand \in DOMAIN towers THEN LET r == Reach[towers[hand].kind] IN
        DrawRectangle(Corner(hand)[1] - r * Px, Corner(hand)[2] - r * Px, (2 * r + 1) * Px, (2 * r + 1) * Px, <<255, 255, 255, 50>>) ELSE <<>>,
    {Tower(c) : c \in DOMAIN towers},
    {Foe(f) : f \in foes},
    {Strike(h) : h \in hits},
    DrawRectangleLinesEx(Rectangle(Corner(hand)[1], Corner(hand)[2], Px, Px), 3, IF CanBuild(hand, pick) THEN Paint.y ELSE <<60, 60, 60, 160>>),
    IF hand \in DOMAIN towers /\ towers[hand].level < MaxLevel
    THEN DrawTextCentered("+" \o ToString(Price(hand, pick)), Middle(hand)[1], Corner(hand)[2] - 18, 20, IF CanBuild(hand, pick) THEN WHITE ELSE Paint.k) ELSE <<>>,
    DrawRectangle(0, 0, Wide, Top, <<38, 30, 32>>), DrawRectangle(0, Bar, Wide, 80, <<38, 30, 32>>),
    DrawCircle(20, 20, 9, Paint.y), DrawText(ToString(coins), 36, 10, 20, WHITE),
    DrawPixels(Lettuce, 112, 8, 2, Paint), DrawText(ToString(leaves), 142, 10, 20, WHITE),
    DrawText("wave " \o ToString(wave) \o " of " \o ToString(Len(Waves)), Wide - 140, 10, 20, Paint.l),
    {Button(k) : k \in 1..3},
    DrawRectangleRounded(Rectangle(364, Bar + 6, Wide - 368, 68), 20, 6, IF phase = "wave" THEN <<58, 46, 42>> ELSE Paint.d),
    DrawTextCentered(IF Over THEN "again" ELSE IF phase = "plan" THEN "let them come" ELSE ToString(Cardinality(foes) + Len(due)) \o " to go", (364 + Wide) \div 2, Bar + 30, 20, WHITE),
    IF Over THEN << DrawRectangle(0, Bar \div 2 - 55, Wide, 110, <<38, 30, 32, 225>>),
                    DrawTextCentered(IF Won THEN "dinner is served" ELSE "nothing but a stalk", Wide \div 2, Bar \div 2 - 35, 40, Paint.l),
                    DrawTextCentered(IF Won THEN ToString(leaves) \o " leaves of " \o ToString(Leaves) ELSE "they got through in wave " \o ToString(wave), Wide \div 2, Bar \div 2 + 17, 20, WHITE) >>
    ELSE <<>>
  >>

Grown   == \E c \in DOMAIN towers' : c \notin DOMAIN towers \/ towers'[c].level # towers[c].level
Sound ==
    IF phase' # phase /\ phase' = "won" THEN PlayToneEx("triangle", 400, 1200, 500, 90)
    ELSE IF phase' # phase /\ phase' = "lost" THEN PlayToneEx("square", 300, 60, 700, 70)
    ELSE IF leaves' < leaves THEN PlayToneEx("square", 200, 90, 200, 70)
    ELSE IF Grown THEN PlayToneEx("sine", 300, 600, 120, 80)
    ELSE IF coins' > coins THEN PlayToneEx("triangle", 900, 1300, 90, 60)
    ELSE IF hits' # hits /\ hits' # {} THEN PlayToneEx("noise", 1400, 500, 40, 20)
    ELSE <<>>
Effects ==
    << IF leaves' < leaves THEN <<Shake(7, 250), Burst(Middle(Road[Len(Road)]), 20, Paint.l, 180, 500)>> ELSE <<>>,
       {Burst(Middle(Road[f.at]), 14, Paint.o, 140, 350) : f \in {f \in foes : phase = "wave" /\ hits' # hits /\ f.at < Len(Road) - 1 /\ \A g \in foes' : g.id # f.id}},
       IF Grown THEN Burst(Middle(hand'), 16, Paint.y, 120, 400) ELSE <<>> >>
Tune(notes) == [i \in DOMAIN notes |-> IF notes[i] = 0 THEN 0 ELSE MidiNote(notes[i])]
Music ==
    IF phase = "wave" THEN PlayTune(Tune(<<45, 0, 57, 45, 0, 57, 48, 52, 43, 0, 55, 43, 0, 55, 47, 50>>), 150, "triangle", 35)
    ELSE IF phase = "plan" THEN PlayTune(Tune(<<57, 0, 60, 0, 64, 0, 60, 0, 55, 0, 59, 0, 62, 0, 59, 0>>), 220, "sine", 25)
    ELSE <<>>

-----------------------------------------------------------------------------
NoDebts    == coins >= 0
OffTheRoad == DOMAIN towers \subseteq Lawn
OnTheRoad  == \A f \in foes : f.at \in 1..(Len(Road) - 1) /\ f.life \in 1..Full(f.kind)
LostIsRight == leaves \in 0..Leaves /\ (leaves = 0 <=> phase = "lost")

\* The checker need not tell apart what is only drawn.
Position == <<phase, wave, due, foes, [c \in DOMAIN towers |-> towers[c]], coins, leaves, clock>>
=============================================================================
