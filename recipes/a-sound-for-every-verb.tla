---- MODULE ASoundForEveryVerb ----
EXTENDS Kit

VARIABLES y, v, coins, x
Init == y = 0 /\ v = 0 /\ x = 100 /\ coins = {200, 300, 400, 500}
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"space"}) :
    LET up == IF y = 0 THEN (IF "space" \in taps THEN 14 ELSE 0) ELSE v - 1
    IN  /\ x' = Clamp(x + 5 * Axis(keys, "left", "right"), 20, 620) /\ y' = Max(0, y + up) /\ v' = (IF y + up <= 0 THEN 0 ELSE up)
        /\ coins' = IF coins = {} THEN {200, 300, 400, 500} ELSE {c \in coins : Abs(c - x) > 24 \/ y \notin 40..110}
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), {DrawThing("coin", c, 210, 4) : c \in coins}, DrawHero(x, 300 - y, 1, IF y > 0 THEN "jump" ELSE "stand"), Say("jump for the coins, with the sound on")>>
Sound == << IF y = 0 /\ y' > 0 THEN PlayToneEx("square", 260, 520, 120, 30) ELSE <<>>,
            IF y > 0 /\ y' = 0 THEN PlayToneEx("noise", 300, 100, 60, 40) ELSE <<>>,
            IF Cardinality(coins') < Cardinality(coins) THEN <<PlayToneEx("sine", 988, 988, 70, 50), PlayToneEx("sine", 1319, 1319, 220, 40)>> ELSE <<>> >>
Window == [title |-> "A sound for every verb", width |-> 640, height |-> 360, tps |-> 60]
====
