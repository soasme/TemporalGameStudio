---- MODULE KnownByItsShadow ----
EXTENDS Kit

VARIABLE dark
Init == dark = TRUE
Next == \E taps \in KeysPressed({"space"}) : dark' = IF "space" \in taps THEN ~dark ELSE dark
Names == <<"slime", "bat", "brute", "ghost", "bird", "fish", "heart", "key", "potion", "sword", "bomb", "chest">>
Draw == <<ClearBackground(RAYWHITE), [i \in DOMAIN Names |-> IF dark THEN DrawShape(Names[i], 80 + 96 * ((i - 1) % 6), 120 + 120 * ((i - 1) \div 6), 5, BLACK) ELSE DrawThing(Names[i], 80 + 96 * ((i - 1) % 6), 120 + 120 * ((i - 1) \div 6), 5)], Say("space puts on the light")>>
Window == [title |-> "Known by its shadow", width |-> 640, height |-> 360, tps |-> 60]
====
