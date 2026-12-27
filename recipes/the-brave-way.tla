---- MODULE TheBraveWay ----
EXTENDS Kit

Rocks == {Rectangle(0, 320, 640, 40), Rectangle(150, 240, 50, 10), Rectangle(290, 170, 40, 10), Rectangle(420, 120, 40, 10)}
Coins == {<<240, 190>>, <<310, 130>>, <<375, 110>>, <<440, 80>>, <<500, 140>>}
VARIABLES man, v, left, sum
Init == man = Man(20, 286) /\ v = 0 /\ left = Coins /\ sum = 0
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"space"}) :
    LET up == IF "space" \in taps /\ OnFloor(man, Rocks) THEN -15 ELSE Min(12, v + 1)  to == Move(man, <<4 * Axis(keys, "left", "right"), up>>, Rocks)  home == to.x > 610  got == {c \in left : Distance(c, <<man.x + 12, man.y + 17>>) < 30}
    IN  man' = (IF home THEN Man(20, 286) ELSE [to EXCEPT !.x = Max(0, @)]) /\ v' = (IF to.y = man.y + up THEN up ELSE 0) /\ left' = (IF home THEN Coins ELSE left \ got) /\ sum' = sum + Cardinality(got) + One(home)
Draw == <<Meadow, DrawSolids(Rocks), {DrawThing("coin", c[1], c[2], 4) : c \in left}, DrawThing("flag", 610, 270, 8), DrawMan(man, 1, v), Say("walk along below, or climb. coins: " \o ToString(sum))>>
Window == [title |-> "The brave way", width |-> 640, height |-> 360, tps |-> 60]
====
