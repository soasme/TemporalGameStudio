---- MODULE RoomsAndCorridors ----
EXTENDS Kit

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
====
