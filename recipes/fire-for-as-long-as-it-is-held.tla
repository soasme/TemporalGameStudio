---- MODULE FireForAsLongAsItIsHeld ----
EXTENDS Kit

Rate == 9
VARIABLES wait, shots
Init == wait = 0 /\ shots = {}
Next == \E keys \in KeysDown({"space"}), taps \in KeysPressed({"space"}) :
    LET fire == wait = 0 /\ ("space" \in keys \/ "space" \in taps)
    IN  wait' = (IF fire THEN Rate ELSE Max(0, wait - 1)) /\ shots' = {s - 10 : s \in {s \in shots : s > -20}} \cup (IF fire THEN {270} ELSE {})
Draw == <<Space, {DrawRectangle(317, s, 6, 16, YELLOW) : s \in shots}, DrawThing("ship", 320, 300 + (IF wait > 6 THEN 3 ELSE 0), 4), Say("hold space")>>
Sound == IF wait' = Rate THEN PlayToneEx("square", 700, 300, 60, 25) ELSE <<>>
Window == [title |-> "Fire for as long as it is held", width |-> 640, height |-> 360, tps |-> 60]
====
