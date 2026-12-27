---- MODULE TwoSticks ----
EXTENDS Kit

VARIABLES at, eye, shots, wait
Init == at = <<320, 200>> /\ eye = <<400, 200>> /\ shots = {} /\ wait = 0
Next == \E keys \in KeysDown({"w", "a", "s", "d", "mouse_left"}), m \in MousePosition(640, 360) :
    LET fire == "mouse_left" \in keys /\ wait = 0 /\ m # at
        far  == Max(1, Distance(at, m))
    IN  /\ at' = <<Clamp(at[1] + 3 * Axis(keys, "a", "d"), 20, 620), Clamp(at[2] + 3 * Axis(keys, "w", "s"), 60, 340)>> /\ eye' = m
        /\ wait' = (IF fire THEN 8 ELSE Max(0, wait - 1))
        /\ shots' = {[s EXCEPT !.x = @ + s.dx, !.y = @ + s.dy] : s \in {s \in shots : s.x \in 0..640 /\ s.y \in 0..360}}
                    \cup (IF fire THEN {[x |-> at[1], y |-> at[2], dx |-> ((m[1] - at[1]) * 9) \div far, dy |-> ((m[2] - at[2]) * 9) \div far]} ELSE {})
Draw == <<Field, {DrawCircle(s.x, s.y, 5, YELLOW) : s \in shots}, DrawLineEx(at, StepTo(at, eye, 30), 6, BLACK), DrawHero(at[1], at[2] + 18, IF eye[1] < at[1] THEN -1 ELSE 1, "stand"), DrawCircleLines(eye[1], eye[2], 8, WHITE), Say("w a s d to walk, the mouse to shoot")>>
Window == [title |-> "Two sticks", width |-> 640, height |-> 360, tps |-> 60]
====
