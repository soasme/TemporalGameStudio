---- MODULE HillsFromNothing ----
EXTENDS Kit

Window == [title |-> "Hills from nothing", width |-> 640, height |-> 360, tps |-> 20]
VARIABLES at, sea
At(x, y) == Scatter(((x * 53) + (y * 97)) % 997)
Noise(x, y, s) == LET i == x \div s  j == y \div s  u == ((x % s) * 100) \div s  v == ((y % s) * 100) \div s IN Lerp(Lerp(At(i, j), At(i + 1, j), u), Lerp(At(i, j + 1), At(i + 1, j + 1), u), v)
High(x, y) == (3 * Noise(x, y, 6) + Noise(x, y, 2)) \div 4
Init == at = <<20, 20>> /\ sea = 45
Next == \E keys \in KeysDown({"left", "right", "up", "down"}), taps \in KeysPressed({"z", "x"}) :
    at' = <<Clamp(at[1] + Axis(keys, "left", "right"), 0, 400), Clamp(at[2] + Axis(keys, "up", "down"), 0, 400)>> /\ sea' = Clamp(sea + 5 * Axis(taps, "z", "x"), 0, 90)
Ground(h) == IF h < sea - 12 THEN <<40, 90, 170>> ELSE IF h < sea THEN <<70, 140, 210>> ELSE IF h < sea + 5 THEN <<232, 214, 150>> ELSE IF h < sea + 20 THEN <<110, 180, 100>> ELSE IF h < sea + 32 THEN <<60, 130, 80>> ELSE <<150, 146, 140>>
Draw == <<ClearBackground(BLACK), {DrawRectangle(c[1] * 32 - 32, c[2] * 30 - 30, 32, 30, Ground(High(at[1] + c[1], at[2] + c[2]))) : c \in Cells(20, 12)}, Say("arrows go about, z and x move the sea")>>
====
