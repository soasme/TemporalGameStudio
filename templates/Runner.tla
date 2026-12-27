------------------------------- MODULE Runner -------------------------------
(* It runs by itself. Space jumps; hold it to jump further.                *)
EXTENDS Studio

CONSTANTS Ahead,     \* columns to see
          Goal
VARIABLES y, v,      \* how high, and how fast he rises
          road,      \* what is ahead, a column at a time: 0 nothing, 1 a cactus
          run, over
vars == <<y, v, road, run, over>>

Px     == 40
Jump   == 2          \* how fast he leaves the ground
Gap    == 3          \* columns that are free after a cactus, or nobody could land
Window == [title |-> "Runner", width |-> Ahead * Px, height |-> 240, tps |-> 12]
Won    == run >= Goal
Flat   == [i \in 1..Ahead |-> 0]
Init   == y = 0 /\ v = 0 /\ road = Flat /\ run = 0 /\ over = FALSE

Room   == \A i \in Ahead-Gap+1..Ahead : road[i] = 0

Step(keys) ==
    /\ \E new \in IF Room THEN {0, 1} ELSE {0} : road' = Append(Tail(road), new)
    /\ LET up == IF y = 0 THEN IF "space" \in keys THEN Jump ELSE 0
                 ELSE IF v > 0 /\ "space" \in keys THEN v - 1 ELSE Min(v - 1, 0)
       IN  y' = Max(0, y + up) /\ v' = IF y + up <= 0 THEN 0 ELSE up
    /\ over' = (road'[2] = 1 /\ y' = 0)     \* he is in the second column
    /\ run' = run + 1

Next ==
    \/ ~over /\ ~Won /\ \E keys \in KeysDown({"space"}) : Step(keys)
    \/ (over \/ Won) /\ \E taps \in KeysPressed({"space"}) :
           "space" \in taps /\ y' = 0 /\ v' = 0 /\ road' = Flat /\ run' = 0 /\ over' = FALSE

\* Pictures, a letter for each dot. He runs on two legs, one after the other.
Him(legs)  == << "...hhhh", "...hwhh", "...hhhh", "h.hhh..", "hhhhhh.", ".hhhh..", legs >>
Cactus     == << "..g..", "g.g..", "g.g.g", "ggg.g", "..ggg", "..g..", "..g.." >>
Paint      == [h |-> IF over THEN GRAY ELSE MAROON, w |-> WHITE, g |-> DARKGREEN]

Draw == <<
    ClearBackground(RAYWHITE),
    DrawRectangle(0, 200, Ahead * Px, 40, BEIGE),
    Smooth("road", 83, {DrawRectangle((i - 1) * Px + 12, 200, 6, 4, BROWN) : i \in 1..Ahead}),
    {DrawPixels(Cactus, (i - 1) * Px + 6, 165, 5, Paint) : i \in {i \in 1..Ahead : road[i] = 1}},
    Smooth("him", 83, DrawPixels(Him(IF run % 2 = 0 THEN ".h..h.." ELSE "..hh..."), Px, 165 - y * 30, 5, Paint)),
    DrawText(run, 10, 10, 20, DARKGRAY),
    IF Won THEN DrawTextCentered("you made it", (Ahead * Px) \div 2, 60, 30, GOLD)
    ELSE IF over THEN DrawTextCentered("space to run again", (Ahead * Px) \div 2, 60, 20, DARKGRAY) ELSE <<>>
  >>
Sound   == IF over' /\ ~over THEN PlayToneEx("square", 200, 60, 300, 80) ELSE IF y = 0 /\ y' > 0 THEN PlayToneEx("sine", 300, 600, 90, 60) ELSE <<>>
Effects == IF over' /\ ~over THEN Shake(8, 250) ELSE <<>>

OnTheGround == y >= 0
=============================================================================
