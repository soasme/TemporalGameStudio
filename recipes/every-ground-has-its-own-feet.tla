---- MODULE EveryGroundHasItsOwnFeet ----
EXTENDS Kit

Kinds == << [name |-> "grass", color |-> LIME, push |-> 8, rub |-> 10, fast |-> 45], [name |-> "ice", color |-> SKYBLUE, push |-> 2, rub |-> 0, fast |-> 60],
            [name |-> "mud", color |-> BROWN, push |-> 4, rub |-> 20, fast |-> 15], [name |-> "sand", color |-> BEIGE, push |-> 5, rub |-> 8, fast |-> 30] >>
VARIABLES x, v
Under(at) == Kinds[1 + (at \div 1600)]
Init == x = 800 /\ v = 0
Next == \E keys \in KeysDown({"left", "right"}) :
    LET go == Axis(keys, "left", "right")  k == Under(x)
    IN  v' = Approach(v, go * k.fast, IF go = 0 THEN k.rub ELSE k.push) /\ x' = Clamp(x + v', 200, 6200)
Draw == <<Meadow, [i \in DOMAIN Kinds |-> <<DrawRectangle(160 * i - 160, 300, 160, 60, Kinds[i].color), DrawText(Kinds[i].name, 160 * i - 150, 330, 20, BLACK)>>], DrawHero(x \div 10, 300, IF v < 0 THEN -1 ELSE 1, IF (x \div 120) % 2 = 0 THEN "run1" ELSE "run2"), Say("run across all four")>>
Window == [title |-> "Every ground has its own feet", width |-> 640, height |-> 360, tps |-> 60]
====
