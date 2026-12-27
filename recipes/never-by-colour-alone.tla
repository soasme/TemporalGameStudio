---- MODULE NeverByColourAlone ----
EXTENDS Kit

With == 1
VARIABLES board, grey, at
Init == board = [c \in Cells(8, 4) |-> 1 + ((c[1] * 7 + c[2] * 5 + (c[1] * c[2]) \div 3) % 4)] /\ grey = FALSE /\ at = <<1, 1>>
Next == \E taps \in KeysPressed(DOMAIN Toward \cup {"space", "x"}) :
    /\ grey' = (IF "x" \in taps THEN ~grey ELSE grey) /\ at' = <<Clamp(at[1] + Axis(taps, "left", "right"), 1, 8), Clamp(at[2] + Axis(taps, "up", "down"), 1, 4)>>
    /\ board' = IF "space" \in taps THEN [board EXCEPT ![at] = (@ % 4) + 1] ELSE board
Tone == <<RED, LIME, SKYBLUE, GOLD>>
Draw == <<Room, {LET n == board[c]  p == <<70 * c[1] + 5, 70 * c[2]>>  color == IF grey THEN <<150, 150, 150>> ELSE Tone[n] IN
          IF With = 0 THEN DrawCircleV(p, 26, color) ELSE CASE n = 1 -> DrawCircleV(p, 24, color) [] n = 2 -> DrawRectangle(p[1] - 21, p[2] - 21, 42, 42, color) [] n = 3 -> DrawPoly(p, 3, 30, 30, color) [] OTHER -> DrawPoly(p, 4, 30, 0, color) : c \in Cells(8, 4)}, DrawRectangleLines(70 * at[1] - 27, 70 * at[2] - 32, 64, 64, WHITE), Say("x takes the colours away. space changes one")>>
Window == [title |-> "Never by colour alone", width |-> 640, height |-> 360, tps |-> 60]
====
