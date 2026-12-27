---- MODULE Jetpack ----
EXTENDS Kit

Tank == 90
VARIABLES x, y, v, fuel
Init == x = 320 /\ y = 0 /\ v = 0 /\ fuel = Tank
Next == \E keys \in KeysDown({"left", "right", "space"}) :
    LET fire == "space" \in keys /\ fuel > 0
        up   == Clamp(v + (IF fire THEN 5 ELSE -5), -90, 60)
        to   == y + up
    IN  /\ y' = Clamp(to, 0, 2300) /\ v' = (IF to <= 0 \/ to >= 2300 THEN 0 ELSE up) /\ x' = Clamp(x + 4 * Axis(keys, "left", "right"), 20, 620)
        /\ fuel' = IF fire THEN fuel - 1 ELSE IF to <= 0 THEN Min(Tank, fuel + 3) ELSE fuel
Draw == <<Night, DrawSolids({Rectangle(0, 300, 640, 60)}), IF v > 0 THEN DrawTriangle(<<x - 8, 302 - y \div 10>>, <<x + 8, 302 - y \div 10>>, <<x, 316 - y \div 10 + (y % 7)>>, ORANGE) ELSE <<>>, DrawHero(x, 300 - y \div 10, 1, IF y > 0 THEN "jump" ELSE "stand"), DrawBar(12, 44, 160, 10, fuel, Tank, ORANGE), Say("hold space to fly")>>
Window == [title |-> "Jetpack", width |-> 640, height |-> 360, tps |-> 60]
====
