# Worlds that go on

Simple rules on squares, and more comes out than was put in.

## Caves
Throw stones at random, and let each square do as its neighbours do.

A square with five stones or more about it becomes stone. Do that four times, and noise is a cave.

Also: cellular automaton, cave generation.

```tla
Window == [title |-> "Caves", width |-> 640, height |-> 360, tps |-> 3]
W == 32
H == 18
VARIABLES rock, seed, step
Fill(s) == {c \in Cells(W, H) : Scatter(c[1] * 31 + c[2] * 57 + s * 13) < 46 \/ c[1] \in {1, W} \/ c[2] \in {1, H}}
Init == seed = 1 /\ rock = Fill(1) /\ step = 0
Next == \E taps \in KeysPressed({"space"}) :
    IF "space" \in taps THEN seed' = (seed + 1) % 90 /\ rock' = Fill(seed') /\ step' = 0
    ELSE step' = Min(5, step + 1) /\ seed' = seed /\ rock' = IF step >= 4 THEN rock ELSE {c \in Cells(W, H) : c[1] \in {1, W} \/ c[2] \in {1, H} \/ Cardinality(Around(c) \cap rock) + One(c \in rock) >= 5}
Draw == <<ClearBackground(<<90, 76, 66>>), {DrawRectangleRec(CellRec(c, 20), <<40, 36, 52>>) : c \in rock}, DrawText(<<"cave", seed, "step", step>>, 10, 336, 20, WHITE), Say("space for another")>>
```

## Rooms and corridors
Boxes that do not touch, and a way from each to the next.

Try a place for each room, and throw it away if it lies on another. Joining them in a row makes sure that every one can be reached, and the checker makes sure of you.

Also: dungeon generation, roguelike, rooms.

```tla
Window == [title |-> "Rooms and corridors", width |-> 640, height |-> 360, tps |-> 6]
VARIABLES rooms, floor, n
Cell(r) == {<<x, y>> : x \in r.x..(r.x + r.width - 1), y \in r.y..(r.y + r.height - 1)}
Mid(r) == <<r.x + r.width \div 2, r.y + r.height \div 2>>
Between(a, b) == Min(a, b)..Max(a, b)
Way(a, b) == {<<x, a[2]>> : x \in Between(a[1], b[1])} \cup {<<b[1], y>> : y \in Between(a[2], b[2])}
Init == rooms = <<Rectangle(3, 3, 5, 4)>> /\ floor = Cell(Rectangle(3, 3, 5, 4)) /\ n = 0
Next == \E x \in 2..25, y \in {2, 5, 8, 11, 13}, w \in {4, 6}, h \in {3, 4} :
    LET r == Rectangle(x, y, w, h)  wide == Rectangle(x - 1, y - 1, w + 2, h + 2) IN
    IF n > 60 THEN rooms' = <<r>> /\ floor' = Cell(r) /\ n' = 0
    ELSE n' = n + 1 /\ IF Len(rooms) < 8 /\ ~Overlaps(wide, Range(rooms)) THEN rooms' = Append(rooms, r) /\ floor' = floor \cup Cell(r) \cup Way(Mid(rooms[Len(rooms)]), Mid(r)) ELSE UNCHANGED <<rooms, floor>>
Draw == <<ClearBackground(<<28, 30, 52>>), {DrawRectangleRec(CellRec(c, 20), <<110, 104, 140>>) : c \in floor}, [i \in DOMAIN rooms |-> DrawTextCentered(i, rooms[i].x * 20 + rooms[i].width * 10 - 20, rooms[i].y * 20 + rooms[i].height * 10 - 30, 20, WHITE)]>>
AlwaysJoined == \A i \in DOMAIN rooms : Mid(rooms[i]) \in floor
```

## A maze
Go on into the dark, and turn back when you cannot.

Keep the way that you came. From its end, step to a neighbour that was never visited and break the wall between. If there is none, go back one.

Also: maze generation, backtracking, depth first.

```tla
Window == [title |-> "A maze", width |-> 640, height |-> 360, tps |-> 60]
VARIABLES open, path
Rooms_ == {<<2 * x, 2 * y>> : x \in 1..15, y \in 1..8}
Init == open = {<<2, 2>>} /\ path = <<<<2, 2>>>>
Next ==
    IF path = <<>> THEN \E taps \in KeysPressed({"space"}) : IF "space" \in taps THEN open' = {<<2, 2>>} /\ path' = <<<<2, 2>>>> ELSE UNCHANGED <<open, path>>
    ELSE LET at == path[Len(path)]  ways == {k \in DOMAIN Toward : <<at[1] + 2 * Toward[k][1], at[2] + 2 * Toward[k][2]>> \in Rooms_ \ open} IN
         IF ways = {} THEN path' = SubSeq(path, 1, Len(path) - 1) /\ UNCHANGED open
         ELSE \E k \in ways : LET to == <<at[1] + 2 * Toward[k][1], at[2] + 2 * Toward[k][2]>> IN open' = open \cup {to, <<at[1] + Toward[k][1], at[2] + Toward[k][2]>>} /\ path' = Append(path, to)
Draw == <<ClearBackground(<<28, 30, 52>>), {DrawRectangleRec(CellRec(c, 20), <<120, 124, 170>>) : c \in open}, [i \in DOMAIN path |-> DrawRectangleRec(CellRec(path[i], 20), GOLD)], IF path = <<>> THEN Say("space for another") ELSE <<>>>>
```

## Hills from nothing
A height for a few points, and gentle ways between them.

Take a random height at every fourth place, and ease from one to the next. Add the same again, smaller and closer together. Water, sand, grass, rock: colour it by its height.

Also: noise, terrain generation, island, biome.

```tla
Window == [title |-> "Hills from nothing", width |-> 640, height |-> 360, tps |-> 20]
VARIABLES at, sea
At(x, y) == Scatter(((x * 53) + (y * 97)) % 997)
Noise(x, y, s) == LET i == x \div s  j == y \div s  u == ((x % s) * 100) \div s  v == ((y % s) * 100) \div s IN Lerp(Lerp(At(i, j), At(i + 1, j), u), Lerp(At(i, j + 1), At(i + 1, j + 1), u), v)
High(x, y) == (3 * Noise(x, y, 6) + Noise(x, y, 2)) \div 4
Init == at = <<20, 20>> /\ sea = 45
Next == \E keys \in KeysDown({"left", "right", "up", "down"}), taps \in KeysPressed({"z", "x"}) :
    at' = <<Clamp(at[1] + Axis(keys, "left", "right"), 0, 400), Clamp(at[2] + Axis(keys, "up", "down"), 0, 400)>> /\ sea' = Clamp(sea + 5 * Axis(taps, "z", "x"), 0, 90)
Ground(h) == IF h < sea - 12 THEN <<40, 90, 170>> ELSE IF h < sea THEN <<70, 140, 210>> ELSE IF h < sea + 5 THEN <<232, 214, 150>> ELSE IF h < sea + 20 THEN <<110, 180, 100>> ELSE IF h < sea + 32 THEN <<60, 130, 80>> ELSE <<150, 146, 140>>
Draw == <<ClearBackground(BLACK), {DrawRectangle(c[1] * 32 - 32, c[2] * 30 - 30, 32, 30, Ground(High(at[1] + c[1], at[2] + c[2]))) : c \in Cells(20, 12)}, Say("arrows go about, z and x move the sea")>>
```

## Sand
It falls, and where it cannot, it slides.

Each grain looks below, and then below to the sides. Work from the bottom up, or a grain falls the whole way in one tick.

Also: falling sand, powder, cellular.

```tla
Window == [title |-> "Sand", width |-> 640, height |-> 360, tps |-> 30]
W == 32
H == 17
VARIABLES sand, at, side
Rock == {<<x, 12>> : x \in 8..14} \cup {<<x, 9>> : x \in 18..25}
Init == sand = {} /\ at = <<16, 3>> /\ side = 1
Next == \E keys \in KeysDown({"mouse_left"}), m \in MousePosition(640, 360) :
    LET Free(c) == c[1] \in 1..W /\ c[2] <= H /\ c \notin Rock
        RECURSIVE Fall(_, _)
        Fall(y, now) == IF y = 0 THEN now ELSE LET row == {c \in now : c[2] = y}
                Go(c) == LET ways == SelectSeq(<<<<c[1], y + 1>>, <<c[1] + side, y + 1>>, <<c[1] - side, y + 1>>>>, LAMBDA d : Free(d) /\ d \notin now) IN IF ways = <<>> THEN c ELSE ways[1]
                moved == {Go(c) : c \in row}
            IN  Fall(y - 1, (now \ row) \cup (IF Cardinality(moved) = Cardinality(row) THEN moved ELSE {IF <<c[1], y + 1>> \in now \/ ~Free(<<c[1], y + 1>>) THEN c ELSE <<c[1], y + 1>> : c \in row}))
        cell == <<Clamp(1 + m[1] \div 20, 1, W), Clamp(1 + m[2] \div 20, 2, H)>>
    IN  at' = cell /\ side' = -side /\ sand' = LET s == Fall(H - 1, sand) IN IF "mouse_left" \in keys /\ cell \notin Rock THEN s \cup {cell} ELSE IF Cardinality(s) > 160 THEN {} ELSE s
Draw == <<ClearBackground(<<28, 30, 52>>), {DrawRectangleRec(CellRec(c, 20), GRAY) : c \in Rock}, {DrawRectangleRec(CellRec(c, 20), IF (c[1] + c[2]) % 2 = 0 THEN GOLD ELSE <<240, 190, 60>>) : c \in sand}, DrawRectangleRec(CellRec(at, 20), <<255, 255, 255, 120>>), Say("hold the mouse button")>>
```

## Fire in the wood
It goes from tree to tree, and stops where there is none.

Burning lights what is beside it, now and then. Cut a line, and the rest is saved. Change the odds a little, and it is another world: that is what tipping over means.

Also: fire spread, forest fire, percolation.

```tla
Window == [title |-> "Fire in the wood", width |-> 640, height |-> 360, tps |-> 10]
VARIABLES trees, fire, ash, t
Wood == {c \in Cells(32, 17) : c[2] > 2 /\ Scatter(c[1] * 13 + c[2] * 41) < 72}
Init == trees = Wood /\ fire = {} /\ ash = {} /\ t = 0
Next == \E taps \in KeysPressed({"mouse_left", "space"}), m \in MousePosition(640, 360) :
    LET c == <<1 + m[1] \div 20, 1 + m[2] \div 20>>  lit == {d \in trees : Beside(d) \cap fire # {} /\ Scatter(d[1] * 7 + d[2] * 3 + t) < 60} \cup (IF "mouse_left" \in taps THEN {c} \cap trees ELSE {})
        out == {d \in fire : Scatter(d[1] + d[2] * 9 + t) < 30}
    IN  t' = (t + 1) % 1000 /\ IF "space" \in taps THEN trees' = Wood /\ fire' = {} /\ ash' = {} ELSE trees' = trees \ lit /\ fire' = (fire \cup lit) \ out /\ ash' = ash \cup out
Draw == <<ClearBackground(<<96, 120, 80>>), {DrawCircle(c[1] * 20 - 10, c[2] * 20 - 10, 9, DARKGREEN) : c \in trees}, {DrawCircle(c[1] * 20 - 10, c[2] * 20 - 10, 8 + ((t + c[1]) % 3), IF (t + c[2]) % 2 = 0 THEN ORANGE ELSE YELLOW) : c \in fire}, {DrawCircle(c[1] * 20 - 10, c[2] * 20 - 10, 4, <<60, 50, 50>>) : c \in ash}, Say("click on a tree. space: a new wood")>>
```

## Water finds its way
It fills whatever is low, and then the next.

Each square with water gives to the one below, and what is over goes to the sides. Count it in drops, and none may be lost.

Also: fluid, liquid simulation, flow.

```tla
Window == [title |-> "Water finds its way", width |-> 640, height |-> 360, tps |-> 15]
Map == <<"................", "................", "..#.........#...", "..####...####...", "................", ".....#....#.....", ".....######.....", "#..............#", "################">>
Rock == CellsWith(Map, {"#"})
Most == 8
VARIABLES water, on
Init == water = [c \in Cells(16, 9) |-> 0] /\ on = TRUE
Room_(w, c) == IF c \notin DOMAIN w \/ c \in Rock THEN 0 ELSE Most - w[c]
Next == \E taps \in KeysPressed({"space"}) :
    LET down(c) == <<c[1], c[2] + 1>>  up(c) == <<c[1], c[2] - 1>>
        falls(c) == Min(water[c], Room_(water, down(c)))
        fell == [c \in DOMAIN water |-> water[c] - falls(c) + (IF up(c) \in DOMAIN water THEN falls(up(c)) ELSE 0)]
        flow(c, d) == IF d \notin DOMAIN fell \/ {c, d} \cap Rock # {} \/ Room_(fell, down(c)) > 0 THEN 0 ELSE Max(0, (fell[c] - fell[d]) \div 3)
        L(c) == <<c[1] - 1, c[2]>>  R(c) == <<c[1] + 1, c[2]>>
        even == [c \in DOMAIN fell |-> fell[c] - flow(c, L(c)) - flow(c, R(c)) + (IF L(c) \in DOMAIN fell THEN flow(L(c), c) ELSE 0) + (IF R(c) \in DOMAIN fell THEN flow(R(c), c) ELSE 0)]
    IN  on' = (IF "space" \in taps THEN ~on ELSE on) /\ water' = IF on THEN [even EXCEPT ![<<8, 1>>] = Min(Most, @ + 4)] ELSE even
Draw == <<ClearBackground(<<200, 220, 230>>), {DrawRectangleRec(CellRec(c, 40), <<120, 84, 70>>) : c \in Rock}, {IF water[c] = 0 THEN <<>> ELSE DrawRectangle(c[1] * 40 - 40, c[2] * 40 - 5 * water[c], 40, 5 * water[c], <<50, 120, 210, 220>>) : c \in DOMAIN water}, Say("space turns the tap")>>
AlwaysWithinItsSquare == \A c \in DOMAIN water : water[c] \in 0..Most
```

## Blocks that fall when they can
Take one away, and what was on it comes down.

After every change, let each thing with nothing under it fall one square, and look again. Chains come by themselves, and are the best thing in such games.

Also: gravity blocks, collapse, chain, same colour.

```tla
Window == [title |-> "Blocks that fall when they can", width |-> 640, height |-> 360, tps |-> 12]
VARIABLES blocks, score
Kind(c) == 1 + ((c[1] * 7 + c[2] * 11 + (c[1] * c[2])) % 4)
Init == blocks = [c \in {c \in Cells(10, 8) : c[2] > 2} |-> Kind(c)] /\ score = 0
Next == \E taps \in KeysPressed({"mouse_left"}), m \in MousePosition(640, 360) :
    LET c == <<1 + (m[1] - 120) \div 40, 1 + (m[2] - 36) \div 40>>
        loose == {d \in DOMAIN blocks : d[2] < 8 /\ <<d[1], d[2] + 1>> \notin DOMAIN blocks}
        To(d) == IF d \in loose THEN <<d[1], d[2] + 1>> ELSE d
        fallen == [e \in {To(d) : d \in DOMAIN blocks} |-> blocks[CHOOSE d \in DOMAIN blocks : To(d) = e]]
        same == IF c \in DOMAIN blocks THEN Reachable({c}, {d \in DOMAIN blocks : blocks[d] = blocks[c]}) ELSE {}
    IN  IF loose # {} THEN blocks' = fallen /\ UNCHANGED score
        ELSE IF Cardinality(DOMAIN blocks) < 8 THEN blocks' = [d \in {d \in Cells(10, 8) : d[2] > 2} |-> Kind(<<d[1] + score, d[2]>>)] /\ UNCHANGED score
        ELSE IF "mouse_left" \in taps /\ Cardinality(same) > 1 THEN blocks' = [d \in DOMAIN blocks \ same |-> blocks[d]] /\ score' = score + Cardinality(same) * Cardinality(same) ELSE UNCHANGED <<blocks, score>>
Draw == <<Room, {DrawRectangleRounded(Rectangle(122 + 40 * (c[1] - 1), 38 + 40 * (c[2] - 1), 36, 36), 30, 4, <<RED, GOLD, LIME, SKYBLUE>>[blocks[c]]) : c \in DOMAIN blocks}, Say("click where two or more are alike. " \o ToString(score))>>
Sound == IF score' > score THEN PlayToneEx("square", 300, 300 + 20 * (score' - score), 120, 30) ELSE <<>>
```

## Three alike
Change two, and three in a line are gone.

Only a change that makes a line is a change. What falls into place may make another, and nobody had planned it.

Also: match three, swap, cascade.

```tla
Window == [title |-> "Three alike", width |-> 640, height |-> 360, tps |-> 8]
N == 8
VARIABLES board, at, held, score
What == <<"gem", "heart", "star", "potion", "coin">>
Lines(b) == UNION {{c, d, e} : <<c, d, e>> \in {t \in {<<c, <<c[1] + k[1], c[2] + k[2]>>, <<c[1] + 2 * k[1], c[2] + 2 * k[2]>>>> : c \in Cells(N, N), k \in {<<1, 0>>, <<0, 1>>}} : t[3] \in Cells(N, N) /\ b[t[1]] = b[t[2]] /\ b[t[2]] = b[t[3]] /\ b[t[1]] > 0}}
Init == board = [c \in Cells(N, N) |-> 1 + ((c[1] + 2 * c[2]) % 5)] /\ at = <<4, 4>> /\ held = FALSE /\ score = 0
Next == \E taps \in KeysPressed(DOMAIN Toward \cup {"space"}), new \in 1..5 :
    LET gone == Lines(board)  holes == {c \in DOMAIN board : board[c] = 0}
        to == <<Clamp(at[1] + Axis(taps, "left", "right"), 1, N), Clamp(at[2] + Axis(taps, "up", "down"), 1, N)>>
        swap == [board EXCEPT ![at] = board[to], ![to] = board[at]]
    IN  IF gone # {} THEN board' = [c \in DOMAIN board |-> IF c \in gone THEN 0 ELSE board[c]] /\ score' = score + Cardinality(gone) /\ UNCHANGED <<at, held>>
        ELSE IF holes # {} THEN /\ UNCHANGED <<at, held, score>>
             /\ board' = [c \in DOMAIN board |-> LET deep(x) == Cardinality({h \in holes : h[1] = c[1] /\ h[2] > x})  low == {y \in 1..N : board[<<c[1], y>>] = 0} IN
                    IF low = {} THEN board[c] ELSE LET y == CHOOSE y \in low : \A z \in low : z <= y IN IF c[2] > y THEN board[c] ELSE IF c[2] = 1 THEN 1 + ((new + c[1] * 3 + score) % 5) ELSE board[<<c[1], c[2] - 1>>]]
        ELSE IF held /\ to # at THEN held' = FALSE /\ UNCHANGED score /\ (IF Lines(swap) # {} THEN board' = swap /\ at' = to ELSE UNCHANGED <<board, at>>)
        ELSE held' = (IF "space" \in taps THEN ~held ELSE held) /\ at' = (IF held THEN at ELSE to) /\ UNCHANGED <<board, score>>
Draw == <<Room, {IF board[c] = 0 THEN <<>> ELSE DrawThing(What[board[c]], 140 + 40 * c[1], 14 + 38 * c[2], 3) : c \in DOMAIN board}, DrawRectangleLinesEx(Rectangle(121 + 40 * at[1], 38 * at[2] - 5, 38, 38), IF held THEN 4 ELSE 2, IF held THEN GOLD ELSE WHITE), DrawText(score, 520, 160, 40, GOLD), DrawText("space, and then a way", 10, 338, 20, GRAY)>>
```

## Mines
A number says how many are near, and all the rest is thinking.

Put the mines down only after the first click, so that it can never be the last. Where there is no mine near, open the neighbours too.

Also: minesweeper, flood fill, deduction.

```tla
Window == [title |-> "Mines", width |-> 640, height |-> 360, tps |-> 20]
Board == Cells(12, 8)
VARIABLES mines, open, over, s
Near(c, m) == Cardinality(Around(c) \cap m)
Init == mines = {} /\ open = {} /\ over = FALSE /\ s = 1
Next == \E taps \in KeysPressed({"mouse_left"}), m \in MousePosition(640, 360) : s' = (s % 97) + 1 /\
    LET c == <<1 + (m[1] - 80) \div 40, 1 + (m[2] - 36) \div 40>>
        now == TLCEval(IF mines = {} THEN {d \in Board : Scatter(d[1] * 17 + d[2] * 29 + s * 7) < 14 /\ d \notin Around(c) \cup {c}} ELSE mines)
        zero == TLCEval({d \in Board \ now : Near(d, now) = 0})
        shown == IF c \in zero THEN LET z == TLCEval(Reachable({c}, zero)) IN z \cup ((UNION {Around(d) : d \in z}) \cap Board) ELSE {c}
    IN  IF "mouse_left" \notin taps \/ (~over /\ c \notin Board) THEN UNCHANGED <<mines, open, over>>
        ELSE IF over \/ (mines # {} /\ open = Board \ mines) THEN mines' = {} /\ open' = {} /\ over' = FALSE
        ELSE mines' = now /\ open' = open \cup shown /\ over' = (c \in now)
Draw == <<Room, {LET x == 80 + 40 * (c[1] - 1)  y == 36 + 40 * (c[2] - 1)  n == Near(c, mines) IN IF c \in open THEN <<DrawRectangle(x + 1, y + 1, 38, 38, <<214, 218, 230>>), IF c \in mines THEN DrawThing("bomb", x + 20, y + 20, 4) ELSE IF n > 0 THEN DrawTextCentered(n, x + 20, y + 6, 30, <<BLUE, DARKGREEN, RED, PURPLE, MAROON, BLACK, BLACK, BLACK>>[n]) ELSE <<>>>> ELSE DrawRectangle(x + 1, y + 1, 38, 38, <<110, 116, 170>>) : c \in Board}, Say(IF over THEN "oh. click for another" ELSE IF mines # {} /\ open = Board \ mines THEN "all found!" ELSE "click")>>
```

## Lights out
Each switch turns its neighbours as well.

Begin with all of them dark and press at random: then it can surely be solved. The shortest way is a question for the checker.

Also: toggle puzzle, neighbours.

```tla
Window == [title |-> "Lights out", width |-> 640, height |-> 360, tps |-> 20]
N == 4
VARIABLES lit, at
Cross(c) == ({c} \cup Beside(c)) \cap Cells(N, N)
Flip(s, c) == (s \ Cross(c)) \cup (Cross(c) \ s)
Init == lit = Flip(Flip(Flip({}, <<1, 1>>), <<3, 2>>), <<2, 4>>) /\ at = <<2, 2>>
Next == \E taps \in KeysPressed(DOMAIN Toward \cup {"space"}) : at' = <<Clamp(at[1] + Axis(taps, "left", "right"), 1, N), Clamp(at[2] + Axis(taps, "up", "down"), 1, N)>> /\ lit' = IF "space" \in taps THEN Flip(lit, at) ELSE lit
Won == lit = {}
Draw == <<Night, {<<IF c \in lit THEN DrawCircleGradient(140 + 72 * c[1], 10 + 72 * c[2], 50, <<255, 220, 120, 160>>, <<255, 220, 120, 0>>) ELSE <<>>, DrawRectangleRounded(Rectangle(110 + 72 * c[1], 72 * c[2] - 20, 60, 60), 30, 6, IF c \in lit THEN GOLD ELSE <<60, 64, 100>>)>> : c \in Cells(N, N)}, DrawRectangleLinesEx(Rectangle(107 + 72 * at[1], 72 * at[2] - 23, 66, 66), 3, WHITE), Say(IF Won THEN "good night" ELSE "arrows, and space. all of them are to be dark")>>
```

## Two and two are four
Everything slides, and what is alike becomes one.

Push a row together by taking the empty ones out, join equals once, and fill up. Do it for one direction only, and turn the board for the others.

Also: merge, 2048, sliding numbers.

```tla
Window == [title |-> "Two and two are four", width |-> 640, height |-> 360, tps |-> 20]
VARIABLE board      \* rows of numbers, 0 is empty
RECURSIVE Join(_)
Join(s) == IF Len(s) < 2 THEN s ELSE IF s[1] = s[2] THEN <<2 * s[1]>> \o Join(SubSeq(s, 3, Len(s))) ELSE <<s[1]>> \o Join(Tail(s))
Push(row) == LET j == Join(SelectSeq(row, LAMBDA v : v > 0)) IN [i \in 1..4 |-> IF i <= Len(j) THEN j[i] ELSE 0]
Turned(b) == [y \in 1..4 |-> [x \in 1..4 |-> b[x][y]]]
Back(b) == [y \in 1..4 |-> [x \in 1..4 |-> b[y][5 - x]]]
Left(b) == [y \in 1..4 |-> Push(b[y])]
Go(b, k) == CASE k = "left" -> Left(b) [] k = "right" -> Back(Left(Back(b))) [] k = "up" -> Turned(Left(Turned(b))) [] OTHER -> Turned(Back(Left(Back(Turned(b)))))
Empty(b) == {c \in Cells(4, 4) : b[c[2]][c[1]] = 0}
Init == board = <<<<0, 2, 0, 0>>, <<0, 0, 0, 0>>, <<0, 0, 2, 0>>, <<0, 0, 0, 0>>>>
Next == \E taps \in KeysPressed(DOMAIN Toward) : \E k \in taps : LET b == Go(board, k) IN b # board /\ \E c \in Empty(b), v \in {2, 2, 4} : board' = [b EXCEPT ![c[2]][c[1]] = v]
Color(v) == IF v = 0 THEN <<70, 74, 120>> ELSE IF v = 2 THEN BEIGE ELSE IF v = 4 THEN GOLD ELSE IF v = 8 THEN ORANGE ELSE IF v < 64 THEN RED ELSE IF v < 256 THEN MAROON ELSE PURPLE
Draw == <<Room, {LET v == board[c[2]][c[1]] IN <<DrawRectangleRounded(Rectangle(100 + 84 * c[1], 76 * c[2] - 34, 78, 70), 16, 6, Color(v)), IF v = 0 THEN <<>> ELSE DrawTextCentered(v, 139 + 84 * c[1], 76 * c[2] - 14, 30, IF v < 8 THEN BLACK ELSE WHITE)>> : c \in Cells(4, 4)}, Say("arrows")>>
AlwaysSomething == Cardinality(Empty(board)) < 16
```

## Hunters and hares
Many hares feed many hunters, who eat the hares.

Two kinds, each with its own small rule, and the numbers swing for ever, or until one of them is gone. Make a world of them, and you need no story.

Also: predator and prey, ecosystem, simulation.

```tla
Window == [title |-> "Hunters and hares", width |-> 640, height |-> 360, tps |-> 8]
VARIABLES hares, foxes, t, past
W == 30
H == 15
Init == hares = {c \in Cells(W, H) : Scatter(c[1] * 5 + c[2] * 23) < 25} /\ foxes = {[at |-> <<5 * i, 3 * i - 1>>, fed |-> 12] : i \in 1..5} /\ t = 0 /\ past = <<>>
Step(c, n) == LET k == <<"left", "right", "up", "down">>[1 + (Scatter(c[1] * 3 + c[2] * 7 + n) % 4)] IN <<Clamp(c[1] + Toward[k][1], 1, W), Clamp(c[2] + Toward[k][2], 1, H)>>
Next ==
    LET near(f) == Beside(f.at) \cap hares
        moved == {LET n == near(f) IN IF n # {} THEN [at |-> CHOOSE c \in n : TRUE, fed |-> f.fed + 5] ELSE [at |-> Step(f.at, t), fed |-> f.fed - 1] : f \in foxes}
        eaten == {f.at : f \in moved}
        born == {[at |-> Step(f.at, t + 3), fed |-> 8] : f \in {f \in moved : f.fed > 24}}
        grown == {Step(c, t + 5) : c \in {c \in hares : Scatter(c[1] * 11 + c[2] + t) < 22}}
    IN  IF hares = {} \/ foxes = {} THEN (hares' = {c \in Cells(W, H) : Scatter(c[1] * 5 + c[2] * 23 + t) < 25} /\ foxes' = {[at |-> <<5 * i, 3 * i - 1>>, fed |-> 12] : i \in 1..5} /\ t' = (t + 1) % 97 /\ past' = <<>>)
        ELSE hares' = (hares \cup grown) \ eaten /\ foxes' = {[f EXCEPT !.fed = IF @ > 24 THEN 10 ELSE @] : f \in {f \in moved : f.fed > 0}} \cup born /\ t' = (t + 1) % 997 /\ past' = Append(IF Len(past) > 120 THEN Tail(past) ELSE past, <<Cardinality(hares), Cardinality(foxes)>>)
Draw == <<ClearBackground(<<112, 176, 120>>), {DrawCircle(c[1] * 21 - 6, c[2] * 20, 6, WHITE) : c \in hares}, {DrawCircle(f.at[1] * 21 - 6, f.at[2] * 20, 8, ORANGE) : f \in foxes}, DrawRectangle(0, 310, 640, 50, <<28, 30, 52>>), [i \in DOMAIN past |-> <<DrawRectangle(5 * i, 356 - past[i][1] \div 6, 4, 2, WHITE), DrawRectangle(5 * i, 356 - past[i][2], 4, 2, ORANGE)>>]>>
```

## A field to sow
What is planted grows while you do something else.

Each plot has an age, and its picture goes with it. Give it a while of being ripe and not for ever, and there is something to come back for.

Also: farming, crops, growth, harvest.

```tla
VARIABLES plots, at, corn
Ripe == 300
Init == plots = [i \in 1..12 |-> 0] /\ at = 1 /\ corn = 3
Next == \E taps \in KeysPressed(DOMAIN Toward \cup {"space"}) :
    LET do == "space" \in taps  p == plots[at]  sow == do /\ p = 0 /\ corn > 0  reap == do /\ p \in Ripe..(2 * Ripe) IN
    /\ at' = Clamp(at + Axis(taps, "left", "right") + 6 * Axis(taps, "up", "down"), 1, 12) /\ corn' = Min(99, corn - One(sow) + 3 * One(reap))
    /\ plots' = [i \in 1..12 |-> IF i = at /\ sow THEN 1 ELSE IF (i = at /\ reap) \/ plots[i] > 2 * Ripe THEN 0 ELSE IF plots[i] > 0 THEN plots[i] + 1 ELSE 0]
Draw == <<Meadow, DrawRectangle(0, 100, 640, 260, <<96, 170, 100>>), {LET x == 70 + 100 * ((i - 1) % 6)  y == 170 + 110 * ((i - 1) \div 6)  a == plots[i] IN <<DrawRectangleRounded(Rectangle(x - 40, y - 24, 80, 60), 20, 6, <<120, 84, 60>>), IF a = 0 THEN <<>> ELSE {DrawRectangle(x + 16 * k - 2, y + 26 - Min(44, a \div 7), 4, Min(44, a \div 7), IF a < Ripe THEN LIME ELSE IF a < 2 * Ripe - 60 THEN GOLD ELSE BROWN) : k \in -2..2}, IF i = at THEN DrawRectangleLinesEx(Rectangle(x - 42, y - 26, 84, 64), 3, WHITE) ELSE <<>>>> : i \in 1..12}, Say("space sows, and reaps what is gold. corn: " \o ToString(corn))>>
AlwaysACorn == corn >= 0
```

## Belts and boxes
Things go from square to square, and a machine is a picture of it.

Each belt hands on what it has, if the next is free. A row that stands still says at once where the trouble is.

Also: factory, conveyor, automation, logistics.

```tla
Window == [title |-> "Belts and boxes", width |-> 640, height |-> 360, tps |-> 6]
Belt == <<<<2, 3>>, <<3, 3>>, <<4, 3>>, <<5, 3>>, <<6, 3>>, <<7, 3>>, <<7, 4>>, <<7, 5>>, <<7, 6>>, <<8, 6>>, <<9, 6>>, <<10, 6>>, <<11, 6>>, <<12, 6>>, <<13, 6>>, <<14, 6>>>>
VARIABLES has, next, sent, shut
Init == has = [i \in DOMAIN Belt |-> 0] /\ next = 1 /\ sent = 0 /\ shut = FALSE
Next == \E taps \in KeysPressed({"space"}) :
    LET last == Len(Belt)  RECURSIVE Free(_)  Free(i) == IF i > last THEN ~shut ELSE has[i] = 0 \/ Free(i + 1)
        make == Free(1) /\ next % 2 = 1
    IN  /\ shut' = (IF "space" \in taps THEN ~shut ELSE shut) /\ next' = (next + 1) % 1000 /\ sent' = (IF has[last] # 0 /\ ~shut THEN (sent + 1) % 1000 ELSE sent)
        /\ has' = [i \in DOMAIN Belt |-> IF ~Free(i) THEN has[i] ELSE IF i = 1 THEN (IF make THEN next ELSE 0) ELSE has[i - 1]]
Draw == <<Room, [i \in DOMAIN Belt |-> <<DrawRectangleRec(CellRec(Belt[i], 40), DARKGRAY), DrawRectangleLines(Belt[i][1] * 40 - 40, Belt[i][2] * 40 - 40, 40, 40, BLACK)>>], [i \in DOMAIN Belt |-> IF has[i] = 0 THEN <<>> ELSE Smooth(<<"box", has[i]>>, 160, DrawThing("crate", Belt[i][1] * 40 - 20, Belt[i][2] * 40 - 20, 3))], DrawRectangle(560, 192, 60, 56, IF shut THEN RED ELSE LIME), DrawTextCentered(sent, 590, 206, 30, BLACK), Say("space shuts the door at the end")>>
AlwaysApart == \A i, j \in DOMAIN has : i # j /\ has[i] # 0 => has[i] # has[j]
```

## A lift with a mind
It goes on in one way as long as anybody there wants it.

Keep the direction while there is a call ahead, and turn only then. Nobody waits for ever, and this is the sort of claim that a checker is for.

Also: elevator, scheduling, queue.

```tla
Window == [title |-> "A lift with a mind", width |-> 640, height |-> 360, tps |-> 6]
VARIABLES at, way, calls, door
Init == at = 1 /\ way = 1 /\ calls = {} /\ door = 0
Next == \E taps \in KeysPressed({"1", "2", "3", "4"}) :
    LET new == calls \cup {n \in 1..4 : ToString(n) \in taps}  ahead == {c \in new : (c - at) * way > 0}  back == {c \in new : (c - at) * way < 0} IN
    IF at \in new THEN calls' = new \ {at} /\ door' = 4 /\ UNCHANGED <<at, way>>
    ELSE IF door > 0 THEN door' = door - 1 /\ calls' = new /\ UNCHANGED <<at, way>>
    ELSE /\ calls' = new /\ door' = 0 /\ way' = (IF ahead = {} /\ back # {} THEN -way ELSE way) /\ at' = IF new = {} THEN at ELSE at + way'
Draw == <<Room, {<<DrawRectangle(200, 340 - 76 * n + 70, 300, 4, GRAY), DrawText(n, 170, 340 - 76 * n + 40, 30, IF n \in calls THEN GOLD ELSE GRAY)>> : n \in 1..4}, Smooth("lift", 166, <<DrawRectangle(300, 340 - 76 * at + 8, 70, 62, BEIGE), DrawRectangle(300 + (IF door > 0 THEN 0 ELSE 34), 340 - 76 * at + 8, IF door > 0 THEN 8 ELSE 2, 62, BROWN), DrawRectangle(IF door > 0 THEN 362 ELSE 334, 340 - 76 * at + 8, IF door > 0 THEN 8 ELSE 2, 62, BROWN)>>), Say("1, 2, 3, 4")>>
AlwaysInTheHouse == at \in 1..4
```

## Traffic
Everybody drives as fast as they can, and there is a jam that nobody made.

Go a little faster each tick, never so far as the car ahead, and now and then be careless. That is all, and it is every motorway.

Also: traffic jam, cars, simulation, emergent.

```tla
Window == [title |-> "Traffic", width |-> 640, height |-> 360, tps |-> 8]
N == 11
Long == 60
VARIABLES at, v, t
Init == at = [i \in 1..N |-> 5 * i] /\ v = [i \in 1..N |-> 0] /\ t = 0
Next == \E keys \in KeysDown({"space"}) :
    LET Gap(i) == LET a == at[(i % N) + 1] IN ((a - at[i] + Long) % Long) - 1
        Want(i) == IF i = 1 /\ "space" \in keys THEN 0 ELSE Max(0, Min(Min(v[i] + 1, 4), Gap(i)) - One(Scatter(i * 31 + t * 7) < 15))
    IN  t' = (t + 1) % 991 /\ v' = [i \in 1..N |-> Min(Want(i), Gap(i))] /\ at' = [i \in 1..N |-> (at[i] + v'[i]) % Long]
Place(p) == Polar(<<320, 190>>, 6 * p, 120)
Draw == <<Field, DrawRing(<<320, 190>>, 98, 142, 0, 360, 60, <<70, 74, 90>>), [i \in 1..N |-> LET p == Place(at[i]) IN DrawRectanglePro(Rectangle(p[1], p[2], 22, 12), <<11, 6>>, 6 * at[i] + 90, IF i = 1 THEN GOLD ELSE IF v[i] = 0 THEN RED ELSE SKYBLUE)], Say("hold space: the yellow one brakes")>>
AlwaysApart == \A i, j \in 1..N : i # j => at[i] # at[j]
```

## Rules that meet
Simple laws between elements let players invent things you never scripted.

Apply every rule everywhere: fire burns grass, wind spreads fire to the next tile, water puts fire out, and rising heat lifts the hero. Keep the rules global so surprises stay fair.

Also: systems that collide, emergent, chemistry, fire grass wind water.

```tla
With == 1
N == 4
Grass == {1, 2, 3}
VARIABLES me, fire, water, air
Init == me = 1 /\ fire = {2} /\ water = {} /\ air = 0
Next == \E taps \in KeysPressed({"left", "right", "1", "2", "3", "space"}) :
    LET to == Clamp(me + Axis(taps, "left", "right"), 1, N)
        f1 == IF "1" \in taps THEN fire \cup {to} ELSE fire
        w1 == IF "2" \in taps THEN water \cup {to} ELSE water
        spread == IF With = 1 /\ "3" \in taps THEN {i + 1 : i \in f1} \cap Grass ELSE {}
        f2 == (f1 \cup spread) \ (IF With = 1 THEN w1 ELSE {})
        w2 == IF With = 1 THEN w1 \ f1 ELSE w1
        lift == IF "space" \in taps THEN (IF With = 1 /\ to \in f2 THEN 2 ELSE 1) ELSE 0
    IN  me' = to /\ fire' = f2 /\ water' = w2 /\ air' = lift
TileX(i) == 80 + 120 * (i - 1)
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}),
          {<<IF i \in Grass THEN DrawRectangle(TileX(i), 290, 100, 14, <<90, 190, 90>>) ELSE <<>>,
             IF i \in water THEN DrawRectangle(TileX(i), 292, 100, 12, SKYBLUE) ELSE <<>>,
             IF i \in fire THEN DrawThing("torch", TileX(i) + 50, 266, 5) ELSE <<>> >> : i \in 1..N},
          DrawHero(TileX(me) + 50, 300 - 46 * air, 1, IF air > 0 THEN "jump" ELSE "stand"),
          Say("1 fire, 2 water, 3 wind, space glide on fire")>>
NeverWetFire == \A i \in 1..N : ~(i \in fire /\ i \in water)
```
