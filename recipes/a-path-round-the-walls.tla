---- MODULE APathRoundTheWalls ----
EXTENDS Kit

Window == [title |-> "A path round the walls", width |-> 640, height |-> 360, tps |-> 8]
Map == <<"................", "..####...####...", "..#.........#...", "..#..####...#...", ".....#......#...", "..#..#..#####...", "..#..#..........", "..####..####....", "................">>
Open == CellsWith(Map, {"."})
VARIABLES me, foes
RECURSIVE Spread(_, _, _)
Spread(edge, seen, n) == IF edge = {} THEN <<>> ELSE LET next == ((UNION {Beside(c) : c \in edge}) \cap Open) \ seen IN [c \in edge |-> n] @@ Spread(next, seen \cup next, n + 1)
Init == me = <<8, 5>> /\ foes = <<<<1, 1>>, <<16, 9>>>>
Next == \E keys \in KeysDown(DOMAIN Toward) :
    LET go == <<me[1] + Axis(keys, "left", "right"), me[2]>>  by == <<me[1], me[2] + Axis(keys, "up", "down")>>  to == IF go \in Open /\ go # me THEN go ELSE IF by \in Open THEN by ELSE me
        far == Spread({to}, {to}, 0)
    IN  me' = to /\ foes' = [i \in DOMAIN foes |-> LET near == {c \in Beside(foes[i]) \cap Open : far[c] < far[foes[i]]} IN IF near = {} \/ Scatter(me[1] * 9 + me[2] + i) < 30 THEN foes[i] ELSE CHOOSE c \in near : TRUE]
Draw == <<ClearBackground(<<28, 30, 52>>), {DrawRectangleRec(CellRec(c, 40), <<60, 64, 104>>) : c \in Open}, [i \in DOMAIN foes |-> Smooth(<<"foe", i>>, 125, DrawThing("slime", foes[i][1] * 40 - 20, foes[i][2] * 40 - 20, 3))], Smooth("me", 125, DrawHero(me[1] * 40 - 20, me[2] * 40 - 2, 1, "stand"))>>
AlwaysOnTheFloor == me \in Open /\ \A i \in DOMAIN foes : foes[i] \in Open
====
