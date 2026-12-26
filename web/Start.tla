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
    THEN \E keys \in Held({"left", "right"}) : Move(keys) /\ Fall
    ELSE \E taps \in Tapped({"space"}) : Again(taps)

Draw == <<
    Clear("darkblue"),
    Circle(star[1] * Px + 16, star[2] * Px + 16, 10, "gold"),
    Pill((me - 1) * Px, (Rows - 1) * Px + 8, 3 * Px, 20, 60, "orange"),
    Text(score, 12, 8, 30, "white"),
    {Circle(Cols * Px - 20 * i, 22, 6, "red") : i \in 1..lives},
    IF lives = 0 THEN Label("space to play again", (Cols * Px) \div 2, 170, 20, "white") ELSE <<>>
  >>

Sound ==
    IF score' > score THEN Beep(660, 80) ELSE IF lives' < lives THEN Beep(140, 200) ELSE <<>>

\* The checker tries every play, looking for one that makes a rule false.
Sensible == me \in 0..Cols-1 /\ lives \in 0..3 /\ score \in 0..10
===========================================================================
