---- MODULE AHandLikeAFan ----
EXTENDS Kit

VARIABLES n, at
Init == n = 6 /\ at = 3
Next == \E taps \in KeysPressed({"left", "right", "up", "down"}) : n' = Clamp(n + Axis(taps, "down", "up"), 1, 9) /\ at' = Clamp(at + Axis(taps, "left", "right"), 1, n')
Draw == <<ClearBackground(DARKGREEN), {LET far == 2 * i - n - 1  on == i = at  x == 320 + 28 * far + (IF on THEN 0 ELSE 22 * Sign(i - at))  y == IF on THEN 200 ELSE 270 + (far * far) \div 2 IN
          Smooth(<<"card", i>>, 120, <<DrawRectanglePro(Rectangle(x, y, 84, 120), <<42, 60>>, IF on THEN 0 ELSE 2 * far, BLACK), DrawRectanglePro(Rectangle(x, y, 80, 116), <<40, 58>>, IF on THEN 0 ELSE 2 * far, IF on THEN WHITE ELSE LIGHTGRAY), DrawThing(<<"heart", "gem", "sword", "star", "potion", "bomb", "key", "coin", "shield">>[i], x, y, IF on THEN 6 ELSE 4)>>) : i \in 1..n}, Say("left and right choose, up and down draw and drop")>>
Window == [title |-> "A hand like a fan", width |-> 640, height |-> 360, tps |-> 60]
====
