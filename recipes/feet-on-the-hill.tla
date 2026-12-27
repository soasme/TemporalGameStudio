---- MODULE FeetOnTheHill ----
EXTENDS Kit

With == 1
Step == 14     \* pixels down that the feet follow
Ground(x) == 300 - 60 - ((Sin((x * 360) \div 320) * 50) \div 1000)
VARIABLES x, y, v
Init == x = 40 /\ y = Ground(40) /\ v = 0
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"space"}) :
    LET to    == Clamp(x + 5 * Axis(keys, "left", "right"), 10, 630)
        stood == y = Ground(x)
        jump  == stood /\ "space" \in taps
        up    == IF jump THEN -12 ELSE v + 1
        snap  == With = 1 /\ stood /\ ~jump /\ Ground(to) - y <= Step
    IN  /\ x' = to /\ y' = (IF snap THEN Ground(to) ELSE Min(Ground(to), y + up)) /\ v' = IF y' = Ground(to) THEN 0 ELSE up
Draw == <<Meadow, {DrawRectangle(8 * i, Ground(8 * i + 4), 8, 200, <<96, 190, 110>>) : i \in 0..79}, DrawHero(x, y + 2, 1, IF y # Ground(x) THEN "jump" ELSE IF (x \div 12) % 2 = 0 THEN "run1" ELSE "run2"), Say("run downhill, and watch the feet")>>
Window == [title |-> "Feet on the hill", width |-> 640, height |-> 360, tps |-> 60]
====
