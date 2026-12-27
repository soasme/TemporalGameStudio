---- MODULE OneThingAfterAnother ----
EXTENDS Kit

With == 1
VARIABLES fuse, out
Place(i) == <<50 + ((i * 407) % 540), 70 + ((i * 137) % 240)>>
Init == fuse = [i \in 1..24 |-> 0] /\ out = {}
Next == \E taps \in KeysPressed({"mouse_left"}), m \in MousePosition(640, 360) :
    LET bang == {i \in DOMAIN fuse : fuse[i] = 1}
        near(i) == (\E b \in bang : Distance(Place(i), Place(b)) < 130) \/ ("mouse_left" \in taps /\ Distance(Place(i), m) < 40)
    IN  IF Cardinality(out) = 24 THEN out' = {} /\ fuse' = [i \in 1..24 |-> 0]
        ELSE out' = out \cup bang /\ fuse' = [i \in DOMAIN fuse |-> IF i \in out \cup bang THEN 0 ELSE IF fuse[i] > 0 THEN fuse[i] - 1 ELSE IF near(i) THEN (IF With = 1 THEN 8 + (i % 5) ELSE 1) ELSE 0]
Draw == <<Field, {IF i \in out THEN DrawCircle(Place(i)[1], Place(i)[2], 14, <<60, 90, 66>>) ELSE IF fuse[i] % 4 > 1 THEN DrawShape("bomb", Place(i)[1], Place(i)[2], 4, RED) ELSE DrawThing("bomb", Place(i)[1], Place(i)[2], 3) : i \in 1..24}, Say("click on a bomb")>>
Effects == LET new == out' \ out IN IF new = {} \/ out' = {} THEN <<>> ELSE <<Shake(3 + Cardinality(new), 150), {Burst(Place(i), 14, ORANGE, 300, 400) : i \in new}>>
Sound == IF out' \ out # {} THEN PlayToneEx("noise", 300 + 40 * Cardinality(out), 50, 300, 70) ELSE <<>>
Window == [title |-> "One thing after another", width |-> 640, height |-> 360, tps |-> 60]
====
