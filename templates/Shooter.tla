------------------------------ MODULE Shooter -------------------------------
(* A ship at the bottom, and rocks that fall. Space shoots.                *)
EXTENDS Studio

CONSTANTS Cols, Rows,
          Most       \* rocks at a time
VARIABLES ship,      \* its column
          shots,     \* the cells they are in, <<column, row>>
          rocks, score, lives
vars == <<ship, shots, rocks, score, lives>>

Px     == 40
Goal   == 20
Lives  == 3
Window == [title |-> "Shooter", width |-> Cols * Px, height |-> Rows * Px, tps |-> 10]
Won    == score >= Goal
Over   == Won \/ lives = 0

Init == ship = Cols \div 2 /\ shots = {} /\ rocks = {} /\ score = 0 /\ lives = Lives

Fly(keys, taps) ==
    LET rise  == {<<s[1], s[2] - 1>> : s \in {s \in shots : s[2] > 0}}
                 \cup (IF "space" \in taps THEN {<<ship, Rows - 2>>} ELSE {})
        \* A shot hits a rock that is where it is now, or where it goes.
        hit   == {r \in rocks : r \in rise \/ r \in shots}
        fall  == {<<r[1], r[2] + 1>> : r \in rocks \ hit}
        down  == {r \in fall : r[2] = Rows - 1}
    IN  /\ ship' = Clamp(ship + (IF "right" \in keys THEN 1 ELSE 0) - (IF "left" \in keys THEN 1 ELSE 0), 0, Cols - 1)
        /\ shots' = {s \in rise : <<s[1], s[2]>> \notin rocks}
        /\ score' = score + Cardinality(hit)
        /\ lives' = Max(0, lives - Cardinality(down))
        \* Where the next rock comes from, and whether one comes at all, is for the dice.
        /\ \E new \in IF Cardinality(rocks) < Most THEN {{}} \cup {{<<c, 0>>} : c \in 0..Cols-1} ELSE {{}} :
               rocks' = (fall \ down) \cup new

Next ==
    \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"space"}) :
        IF ~Over THEN Fly(keys, taps)
        ELSE /\ "space" \in taps
             /\ ship' = Cols \div 2 /\ shots' = {} /\ rocks' = {} /\ score' = 0 /\ lives' = Lives

At(c) == <<c[1] * Px + Px \div 2, c[2] * Px + Px \div 2>>
Draw == <<
    ClearBackground(<<14, 14, 30>>),
    {DrawPoly(At(r), 7, 15, 20, BEIGE) : r \in rocks},
    {DrawRectangle(At(s)[1] - 2, At(s)[2] - 10, 4, 20, YELLOW) : s \in shots},
    Smooth("ship", 90, LET x == ship * Px IN
        DrawTriangle(<<x + 20, (Rows - 1) * Px + 4>>, <<x + 4, Rows * Px - 6>>, <<x + 36, Rows * Px - 6>>, SKYBLUE)),
    DrawText(score, 10, 8, 20, WHITE),
    {DrawCircle(Cols * Px - 16 * i, 18, 5, RED) : i \in 1..lives},
    IF Over THEN DrawTextCentered(IF Won THEN "you win" ELSE "space to try again", (Cols * Px) \div 2, 160, 20, WHITE) ELSE <<>>
  >>
Sound   == IF score' > score THEN PlayToneEx("noise", 2000, 200, 120, 60)
           ELSE IF lives' < lives THEN PlayToneEx("square", 200, 50, 300, 80) ELSE <<>>
Effects == << {Burst(At(r), 12, BEIGE, 160, 350) : r \in {r \in rocks : r \in shots \/ <<r[1], r[2] + 1>> \in shots}},
              IF lives' < lives THEN Shake(8, 250) ELSE <<>> >>

InTheWindow == ship \in 0..Cols-1 /\ \A c \in shots \cup rocks : c[1] \in 0..Cols-1 /\ c[2] \in 0..Rows-1
Fair        == lives \in 0..Lives
=============================================================================
