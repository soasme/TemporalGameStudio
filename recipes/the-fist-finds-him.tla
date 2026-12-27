---- MODULE TheFistFindsHim ----
EXTENDS Kit

With == 1
Reach == 110
VARIABLES x, t, side, foes
Init == x = 160 /\ t = 0 /\ side = 1 /\ foes = {60, 300, 520}
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"space"}) :
    LET go   == Axis(keys, "left", "right")  s == IF go = 0 THEN side ELSE go
        near == {f \in foes : (f - x) * s > 0 /\ Abs(f - x) < Reach}
        goal == IF near = {} THEN x ELSE (CHOOSE f \in near : \A g \in near : Abs(f - x) <= Abs(g - x)) - 34 * s
    IN  /\ side' = s /\ t' = (IF t = 0 THEN 16 * One("space" \in taps) ELSE t - 1) /\ UNCHANGED foes
        /\ x' = IF t > 8 THEN (IF With = 1 THEN Approach(x, goal, 12) ELSE x) ELSE Clamp(x + 4 * go, 20, 620)
Draw == <<Room, DrawSolids({Rectangle(0, 300, 640, 60)}), {IF t \in 4..8 /\ Abs(f - x) < 50 THEN DrawShape("slime", f, 280, 5, WHITE) ELSE DrawThing("slime", f, 280, 5) : f \in foes}, DrawHero(x, 300, side, IF t > 0 THEN "run1" ELSE "stand"), IF t \in 1..9 THEN DrawThing("sword", x + 30 * side, 276, 4 * side) ELSE <<>>, Say("strike from a little too far away")>>
Window == [title |-> "The fist finds him", width |-> 640, height |-> 360, tps |-> 60]
====
