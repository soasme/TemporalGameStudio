---- MODULE ARingGoesOut ----
EXTENDS Kit

Reach == 150
VARIABLES at, t
Init == at = <<320, 200>> /\ t = 99
Next == \E taps \in KeysPressed({"mouse_left"}), m \in MousePosition(640, 360) :
    IF "mouse_left" \in taps THEN at' = m /\ t' = 0 ELSE t' = Min(99, t + 1) /\ UNCHANGED at
Far == EaseOut(10, Reach, t, 24)
Draw == <<Field, {LET p == <<80 * i, 60 * j + 40>> IN DrawThing("slime", p[1], p[2] - (IF t < 40 /\ Abs(Distance(p, at) - Far) < 20 THEN 10 ELSE 0), 3) : i \in 1..7, j \in 1..4},
          IF t < 24 THEN DrawRing(at, Max(0, Far - 20 + t \div 2), Far, 0, 360, 40, <<255, 255, 255, 220 - 9 * t>>) ELSE <<>>, Say("click among them")>>
Effects == IF t' = 0 THEN Shake(6, 200) ELSE <<>>
Sound == IF t' = 0 THEN PlayToneEx("sine", 160, 40, 400, 90) ELSE <<>>
Window == [title |-> "A ring goes out", width |-> 640, height |-> 360, tps |-> 60]
====
