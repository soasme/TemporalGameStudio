---- MODULE FollowTheCoins ----
EXTENDS Kit

Rocks == {Rectangle(0, 300, 200, 60), Rectangle(330, 240, 90, 120), Rectangle(520, 170, 120, 190)}
Coins == <<<<150, 280>>, <<200, 236>>, <<245, 206>>, <<290, 200>>, <<340, 210>>, <<400, 180>>, <<440, 140>>, <<485, 120>>, <<530, 130>>, <<590, 150>>>>
VARIABLES man, v, left
Init == man = Man(30, 266) /\ v = 0 /\ left = DOMAIN Coins
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"space"}) :
    LET up == IF "space" \in taps /\ OnFloor(man, Rocks) THEN -15 ELSE Min(12, v + 1)  to == Move(man, <<4 * Axis(keys, "left", "right"), up>>, Rocks)
    IN  /\ man' = (IF to.y > 360 \/ to.x > 612 THEN Man(30, 266) ELSE [to EXCEPT !.x = Max(0, @)]) /\ v' = (IF to.y = man.y + up THEN up ELSE 0)
        /\ left' = IF to.x > 612 THEN DOMAIN Coins ELSE {i \in left : Distance(<<man.x + 12, man.y + 17>>, Coins[i]) > 30}
Draw == <<Meadow, DrawSolids(Rocks), {DrawThing("coin", Coins[i][1], Coins[i][2], 3) : i \in left}, DrawMan(man, 1, v), Say("take them all")>>
Window == [title |-> "Follow the coins", width |-> 640, height |-> 360, tps |-> 60]
====
