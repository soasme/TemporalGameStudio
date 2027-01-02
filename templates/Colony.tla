------------------------------- MODULE Colony -------------------------------
(* A small colony: give each person a job, build homes and fields, and feed everyone as it grows. *)
EXTENDS Studio

CONSTANTS Goal,      \* the people that make the colony a success
          Most       \* the most homes, and the most fields
VARIABLES pop,       \* people
          farmers,   \* of them, the ones who farm. The rest cut wood
          food, wood, homes, fields
vars == <<pop, farmers, food, wood, homes, fields>>

Yield     == 3       \* food from a farmer at a field, each turn
Eat       == 1       \* food that each person eats, each turn
Birth     == 2       \* food that a newcomer costs
HomeCost  == 4       \* wood
FieldCost == 3
Store     == 12      \* most that there is room for
Room(h)   == 2 + 2 * h
Window == [title |-> "Colony", width |-> 640, height |-> 360, tps |-> 3]
Won    == pop >= Goal

Init == pop = 2 /\ farmers = 1 /\ food = 4 /\ wood = 0 /\ homes = 0 /\ fields = 1
Again == pop' = 2 /\ farmers' = 1 /\ food' = 4 /\ wood' = 0 /\ homes' = 0 /\ fields' = 1

\* One turn: what you asked for, then work, meals, and maybe a birth.
Turn(taps) ==
    LET f0     == Clamp(farmers + (IF "left" \in taps THEN 1 ELSE 0) - (IF "right" \in taps THEN 1 ELSE 0), 0, pop)
        homeUp == "h" \in taps /\ wood >= HomeCost /\ homes < Most
        fieldUp == "f" \in taps /\ wood >= FieldCost /\ fields < Most /\ ~homeUp
        w0     == wood - (IF homeUp THEN HomeCost ELSE IF fieldUp THEN FieldCost ELSE 0)
        h1     == homes + (IF homeUp THEN 1 ELSE 0)
        left   == food + Min(f0, fields) * Yield - pop * Eat       \* what is left after the meals
        hungry == left < 0
        p1     == IF hungry THEN Max(1, pop - 1) ELSE pop         \* one leaves, but never the last
        f1     == Max(0, left)
        born   == ~hungry /\ p1 < Room(h1) /\ f1 >= Birth
    IN  /\ pop' = IF born THEN p1 + 1 ELSE p1
        /\ farmers' = Min(f0, p1)
        /\ food' = Min(Store, IF born THEN f1 - Birth ELSE f1)
        /\ wood' = Min(Store, w0 + (pop - f0))
        /\ homes' = h1
        /\ fields' = fields + (IF fieldUp THEN 1 ELSE 0)

Next == \E taps \in KeysPressed({"left", "right", "h", "f", "space"}) :
    IF Won THEN "space" \in taps /\ Again ELSE Turn(taps)

Gauge(y, label, n, color) == <<DrawText(<<label, n>>, 20, y, 20, WHITE), DrawRectangle(120, y + 2, 14 * n, 16, color)>>
Draw == <<
    ClearBackground(<<30, 50, 40>>),
    Gauge(20, "food", food, GREEN), Gauge(50, "wood", wood, BROWN),
    [i \in 1..pop |-> DrawCircle(30 + 26 * i, 140, 10, IF i <= farmers THEN LIME ELSE ORANGE)],
    {DrawRectangle(30 + 50 * i, 200, 40, 34, BEIGE) : i \in 1..homes},
    {DrawRectangle(30 + 50 * i, 260, 40, 20, DARKGREEN) : i \in 1..fields},
    DrawText(<<"people", pop, "of", Goal>>, 400, 20, 20, WHITE),
    DrawText("left: farm   right: wood   h: home   f: field", 20, 320, 20, LIGHTGRAY),
    IF Won THEN DrawTextCentered("the colony thrives! space: again", 320, 90, 20, GOLD) ELSE <<>>
  >>
Sound   == IF pop' > pop THEN PlayTone(660, 100) ELSE IF pop' < pop THEN PlayToneEx("square", 300, 100, 200, 50)
           ELSE IF homes' > homes \/ fields' > fields THEN PlayTone(440, 80) ELSE <<>>
Effects == IF pop' < pop THEN Shake(4, 200) ELSE IF pop' > pop THEN Burst(<<30 + 26 * pop', 140>>, 8, LIME, 100, 400) ELSE <<>>

NoDebts     == food >= 0 /\ wood >= 0 /\ food <= Store /\ wood <= Store
EveryoneHasAJob == pop >= 1 /\ farmers \in 0..pop
=============================================================================
