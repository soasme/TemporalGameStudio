---- MODULE LightsOut ----
EXTENDS Kit

Window == [title |-> "Lights out", width |-> 640, height |-> 360, tps |-> 20]
N == 4
VARIABLES lit, at
Cross(c) == ({c} \cup Beside(c)) \cap Cells(N, N)
Flip(s, c) == (s \ Cross(c)) \cup (Cross(c) \ s)
Init == lit = Flip(Flip(Flip({}, <<1, 1>>), <<3, 2>>), <<2, 4>>) /\ at = <<2, 2>>
Next == \E taps \in KeysPressed(DOMAIN Toward \cup {"space"}) : at' = <<Clamp(at[1] + Axis(taps, "left", "right"), 1, N), Clamp(at[2] + Axis(taps, "up", "down"), 1, N)>> /\ lit' = IF "space" \in taps THEN Flip(lit, at) ELSE lit
Won == lit = {}
Draw == <<Night, {<<IF c \in lit THEN DrawCircleGradient(140 + 72 * c[1], 10 + 72 * c[2], 50, <<255, 220, 120, 160>>, <<255, 220, 120, 0>>) ELSE <<>>, DrawRectangleRounded(Rectangle(110 + 72 * c[1], 72 * c[2] - 20, 60, 60), 30, 6, IF c \in lit THEN GOLD ELSE <<60, 64, 100>>)>> : c \in Cells(N, N)}, DrawRectangleLinesEx(Rectangle(107 + 72 * at[1], 72 * at[2] - 23, 66, 66), 3, WHITE), Say(IF Won THEN "good night" ELSE "arrows, and space. all of them are to be dark")>>
====
