---- MODULE WaterFindsItsWay ----
EXTENDS Kit

Window == [title |-> "Water finds its way", width |-> 640, height |-> 360, tps |-> 15]
Map == <<"................", "................", "..#.........#...", "..####...####...", "................", ".....#....#.....", ".....######.....", "#..............#", "################">>
Rock == CellsWith(Map, {"#"})
Most == 8
VARIABLES water, on
Init == water = [c \in Cells(16, 9) |-> 0] /\ on = TRUE
Room_(w, c) == IF c \notin DOMAIN w \/ c \in Rock THEN 0 ELSE Most - w[c]
Next == \E taps \in KeysPressed({"space"}) :
    LET down(c) == <<c[1], c[2] + 1>>  up(c) == <<c[1], c[2] - 1>>
        falls(c) == Min(water[c], Room_(water, down(c)))
        fell == [c \in DOMAIN water |-> water[c] - falls(c) + (IF up(c) \in DOMAIN water THEN falls(up(c)) ELSE 0)]
        flow(c, d) == IF d \notin DOMAIN fell \/ {c, d} \cap Rock # {} \/ Room_(fell, down(c)) > 0 THEN 0 ELSE Max(0, (fell[c] - fell[d]) \div 3)
        L(c) == <<c[1] - 1, c[2]>>  R(c) == <<c[1] + 1, c[2]>>
        even == [c \in DOMAIN fell |-> fell[c] - flow(c, L(c)) - flow(c, R(c)) + (IF L(c) \in DOMAIN fell THEN flow(L(c), c) ELSE 0) + (IF R(c) \in DOMAIN fell THEN flow(R(c), c) ELSE 0)]
    IN  on' = (IF "space" \in taps THEN ~on ELSE on) /\ water' = IF on THEN [even EXCEPT ![<<8, 1>>] = Min(Most, @ + 4)] ELSE even
Draw == <<ClearBackground(<<200, 220, 230>>), {DrawRectangleRec(CellRec(c, 40), <<120, 84, 70>>) : c \in Rock}, {IF water[c] = 0 THEN <<>> ELSE DrawRectangle(c[1] * 40 - 40, c[2] * 40 - 5 * water[c], 40, 5 * water[c], <<50, 120, 210, 220>>) : c \in DOMAIN water}, Say("space turns the tap")>>
AlwaysWithinItsSquare == \A c \in DOMAIN water : water[c] \in 0..Most
====
