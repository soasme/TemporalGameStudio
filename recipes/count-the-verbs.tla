---- MODULE CountTheVerbs ----
EXTENDS Kit

Window == [title |-> "Count the verbs", width |-> 640, height |-> 360, tps |-> 20]
Verbs == <<"push", "burn", "throw">>
On == <<"crate", "bush", "slime">>
What == <<<<"it slides", "?", "it slides far">>, <<"it burns", "it burns", "it runs">>, <<"it breaks", "it hides", "?">>>>
VARIABLES at, tried_
Init == at = <<1, 1>> /\ tried_ = {}
Next == \E taps \in KeysPressed(DOMAIN Toward \cup {"space"}) : at' = <<Clamp(at[1] + Axis(taps, "left", "right"), 1, 3), Clamp(at[2] + Axis(taps, "up", "down"), 1, 3)>> /\ tried_' = IF "space" \in taps THEN tried_ \cup {at} ELSE tried_
Draw == <<Room, [i \in 1..3 |-> <<DrawThing(On[i], 30 + 170 * i, 70, 4), DrawText(Verbs[i], 14, 70 + 75 * i, 30, WHITE)>>], {LET w == What[c[2]][c[1]] IN <<DrawRectangleRounded(Rectangle(-46 + 170 * c[1], 52 + 75 * c[2], 152, 62), 20, 6, IF c = at THEN GOLD ELSE IF c \in tried_ THEN (IF w = "?" THEN MAROON ELSE DARKGREEN) ELSE <<80, 84, 130>>), DrawTextCentered(IF c \in tried_ THEN w ELSE "", 30 + 170 * c[1], 73 + 75 * c[2], 20, IF c = at THEN BLACK ELSE WHITE)>> : c \in Cells(3, 3)}, Say("arrows and space. a red one is an idea")>>
====
