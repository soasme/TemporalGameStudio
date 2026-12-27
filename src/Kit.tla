-------------------------------- MODULE Kit ---------------------------------
(* Pieces to prototype with: a hero, foes and things to pick up, scenery,   *)
(* and the sums that games need. EXTENDS Kit brings Studio, Grid and        *)
(* Physics too. The recipes are written with it.                            *)
EXTENDS Studio, Grid, Physics

-----------------------------------------------------------------------------
(* Sums that games need, in whole numbers.                                 *)

\* -1, 0 or 1: which of two keys is held.
Axis(keys, less, more) == (IF more \in keys THEN 1 ELSE 0) - (IF less \in keys THEN 1 ELSE 0)

\* 1 if a condition holds, and 0 if not: to count with, or to multiply by.
One(condition) == IF condition THEN 1 ELSE 0

\* From value towards a goal, by no more than `by`.
Approach(value, goal, by) == IF value < goal THEN Min(value + by, goal) ELSE Max(value - by, goal)

LOCAL SineTable == <<0, 17, 35, 52, 70, 87, 105, 122, 139, 156, 174, 191, 208, 225, 242, 259, 276, 292, 309, 326, 342, 358, 375, 391, 407, 423, 438, 454, 469, 485, 500,
    515, 530, 545, 559, 574, 588, 602, 616, 629, 643, 656, 669, 682, 695, 707, 719, 731, 743, 755, 766, 777, 788, 799, 809, 819, 829, 839, 848, 857, 866,
    875, 883, 891, 899, 906, 914, 921, 927, 934, 940, 946, 951, 956, 961, 966, 970, 974, 978, 982, 985, 988, 990, 993, 995, 996, 998, 999, 999, 1000, 1000>>

\* The sine of an angle in degrees, in thousandths.
Sin(degrees) == LET d == degrees % 360 IN
    IF d <= 90 THEN SineTable[d + 1] ELSE IF d <= 180 THEN SineTable[181 - d] ELSE IF d <= 270 THEN -SineTable[d - 179] ELSE -SineTable[361 - d]

\* The cosine, in thousandths.
Cos(degrees) == Sin(degrees + 90)

\* The point that is `far` from another, in a direction in degrees: 0 is to the right, and 90 down.
Polar(from, degrees, far) == <<from[1] + ((far * Cos(degrees)) \div 1000), from[2] + ((far * Sin(degrees)) \div 1000)>>

\* The square root of a whole number, rounded down.
Sqrt(n) == LET RECURSIVE Root(_)
               Root(guess) == LET next == (guess + (n \div guess)) \div 2 IN IF next >= guess THEN guess ELSE Root(next)
           IN  IF n <= 0 THEN 0 ELSE Root(n)

\* How far one point is from another.
Distance(a, b) == Sqrt(((a[1] - b[1]) * (a[1] - b[1])) + ((a[2] - b[2]) * (a[2] - b[2])))

\* A step of a length from one point towards another, and no further than there.
StepTo(from, to, length) == LET far == Distance(from, to) IN
    IF far <= length THEN to ELSE <<from[1] + ((to[1] - from[1]) * length) \div far, from[2] + ((to[2] - from[2]) * length) \div far>>

\* The way from a to b at time t of n, quick at first: for what arrives.
EaseOut(a, b, t, n) == LET left == n - Clamp(t, 0, n) IN b + ((a - b) * left * left) \div (n * n)

\* The same, slow at first: for what leaves.
EaseIn(a, b, t, n) == LET gone == Clamp(t, 0, n) IN a + ((b - a) * gone * gone) \div (n * n)

\* The same, slow at both ends: for a camera, and all that goes from place to place.
EaseBoth(a, b, t, n) == LET half == Max(1, n \div 2) IN IF t < half THEN EaseIn(a, (a + b) \div 2, t, half) ELSE EaseOut((a + b) \div 2, b, t - half, n - half)

\* The same, a little too far and back: for what celebrates.
EaseBack(a, b, t, n) == LET at == Clamp(t, 0, n) IN b + ((a - b) * Cos((270 * at) \div n) * (n - at)) \div (1000 * n)

\* A number from 0 to 99 that looks like chance, and is always the same for the same n: for scenery.
Scatter(n) == ((((n + 7) * (n + 7) * 73) + (n * 991)) \div 7) % 100

-----------------------------------------------------------------------------
(* Pictures, written as rows. Each letter is a colour of Paint.            *)

\* The colours of the pictures, by letter.
Paint == [k |-> <<28, 30, 52>>, w |-> WHITE, g |-> <<86, 197, 150>>, f |-> <<44, 122, 96>>, r |-> <<222, 73, 73>>, m |-> <<140, 36, 62>>, o |-> <<244, 140, 66>>,
          y |-> <<255, 205, 66>>, b |-> <<72, 126, 216>>, p |-> <<140, 92, 196>>, n |-> <<140, 92, 60>>, t |-> <<214, 170, 120>>, s |-> <<160, 170, 190>>, d |-> <<86, 94, 120>>,
          c |-> <<150, 214, 240>>, l |-> <<150, 214, 90>>]

\* Pictures of things, by name.
Things == [
    coin   |-> << "..yyyy..", ".yywwyy.", "yywyyyoy", "yywyyyoy", "yyyyyyoy", "yyyyyyoy", ".yyooyy.", "..yyyy.." >>,
    gem    |-> << ".cccccc.", "cwwcccbb", "cwccccbb", ".ccccbb.", "..ccbb..", "...cb..." >>,
    heart  |-> << ".rr..rr.", "rwrrrrrr", "rrrrrrrm", "rrrrrrrm", ".rrrrrm.", "..rrrm..", "...rm..." >>,
    hollow |-> << ".dd..dd.", "d..dd..d", "d......d", "d......d", ".d....d.", "..d..d..", "...dd..." >>,
    star   |-> << "....y....", "...yyy...", "...ywy...", "yyyyyyyyy", ".yyyyyyo.", "..yyyyo..", ".yyyoyyo.", ".yo...yo." >>,
    key    |-> << ".yyy......", "yy.yy.....", "y...yyyyyy", "yy.yy..y.y", ".yyy...y.y" >>,
    potion |-> << "..nn..", "..ss..", "..ss..", ".s..s.", "srrrrs", "srwrrs", "srrrrs", ".ssss." >>,
    bomb   |-> << "......yo", ".....d..", "..kkkd..", ".kkkkk..", "kkwkkkk.", "kwkkkkk.", "kkkkkkk.", ".kkkkk..", "..kkk..." >>,
    chest  |-> << ".nnnnnnnn.", "nnnnnnnnnn", "nyyyyyyyyn", "nnnnwwnnnn", "kkkkyykkkk", "nnnnyynnnn", "nnnnnnnnnn", "nnnnnnnnnn" >>,
    opened |-> << "nkkkkkkkkn", "nkyykykykn", "nyyyyyyyyn", "nnnnnnnnnn", "nnnnyynnnn", "nnnnnnnnnn", "nnnnnnnnnn" >>,
    crate  |-> << "nnnnnnnnnn", "nttttttttn", "ntnttttntn", "nttnttnttn", "ntttnntttn", "ntttnntttn", "nttnttnttn", "ntnttttntn", "nttttttttn", "nnnnnnnnnn" >>,
    skull  |-> << ".wwwwww.", "wwwwwwww", "wkkwwkkw", "wkkwwkkw", "wwwkkwww", ".wwwwww.", ".wkwwkw." >>,
    flag   |-> << "srrrr...", "srrrrrr.", "srrrrrrr", "srrrrrr.", "srrrr...", "s.......", "s.......", "s.......", "s.......", "s......." >>,
    tree   |-> << "...ffff...", "..fggggf..", ".fggglggf.", "fgglgggggf", "fggggglggf", ".fgggggf..", "..ffnfff..", "....nn....", "....nn....", "...nnnn..." >>,
    bush   |-> << "...fff....", ".ffgggff..", "ffgglgggf.", "fgggggglgf", "fffffffff." >>,
    torch  |-> << "..y..", ".yoy.", ".yoy.", ".oro.", "..n..", "..n..", "..n.." >>,
    slime  |-> << "....llll....", "..llllllll..", ".llwkllwkll.", ".llkkllkkll.", "llllllllllll", "lllllkkllllg", "gllllllllllg", ".gggggggggg." >>,
    bat    |-> << "p..........p", "pp.p....p.pp", "ppppkppkpppp", ".pppwppwppp.", "..pppppppp..", "...p.pp.p..." >>,
    brute  |-> << "w..........w", "ww.rrrrrr.ww", ".wrrrrrrrrw.", "..rkkrrkkr..", "..rrwrrwrr..", ".rrrrrrrrrr.", "rrrkkkkkkrrr", "rr.kwkwkwrrr", "rr.rrrrrr.rr", "...rrrrrr...", "...mm..mm...", "..mmm..mmm.." >>,
    ghost  |-> << "...wwww...", ".wwwwwwww.", ".wkkwwkkw.", "wwkkwwkkww", "wwwwwwwwww", "wwwwkkwwww", "wwwwwwwwww", "wwwwwwwwww", "w.ww..ww.w" >>,
    turret |-> << "....dddd....", "...dssssdkkk", "...dssssdkkk", "....dddd....", "...dddddd...", "..dddddddd.." >>,
    sword  |-> << "......ww", ".....wws", "....wws.", "n..wws..", ".nwws...", "..nn....", ".n..n...", "n......." >>,
    shield |-> << "ssssssss", "sbbyybbs", "sbbyybbs", "syyyyyys", "sbbyybbs", ".sbyybs.", "..syys..", "...ss..." >>,
    arrow  |-> << "......w....", "......ww...", "wwwwwwwww..", "wwwwwwwwww.", "wwwwwwwww..", "......ww...", "......w...." >>,
    door   |-> << ".nnnnnn.", "nttttttn", "nttttttn", "nttttttn", "nttttytn", "nttttttn", "nttttttn", "nttttttn", "nttttttn", "nttttttn" >>,
    ship   |-> << ".....w.....", ".....w.....", "....wbw....", "....wbw....", "...wwwww...", "..wwwwwww..", ".wwrwwwrww.", "wwrrwwwrrww", "w..oo.oo..w" >>,
    car    |-> << ".kk....kk..", "rrrrrrrrrr.", "rrrcrrrcrry", "rrrcrrrcrrr", "rrrcrrrcrry", "rrrrrrrrrr.", ".kk....kk.." >>,
    fish   |-> << "o...ooo...", "oo.ooooo..", ".oooowoko.", "oo.ooooo..", "o...ooo..." >>,
    bird   |-> << "...yyyy...", "..yyyywky.", "wwwyyywwoo", "wwwwyyyoo.", ".wwwyyyy..", "...yyyy..." >> ]

LOCAL Width(rows) == Len(rows[1])

\* One of the Things, with its middle at x, y, and each dot `scale` pixels wide; below 0 it looks to the left.
DrawThing(name, x, y, scale) == LET p == Things[name]  s == Abs(scale) IN
    DrawPixels(p, x - (Width(p) * s) \div 2, y - (Len(p) * s) \div 2, scale, Paint)

\* The same all in one colour: a shadow, a flash, or a thing not yet found.
DrawShape(name, x, y, scale, color) == LET p == Things[name]  s == Abs(scale) IN
    DrawPixels(p, x - (Width(p) * s) \div 2, y - (Len(p) * s) \div 2, scale, [k \in DOMAIN Paint |-> color])

LOCAL Hood == << "....gggg....", "..gggggggg..", ".gggggggggg.", ".ggkkkkkkgg.", ".gkkkwkkwkg.", ".gkkkwkkwkg.", ".ggkkkkkkgg.", "..gggggggg..", ".oooooooooo.", "..gfggggfg..", "..gggggggg.." >>
LOCAL Legs == [stand |-> "...kk..kk...", run1 |-> "..kk....kk..", run2 |-> "....kkkk....", jump |-> "..kk..kk....", hurt |-> "kk........kk"]

\* The hero of the recipes, 36 pixels high, with the feet at x, y. The side is 1 or -1, and the pose "stand", "run1", "run2", "jump" or "hurt".
DrawHero(x, y, side, pose) == DrawPixels(Append(Hood, Legs[pose]), x - 18, y - 36, 3 * side, Paint)

\* The hero all in one colour.
DrawHeroShape(x, y, side, pose, color) == DrawPixels(Append(Hood, Legs[pose]), x - 18, y - 36, 3 * side, [k \in DOMAIN Paint |-> color])

\* The rectangle that a hero is, for Move and the like, by its top left corner.
Man(x, y) == Rectangle(x, y, 24, 34)

\* The hero in such a rectangle, in the pose that goes with falling at a speed of v, or with walking.
DrawMan(man, side, v) == DrawHero(man.x + 12, man.y + 34, side, IF v # 0 THEN "jump" ELSE IF (man.x \div 12) % 2 = 0 THEN "run1" ELSE "run2")

-----------------------------------------------------------------------------
(* Scenery, for a window of 640 by 360, and what is on the screen.          *)

\* A day in the hills.
Meadow == << ClearBackground(<<168, 220, 240>>), DrawCircle(520, 70, 30, <<255, 236, 160>>),
    DrawEllipse(120, 360, 260, 130, <<140, 206, 196>>), DrawEllipse(480, 380, 300, 170, <<124, 194, 180>>), DrawRectangle(0, 300, 640, 60, <<110, 180, 160>>) >>

\* The same place at night.
Night == << ClearBackground(<<24, 26, 54>>), {DrawPixel(Scatter(i) * 6 + i, Scatter(i + 50) * 2, <<200, 206, 240>>) : i \in 1..40}, DrawCircle(520, 70, 24, <<240, 236, 210>>),
    DrawEllipse(120, 360, 260, 130, <<36, 40, 78>>), DrawEllipse(480, 380, 300, 170, <<30, 34, 68>>) >>

\* The inside of somewhere.
Room == << ClearBackground(<<44, 46, 74>>), {DrawRectangle((i % 10) * 64 + 32 * ((i \div 10) % 2), (i \div 10) * 40, 62, 38, <<50, 52, 82>>) : i \in 0..89} >>

\* A floor seen from above.
Field == << ClearBackground(<<112, 176, 120>>), {DrawRectangle(Scatter(i) * 6 + i, Scatter(i + 90) * 3 + 20, 6, 3, <<96, 158, 108>>) : i \in 1..40} >>

\* Outer space.
Space == << ClearBackground(<<14, 14, 30>>), {DrawPixel((Scatter(i) * 6 + i * 3) % 640, (Scatter(i + 50) * 3 + i * 5) % 360, <<170, 176, 220>>) : i \in 1..60} >>

\* Ground to stand on, for each of some rectangles.
DrawSolids(solids) == {<< DrawRectangleRec(s, <<120, 84, 70>>), DrawRectangle(s.x, s.y, s.width, Min(s.height, 8), <<96, 190, 110>>) >> : s \in solids}

\* A gauge that is value out of most full.
DrawBar(x, y, width, height, value, most, color) ==
    << DrawRectangle(x - 2, y - 2, width + 4, height + 4, <<28, 30, 52>>), DrawRectangle(x, y, (width * Clamp(value, 0, most)) \div most, height, color) >>

\* So many hearts, out of so many.
DrawHearts(x, y, value, most) == {DrawThing(IF i <= value THEN "heart" ELSE "hollow", x + 28 * (i - 1) + 12, y + 10, 3) : i \in 1..most}

\* A line of text at the top, that can be read on any ground.
Say(text) == << DrawRectangle(0, 0, 640, 32, <<28, 30, 52, 200>>), DrawText(text, 12, 6, 20, WHITE) >>
=============================================================================
