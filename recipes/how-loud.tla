---- MODULE HowLoud ----
EXTENDS Kit

VARIABLES at, level
Init == at = 1 /\ level = <<60, 40, 80>>
Next == \E taps \in KeysPressed({"up", "down", "left", "right"}) : at' = Clamp(at + Axis(taps, "up", "down"), 1, 3) /\ level' = [level EXCEPT ![at] = Clamp(@ + 10 * Axis(taps, "left", "right"), 0, 100)]
Draw == <<Room, [i \in 1..3 |-> <<DrawText(<<"voices", "music", "blows">>[i], 80, 40 + 70 * i, 30, IF i = at THEN GOLD ELSE WHITE), DrawBar(240, 48 + 70 * i, 300, 12, level[i], 100, IF i = at THEN GOLD ELSE GRAY), DrawCircle(240 + 3 * level[i], 54 + 70 * i, 14, WHITE)>>], Say("arrows")>>
Sound == IF level' = level THEN <<>> ELSE CASE at = 1 -> PlayToneEx("square", 380, 320, 160, level'[1]) [] at = 2 -> PlayToneEx("triangle", 523, 523, 300, level'[2]) [] OTHER -> PlayToneEx("noise", 600, 90, 180, level'[3])
Window == [title |-> "How loud?", width |-> 640, height |-> 360, tps |-> 60]
====
