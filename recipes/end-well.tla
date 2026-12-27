---- MODULE EndWell ----
EXTENDS Kit

VARIABLE t
Init == t = 0
Next == \E taps \in KeysPressed({"space"}) : t' = IF t = 0 THEN One("space" \in taps) ELSE (t + 1) % 420
Draw == LET sky == Clamp(t, 0, 200) IN <<ClearBackground(<<Lerp(168, 250, sky \div 2), Lerp(220, 170, sky \div 2), Lerp(240, 140, sky \div 2)>>), DrawCircle(460, 120 + sky, 46, <<255, 236, 160>>), DrawEllipse(480, 380, 400, 130, <<124, 100, 140>>), DrawSolids({Rectangle(0, 300, 640, 60)}), DrawThing("flag", 420, 250, 10),
    DrawHero(IF t = 0 THEN 100 ELSE Min(380, 100 + 3 * t), 300, 1, IF t = 0 \/ t > 95 THEN "stand" ELSE IF (t \div 5) % 2 = 0 THEN "run1" ELSE "run2"), IF t > 150 THEN DrawTextCentered("home", 320, EaseOut(60, 110, t - 150, 60), 60, WHITE) ELSE <<>>, IF t = 0 THEN Say("space: the last few steps") ELSE <<>>>>
Effects == IF t' \in {100, 125, 150, 175, 200} THEN Burst(<<200 + 2 * t, 80>>, 40, <<PINK, GOLD, SKYBLUE, LIME, WHITE>>[(t \div 25) - 2], 280, 900) ELSE <<>>
Sound == IF t' = 100 THEN PlayToneEx("sine", 523, 523, 900, 40) ELSE IF t' = 112 THEN PlayToneEx("sine", 659, 659, 900, 40) ELSE IF t' = 124 THEN PlayToneEx("sine", 784, 1046, 1400, 40) ELSE <<>>
Window == [title |-> "End well", width |-> 640, height |-> 360, tps |-> 60]
====
