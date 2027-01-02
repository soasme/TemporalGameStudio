-------------------------------- MODULE Hive --------------------------------
(* Click for honey, then let the bees make it. Fill the jar to win.        *)
EXTENDS Studio

CONSTANTS Goal, Room, MaxHives, MaxFlowers, Beat
VARIABLES honey,     \* in the jar, never more than Goal
          earned,    \* all the honey that ever came in, to check the till against
          bees, hives, flowers,
          clock      \* the bees bring honey when it is Beat - 1
vars == <<honey, earned, bees, hives, flowers, clock>>

\* What the next one costs. Each costs more than the last.
BeeCost    == 6 + 2 * bees          \* a hive holds Room bees
HiveCost   == 30 * hives
FlowerCost == 25 * (flowers + 1)    \* a flower makes each bee bring one more
\* What all the ones bought so far cost in all. Change it with the costs above.
Paid(n, first, step) == n * first + step * ((n * (n - 1)) \div 2)

Click  == {"space", "mouse_left"}
Won    == honey = Goal
Window == [title |-> "Hive", width |-> 640, height |-> 360, tps |-> 10]

Init == honey = 0 /\ earned = 0 /\ bees = 0 /\ hives = 1 /\ flowers = 0 /\ clock = 0

Tick(taps) ==
    LET bee    == "1" \in taps /\ bees < hives * Room /\ honey >= BeeCost
        hive   == ~bee /\ "2" \in taps /\ hives < MaxHives /\ honey >= HiveCost
        flower == ~bee /\ ~hive /\ "3" \in taps /\ flowers < MaxFlowers /\ honey >= FlowerCost
        price  == IF bee THEN BeeCost ELSE IF hive THEN HiveCost ELSE IF flower THEN FlowerCost ELSE 0
        made   == (IF taps \cap Click # {} THEN 1 ELSE 0) + (IF clock = Beat - 1 THEN bees * (1 + flowers) ELSE 0)
        now    == Min(Goal, honey - price + made)
    IN  /\ honey' = now
        /\ earned' = earned + (now - honey) + price
        /\ bees' = bees + (IF bee THEN 1 ELSE 0)
        /\ hives' = hives + (IF hive THEN 1 ELSE 0)
        /\ flowers' = flowers + (IF flower THEN 1 ELSE 0)
        /\ clock' = (clock + 1) % Beat

Again == honey' = 0 /\ earned' = 0 /\ bees' = 0 /\ hives' = 1 /\ flowers' = 0 /\ clock' = 0

Next ==
    \E taps \in KeysPressed(Click \cup {"1", "2", "3"}) :
        IF Won THEN "space" \in taps /\ Again ELSE Tick(taps)

Cell(x, y, r, color) == << DrawPoly(<<x, y>>, 6, r, 30, color), DrawPolyLines(<<x, y>>, 6, r, 30, BROWN), DrawCircle(x, y + 8, r \div 4, DARKBROWN) >>
Bee(j) ==
    LET x == 176 + 70 * ((j - 1) \div Room) + 13 * ((j - 1) % Room)  y == 156 + 14 * ((j - 1) % 3)
    IN  << DrawEllipse(x, y, 8, 5, GOLD), DrawRectangle(x - 2, y - 5, 3, 10, BLACK),
           Animation(150, << DrawEllipse(x, y - 8, 4, 6, SKYBLUE), DrawEllipse(x, y - 5, 5, 3, SKYBLUE) >>) >>
Flower(f) == << DrawRectangle(190 + 50 * f, 300, 4, 30, DARKGREEN), DrawPoly(<<192 + 50 * f, 296>>, 6, 14, 0, PINK), DrawCircle(192 + 50 * f, 296, 6, YELLOW) >>
Shop(y, label, price, full, open) ==
    << DrawRectangleRounded(Rectangle(440, y, 180, 56), 20, 6, IF open THEN <<255, 244, 190>> ELSE LIGHTGRAY),
       DrawText(label, 452, y + 8, 20, DARKBROWN), DrawText(IF full THEN "no room" ELSE <<price, "honey">>, 452, y + 32, 16, BROWN) >>
Draw == <<
    ClearBackground(<<140, 200, 120>>),
    DrawRectangle(0, 330, 640, 30, DARKGREEN),
    DrawRectangleRounded(Rectangle(30, 40, 100, 260), 15, 6, WHITE),
    DrawRectangle(36, 294 - (248 * honey) \div Goal, 88, (248 * honey) \div Goal, GOLD),
    DrawTextCentered(honey, 80, 310, 24, DARKBROWN),
    [i \in 1..hives |-> Cell(200 + 70 * (i - 1), 110, 30, ORANGE)],
    [j \in 1..bees |-> Bee(j)],
    [f \in 1..flowers |-> Flower(f)],
    Shop(40, "1  bee", BeeCost, bees = hives * Room, bees < hives * Room /\ honey >= BeeCost),
    Shop(110, "2  hive", HiveCost, hives = MaxHives, hives < MaxHives /\ honey >= HiveCost),
    Shop(180, "3  flower", FlowerCost, flowers = MaxFlowers, flowers < MaxFlowers /\ honey >= FlowerCost),
    DrawRectangle(440, 260, (180 * (clock + 1)) \div Beat, 8, ORANGE),
    DrawText("space or click: honey", 440, 280, 18, DARKBROWN),
    IF Won THEN DrawTextCentered("the jar is full! space", 320, 6, 24, WHITE) ELSE <<>>
  >>
Sound   == IF honey' = Goal THEN PlayTune(<<MidiNote(60), MidiNote(64), MidiNote(67), MidiNote(72)>>, 120, "triangle", 50)
           ELSE IF bees' + hives' + flowers' > bees + hives + flowers THEN PlayTone(520, 90)
           ELSE IF honey' > honey THEN PlayTone(300, 20) ELSE <<>>
Effects == IF honey' > honey /\ honey' # Goal THEN Burst(<<80, 40>>, 3, GOLD, 60, 300) ELSE <<>>

InTheJar   == honey <= Goal /\ bees <= hives * Room
\* What is in the jar and what was paid for the bees, hives and flowers is all that ever came in.
TillIsHonest == earned = honey + Paid(bees, 6, 2) + Paid(hives - 1, 30, 30) + Paid(flowers, 25, 25)
=============================================================================
