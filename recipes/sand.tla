---- MODULE Sand ----
EXTENDS Kit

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
====
