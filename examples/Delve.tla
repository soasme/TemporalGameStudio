------------------------------- MODULE Delve --------------------------------
(* Down through the slimes, a step at a time. You move; every other turn,
   those who have seen you move too. Walk into one to strike it.           *)
EXTENDS Studio, Grid

CONSTANTS Starts,   \* the floors to start from
          Through   \* do the stairs lead to the next floor? To check, each floor is a game of its own

VARIABLES floor,
          hero,     \* a cell
          hp,
          slimes,   \* the cells they are in
          potions,
          turn,     \* 0 or 1: the slimes move after 1
          phase     \* "play", "dead" or "won"
vars == <<floor, hero, hp, slimes, potions, turn, phase>>

\* # wall   s slime   p potion   > stairs   @ start
Floors == <<
  << "############",
     "#@  #      #",
     "#   #  s   #",
     "#   #   ####",
     "#          #",
     "####  #    #",
     "#   p #    #",
     "#     #   >#",
     "############" >>,
  << "############",
     "#>   #    @#",
     "#  s #     #",
     "#    ## ####",
     "## ###   p #",
     "#        s #",
     "#    ##    #",
     "#    #     #",
     "############" >>,
  << "############",
     "#@    s   ##",
     "#  ##     ##",
     "## #  ##   #",
     "#p    ##   #",
     "####  ##   #",
     "#  s    ## #",
     "# > #      #",
     "############" >> >>

Px     == 48
Cols   == 12
Rows   == 9
MaxHp  == 3
Sight  == 3         \* in steps
Window == [title |-> "Delve", width |-> Cols * Px, height |-> (Rows + 1) * Px, tps |-> 30]

Per(chars) == [f \in DOMAIN Floors |-> CellsWith(Floors[f], chars)]
Walls      == Per({"#"})
Stairs     == Per({">"})
Start      == [f \in DOMAIN Floors |-> CHOOSE c \in CellsWith(Floors[f], {"@"}) : TRUE]

Init ==
    /\ floor \in Starts
    /\ hero = Start[floor]
    /\ hp = MaxHp
    /\ slimes = CellsWith(Floors[floor], {"s"})
    /\ potions = CellsWith(Floors[floor], {"p"})
    /\ turn = 0
    /\ phase = "play"
Won == phase = "won"

-----------------------------------------------------------------------------
\* Where a slime at s can go, to be nearer to the hero at h, if it sees him and there is room.
Nearer(s, h, taken) ==
    LET ways == {c \in Beside(s) \ (Walls[floor] \cup taken \cup {h}) : Steps(c, h) < Steps(s, h)}
    IN  IF Steps(s, h) > Sight \/ ways = {} THEN {s} ELSE ways

\* Every way that all of them can go, each to a cell of its own. The dice pick one.
RECURSIVE Crawls(_, _, _)
Crawls(left, there, h) ==
    IF left = {} THEN {there}
    ELSE LET s == CHOOSE s \in left : TRUE
         IN  UNION {Crawls(left \ {s}, there \cup {c}, h) : c \in Nearer(s, h, (left \cup there) \ {s})}

Enter(f, health) ==
    /\ floor' = f
    /\ hero' = Start[f]
    /\ hp' = health
    /\ slimes' = CellsWith(Floors[f], {"s"})
    /\ potions' = CellsWith(Floors[f], {"p"})
    /\ turn' = 0
    /\ phase' = "play"

\* A step that way, or a blow at the slime that is there. <<0, 0>> is to wait.
Act(way) ==
    LET to     == <<hero[1] + way[1], hero[2] + way[2]>>
        alive  == slimes \ {to}
        h      == IF to \in slimes THEN hero ELSE to
        bites  == IF turn = 1 THEN Cardinality({s \in alive : Steps(s, h) = 1}) ELSE 0
        health == Max(0, Min(MaxHp, hp + IF h \in potions THEN 1 ELSE 0) - bites)
    IN  /\ to \notin Walls[floor]
        /\ IF h \in Stairs[floor]
           THEN IF Through /\ floor < Len(Floors) THEN Enter(floor + 1, hp)
                ELSE hero' = h /\ phase' = "won" /\ UNCHANGED <<floor, hp, slimes, potions, turn>>
           ELSE /\ hero' = h
                /\ hp' = health
                /\ potions' = potions \ {h}
                /\ slimes' \in IF turn = 1 THEN Crawls(alive, {}, h) ELSE {alive}
                /\ turn' = 1 - turn
                /\ phase' = IF health = 0 THEN "dead" ELSE "play"
                /\ UNCHANGED floor

Play(taps) == \E k \in taps : Act(IF k = "space" THEN <<0, 0>> ELSE Toward[k])

Next ==
    \E taps \in KeysPressed(DOMAIN Toward \cup {"space"}) :
        IF phase = "play"
        THEN Play(taps)
        ELSE "space" \in taps /\ Enter(1, MaxHp)

\* For the checker, whose Delve.cfg has one key at a time: no game after this one.
OneGame ==
    \E taps \in KeysPressed(DOMAIN Toward \cup {"space"}) :
        phase = "play" /\ Play(taps)

Spec == Init /\ [][Next]_vars

-----------------------------------------------------------------------------
\* The pictures in delve.png, each 16 by 16, are shown three times as large.
At(c)          == Rectangle((c[1] - 1) * Px, (c[2] - 1) * Px, Px, Px)
Sprite(i, c)   == DrawTexturePro("delve.png", SheetRec(i, 9, 16, 16), At(c), <<0, 0>>, 0, WHITE)
Alive(i, ms, c) == Animation(ms, <<Sprite(i, c), Sprite(i + 1, c)>>)
Wall == 0  Ground == 1  Hero == 2  Slime == 4  Stair == 6  Potion == 7  Heart == 8

Draw == <<
    ClearBackground(<<24, 20, 37>>),
    {Sprite(IF c \in Walls[floor] THEN Wall ELSE IF c \in Stairs[floor] THEN Stair ELSE Ground, c) : c \in Cells(Cols, Rows)},
    {Sprite(Potion, c) : c \in potions},
    {Alive(Slime, 260, c) : c \in slimes},
    Smooth(<<"hero", floor>>, 70, Alive(Hero, 400, hero)),
    {Sprite(Heart, <<i, Rows + 1>>) : i \in 1..hp},
    DrawText("floor " \o ToString(floor), Cols * Px - 110, Rows * Px + 14, 20, LIGHTGRAY),
    IF phase = "play" THEN <<>>
    ELSE << DrawRectangle(0, 3 * Px, Cols * Px, 2 * Px, <<24, 20, 37, 220>>),
            DrawTextCentered(IF Won THEN "you are through!" ELSE "the slimes have you", (Cols * Px) \div 2, 3 * Px + 20, 30, GOLD),
            DrawTextCentered("space to go again", (Cols * Px) \div 2, 3 * Px + 60, 20, LIGHTGRAY) >>
  >>

Sound ==
    IF hp' < hp THEN PlayToneEx("square", 200, 80, 180, 70)
    ELSE IF hp' > hp THEN PlayToneEx("sine", 400, 900, 200, 80)
    ELSE IF floor' # floor \/ phase' = "won" THEN PlayToneEx("triangle", 300, 900, 300, 80)
    ELSE IF hero' = hero /\ Cardinality(slimes') < Cardinality(slimes) THEN PlayToneEx("noise", 3000, 500, 120, 60)
    ELSE PlayToneEx("noise", 900, 500, 30, 20)

Middle(c) == <<(c[1] - 1) * Px + Px \div 2, (c[2] - 1) * Px + Px \div 2>>
Effects ==
    IF floor' # floor THEN Flash(BLACK, 300)
    ELSE << IF hp' < hp THEN Shake(6, 200) ELSE <<>>,
            IF hero' = hero /\ Cardinality(slimes') < Cardinality(slimes)
            THEN {Burst(Middle(c), 24, LIME, 200, 350) : c \in {c \in slimes \ slimes' : Steps(c, hero) = 1}} ELSE <<>> >>

-----------------------------------------------------------------------------
NobodyInWalls == ({hero} \cup slimes \cup potions) \cap Walls[floor] = {}
RoomForAll    == hero \notin slimes
HpIsRight     == hp \in 0..MaxHp /\ (hp = 0 <=> phase = "dead")
=============================================================================
