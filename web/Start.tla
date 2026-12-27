------------------------------ MODULE Mygame ------------------------------
(* Catch the stars. This is a whole game: change anything, then press       *)
(* "Run my changes".                                                        *)
EXTENDS Studio

VARIABLES me,      \* the basket's column
          star,    \* <<column, row>>
          score, lives

Cols   == 16
Rows   == 12
Px     == 32       \* the size of a cell
Window == [title |-> "Mygame", width |-> Cols * Px, height |-> Rows * Px, tps |-> 12]

Init ==
    /\ me = Cols \div 2
    /\ star \in {<<x, 0>> : x \in 0..Cols-1}
    /\ score = 0
    /\ lives = 3

Move(keys) ==
    me' = Clamp(me + (IF "right" \in keys THEN 1 ELSE 0)
                   - (IF "left"  \in keys THEN 1 ELSE 0), 0, Cols - 1)

Fall ==
    IF star[2] < Rows - 1
    THEN star' = <<star[1], star[2] + 1>> /\ UNCHANGED <<score, lives>>
    ELSE /\ star' \in {<<x, 0>> : x \in 0..Cols-1}       \* the dice choose where
         /\ IF Abs(star[1] - me) <= 1
            THEN score' = Min(score + 1, 10) /\ UNCHANGED lives
            ELSE lives' = lives - 1 /\ UNCHANGED score

Again(taps) == "space" \in taps /\ me' = me /\ star' = star /\ score' = 0 /\ lives' = 3

Next ==
    IF lives > 0
    THEN \E keys \in KeysDown({"left", "right"}) : Move(keys) /\ Fall
    ELSE \E taps \in KeysPressed({"space"}) : Again(taps)

Draw == <<
    ClearBackground(DARKBLUE),
    DrawCircle(star[1] * Px + 16, star[2] * Px + 16, 10, GOLD),
    DrawRectangleRounded(Rectangle((me - 1) * Px, (Rows - 1) * Px + 8, 3 * Px, 20), 60, 8, ORANGE),
    DrawText(score, 12, 8, 30, WHITE),
    {DrawCircle(Cols * Px - 20 * i, 22, 6, RED) : i \in 1..lives},
    IF lives = 0 THEN DrawTextCentered("space to play again", (Cols * Px) \div 2, 170, 20, WHITE) ELSE <<>>
  >>

Sound ==
    IF score' > score THEN PlayTone(660, 80) ELSE IF lives' < lives THEN PlayTone(140, 200) ELSE <<>>

\* Seen, but no part of the game: the checker never has to think of these.
Effects ==
    IF score' > score THEN Burst(<<star[1] * Px + 16, star[2] * Px>>, 20, GOLD, 180, 500)
    ELSE IF lives' < lives THEN Shake(8, 300) ELSE <<>>

\* What winning is, for hints and for the shortest way there.
Won == score = 10

\* The checker tries every play, looking for one that makes a rule false.
Sensible == me \in 0..Cols-1 /\ lives \in 0..3 /\ score \in 0..10
===========================================================================
