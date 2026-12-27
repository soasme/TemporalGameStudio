---- MODULE EyesThatSeeYou ----
EXTENDS Kit

VARIABLE at
Init == at = <<320, 300>>
Next == \E m \in MousePosition(640, 360) : at' = m
Eye(x, y, r) == <<DrawCircle(x, y, r, WHITE), DrawCircleV(StepTo(<<x, y>>, at, r \div 2), r \div 2, BLACK)>>
Draw == <<Night, {DrawEllipse(110 + 140 * i, 330, 62, 100 + 20 * (i % 2), <<LIME, ORANGE, VIOLET, SKYBLUE>>[i + 1]) : i \in 0..3}, {<<Eye(88 + 140 * i, 270 - 20 * (i % 2), 18), Eye(132 + 140 * i, 270 - 20 * (i % 2), 18)>> : i \in 0..3}, DrawThing("coin", at[1], at[2], 3), Say("move the coin")>>
Window == [title |-> "Eyes that see you", width |-> 640, height |-> 360, tps |-> 60]
====
