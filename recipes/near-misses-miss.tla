---- MODULE NearMissesMiss ----
EXTENDS Kit

With == 1
VARIABLES at, t, coins, hurt
Hit   == IF With = 1 THEN 9 ELSE 18       \* half the size of what can be hurt
Catch == IF With = 1 THEN 36 ELSE 18      \* and of what picks up
Rock(i) == <<(i * 97 + t * (2 + (i % 3))) % 700, 60 + 50 * i>>
Coin(i) == <<100 * i, 330 - ((i * 83) % 260)>>
Init == at = <<320, 180>> /\ t = 0 /\ coins = 1..6 /\ hurt = 0
Next == \E keys \in KeysDown({"left", "right", "up", "down"}) :
    /\ at' = <<Clamp(at[1] + 4 * Axis(keys, "left", "right"), 18, 622), Clamp(at[2] + 4 * Axis(keys, "up", "down"), 50, 342)>>
    /\ t' = (t + 1) % 4200 /\ coins' = IF t % 600 = 0 THEN 1..6 ELSE {i \in coins : Distance(at, Coin(i)) > Catch + 12}
    /\ hurt' = IF hurt = 0 /\ \E i \in 1..5 : Distance(at, Rock(i)) < Hit + 12 THEN 40 ELSE Max(0, hurt - 1)
Draw == <<Field, {DrawThing("coin", Coin(i)[1], Coin(i)[2], 3) : i \in coins}, [i \in 1..5 |-> DrawThing("bomb", Rock(i)[1], Rock(i)[2], 3)],
          IF hurt > 0 THEN DrawHeroShape(at[1], at[2] + 18, 1, "hurt", RED) ELSE DrawHero(at[1], at[2] + 18, 1, "stand"),
          DrawCircleLines(at[1], at[2], Hit, RED), DrawCircleLines(at[1], at[2], Catch, GOLD), Say("gather coins between the bombs")>>
Window == [title |-> "Near misses miss", width |-> 640, height |-> 360, tps |-> 60]
====
