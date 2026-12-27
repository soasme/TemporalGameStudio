---- MODULE AShop ----
EXTENDS Kit

Goods == <<[name |-> "potion", cost |-> 3], [name |-> "sword", cost |-> 7], [name |-> "shield", cost |-> 9]>>
VARIABLES money, at, bag, no
Init == money = 20 /\ at = 1 /\ bag = <<0, 0, 0>> /\ no = 0
Next == \E taps \in KeysPressed({"left", "right", "space", "x"}) :
    LET buy == "space" \in taps  can == money >= Goods[at].cost
    IN  /\ at' = Clamp(at + Axis(taps, "left", "right"), 1, 3) /\ no' = (IF buy /\ ~can THEN 15 ELSE Max(0, no - 1))
        /\ money' = Min(40, money - (IF buy /\ can THEN Goods[at].cost ELSE 0) + 5 * One("x" \in taps)) /\ bag' = IF buy /\ can THEN [bag EXCEPT ![at] = Min(9, @ + 1)] ELSE bag
Draw == <<Room, [i \in 1..3 |-> LET g == Goods[i]  x == 130 + 190 * (i - 1) + (IF i = at /\ no > 0 THEN 6 * ((no % 3) - 1) ELSE 0) IN <<DrawRectangleRounded(Rectangle(x - 80, 90, 160, 170), 12, 6, IF i = at THEN <<120, 126, 190>> ELSE <<80, 84, 130>>), IF money >= g.cost THEN DrawThing(g.name, x, 150, 7) ELSE DrawShape(g.name, x, 150, 7, <<60, 64, 100>>), DrawTextCentered(g.cost, x, 200, 30, IF money >= g.cost THEN GOLD ELSE RED), DrawTextCentered("you have " \o ToString(bag[i]), x, 270, 20, GRAY)>>], DrawThing("coin", 30, 320, 4), DrawText(money, 56, 308, 30, GOLD), Say("space buys, x earns five")>>
AlwaysPaid == money >= 0
Window == [title |-> "A shop", width |-> 640, height |-> 360, tps |-> 60]
====
