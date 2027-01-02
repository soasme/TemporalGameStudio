------------------------------- MODULE Crypt --------------------------------
(* Go down the crypt: a seed makes each floor, and death sends you to a new seed. *)
EXTENDS Studio, Grid

CONSTANTS Cols, Rows,
          Seeds,     \* how many seeds there are, 0 to Seeds - 1
          Goal       \* the floor to go down to
VARIABLES seed,      \* the floor you are on is made from this number
          depth, me, hp,
          slain,     \* the monsters of this floor that are dead
          taken      \* the potions of this floor that are drunk
vars == <<seed, depth, me, hp, slain, taken>>

Hp    == 3           \* the most health
Crowd == 6           \* one cell in so many is a wall
Px    == 36
Window == [title |-> "Crypt", width |-> Cols * Px, height |-> Rows * Px + 30, tps |-> 20]

\* A floor is a pure function of its seed: the same seed is always the same floor.
Start     == <<1, 1>>
Stairs(s) == LET c == <<1 + ((s * 5) % Cols), 1 + ((s * 3 + 2) % Rows)>> IN IF c = Start THEN <<Cols, Rows>> ELSE c
Mix(s, c, k) == (s * 3 + c[1] * 5 + c[2] * 13 + c[1] * c[2] * k) % 101
Walls(s)   == {c \in Cells(Cols, Rows) \ {Start, Stairs(s)} : Mix(s, c, 1) % Crowd = 0}
Open(s)    == Cells(Cols, Rows) \ Walls(s)
Monsters(s) == {c \in Open(s) \ {Start, Stairs(s)} : Mix(s, c, 2) % 13 = 4}
Potions(s)  == {c \in Open(s) \ ({Start, Stairs(s)} \cup Monsters(s)) : Mix(s, c, 3) % 17 = 6}
Deeper(s) == (s * 3 + 2) % Seeds
Fresh(s)  == (s + 1) % Seeds

Won  == depth > Goal
Dead == hp = 0
Init == seed \in 0..Seeds-1 /\ depth = 1 /\ me = Start /\ hp = Hp /\ slain = {} /\ taken = {}

Fight(to) == /\ slain' = slain \cup {to}     \* it dies, and hits back
             /\ hp' = hp - 1
             /\ UNCHANGED <<seed, depth, me, taken>>
Walk(to) ==
    IF to = Stairs(seed)
    THEN /\ seed' = Deeper(seed) /\ depth' = depth + 1 /\ me' = Start
         /\ slain' = {} /\ taken' = {} /\ UNCHANGED hp
    ELSE /\ me' = to
         /\ hp' = IF to \in Potions(seed) \ taken THEN Min(Hp, hp + 2) ELSE hp
         /\ taken' = taken \cup ({to} \cap Potions(seed))
         /\ UNCHANGED <<seed, depth, slain>>
Step(to) == to \in Open(seed) /\ IF to \in Monsters(seed) \ slain THEN Fight(to) ELSE Walk(to)
\* Death is for good: a fresh seed, the first floor, nothing kept.
Again == seed' = Fresh(seed) /\ depth' = 1 /\ me' = Start /\ hp' = Hp /\ slain' = {} /\ taken' = {}

Next == \E taps \in KeysPressed(DOMAIN Toward \cup {"space"}) :
    IF Won \/ Dead THEN "space" \in taps /\ Again
    ELSE \E k \in taps \cap DOMAIN Toward : Step(Vector2Add(me, Toward[k]))

At(c) == <<c[1] * Px - Px \div 2, c[2] * Px - Px \div 2>>
Draw == <<
    ClearBackground(<<24, 20, 30>>),
    {DrawRectangleRec(CellRec(c, Px), <<52, 46, 62>>) : c \in Open(seed)},
    DrawRectangleLinesEx(CellRec(Stairs(seed), Px), 4, GOLD),
    {DrawCircleV(At(c), 6, SKYBLUE) : c \in Potions(seed) \ taken},
    {DrawPoly(At(c), 3, 12, 270, RED) : c \in Monsters(seed) \ slain},
    Smooth("me", 90, DrawCircleV(At(me), 11, IF Dead THEN GRAY ELSE LIME)),
    {DrawCircle(10 + 16 * i, Rows * Px + 14, 5, RED) : i \in 1..hp},
    DrawText(<<"floor", depth, "  seed", seed>>, 120, Rows * Px + 6, 20, WHITE),
    IF Won THEN DrawTextCentered("out! space: a new crypt", (Cols * Px) \div 2, 10, 20, GOLD)
    ELSE IF Dead THEN DrawTextCentered("you died. space: a new seed", (Cols * Px) \div 2, 10, 20, RED) ELSE <<>>
  >>
Sound   == IF hp' < hp THEN PlayToneEx("noise", 600, 100, 150, 60) ELSE IF depth' > depth THEN PlayToneEx("triangle", 300, 600, 150, 70)
           ELSE IF hp' > hp THEN PlayTone(660, 80) ELSE <<>>
Effects == IF hp' < hp THEN Shake(6, 200) ELSE <<>>

InTheOpen      == me \in Open(seed)
HealthInRange  == hp \in 0..Hp
\* Whatever the seed, you can walk from the start to the stairs.
FloorOpen(s)    == Stairs(s) \in Reachable({Start}, Open(s))
StairsReachable == FloorOpen(seed)
=============================================================================
