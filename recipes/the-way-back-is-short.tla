---- MODULE TheWayBackIsShort ----
EXTENDS Kit

Window == [title |-> "The way back is short", width |-> 640, height |-> 360, tps |-> 12]
Map == <<"................", ".##############.", ".#............#.", ".#.##########.#.", ".#.#........#.#.", ".#.#.######.#.#.", ".#.#......#...#.", ".#.######.#####.", ".#........#.....">>
Open == CellsWith(Map, {"."})
Bolt == <<2, 8>>
VARIABLES me, free
Init == me = <<1, 8>> /\ free = FALSE
Next == \E keys \in KeysDown(DOMAIN Toward) :
    LET In == IF free THEN Open \cup {Bolt} ELSE Open  go == <<me[1] + Axis(keys, "left", "right"), me[2]>>  by == <<me[1], me[2] + Axis(keys, "up", "down")>>
    IN  me' = (IF go \in In /\ go # me THEN go ELSE IF by \in In THEN by ELSE me) /\ free' = (free \/ me = <<3, 8>>)
Inside == {c \in Open : c[1] \in 3..14 /\ c[2] \in 3..9}
Draw == <<ClearBackground(<<28, 30, 52>>), {DrawRectangleRec(CellRec(c, 40), IF c \in Inside THEN <<90, 80, 60>> ELSE <<60, 64, 104>>) : c \in Open}, IF free THEN DrawRectangleRec(CellRec(Bolt, 40), GOLD) ELSE DrawThing("door", 60, 300, 4), Smooth("me", 83, DrawHero(me[1] * 40 - 20, me[2] * 40 - 2, 1, "stand")), DrawText(IF free THEN "the bolt is open" ELSE "the door is bolted from the other side", 180, 330, 20, WHITE)>>
====
