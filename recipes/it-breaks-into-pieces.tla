---- MODULE ItBreaksIntoPieces ----
EXTENDS Kit

VARIABLES whole, t
Init == whole = TRUE /\ t = 0
Next == \E taps \in KeysPressed({"space"}) : IF whole THEN whole' = ("space" \notin taps) /\ t' = 0 ELSE t' = (t + 1) % 90 /\ whole' = (t = 89)
Piece(i, j) == LET dx == (i - 2) * 2 + (Scatter(i + 4 * j) - 50) \div 25  dy == -9 + j - Scatter(i * 5 + j) \div 25  y == 210 + 30 * j + dy * t + (t * t) \div 3 IN
    DrawRectanglePro(Rectangle(265 + 30 * i + dx * t, Min(290, y), 28, 28), <<14, 14>>, IF y > 290 THEN 0 ELSE t * dx * 4, <<140, 92, 60, Max(0, 255 - 3 * t)>>)
Draw == <<Room, DrawSolids({Rectangle(0, 300, 640, 60)}), IF whole THEN DrawThing("crate", 325, 240, 12) ELSE {Piece(i, j) : i \in 0..3, j \in 0..3}, Say("space")>>
Sound == IF whole /\ ~whole' THEN PlayToneEx("noise", 1500, 150, 300, 70) ELSE <<>>
Window == [title |-> "It breaks into pieces", width |-> 640, height |-> 360, tps |-> 60]
====
