---- MODULE Caves ----
EXTENDS Kit

Window == [title |-> "Caves", width |-> 640, height |-> 360, tps |-> 3]
W == 32
H == 18
VARIABLES rock, seed, step
Fill(s) == {c \in Cells(W, H) : Scatter(c[1] * 31 + c[2] * 57 + s * 13) < 46 \/ c[1] \in {1, W} \/ c[2] \in {1, H}}
Init == seed = 1 /\ rock = Fill(1) /\ step = 0
Next == \E taps \in KeysPressed({"space"}) :
    IF "space" \in taps THEN seed' = (seed + 1) % 90 /\ rock' = Fill(seed') /\ step' = 0
    ELSE step' = Min(5, step + 1) /\ seed' = seed /\ rock' = IF step >= 4 THEN rock ELSE {c \in Cells(W, H) : c[1] \in {1, W} \/ c[2] \in {1, H} \/ Cardinality(Around(c) \cap rock) + One(c \in rock) >= 5}
Draw == <<ClearBackground(<<90, 76, 66>>), {DrawRectangleRec(CellRec(c, 20), <<40, 36, 52>>) : c \in rock}, DrawText(<<"cave", seed, "step", step>>, 10, 336, 20, WHITE), Say("space for another")>>
====
