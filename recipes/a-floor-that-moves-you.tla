---- MODULE AFloorThatMovesYou ----
EXTENDS Kit

Belts == << [x |-> 0, v |-> 0], [x |-> 160, v |-> 3], [x |-> 320, v |-> -3], [x |-> 480, v |-> 0] >>
VARIABLES x, t
Init == x = 80 /\ t = 0
Next == \E keys \in KeysDown({"left", "right"}) : t' = (t + 1) % 960 /\ x' = Clamp(x + 4 * Axis(keys, "left", "right") + Belts[1 + (x \div 160)].v, 20, 620)
Draw == <<Room, DrawRectangle(0, 300, 640, 60, DARKGRAY),
          {LET b == Belts[k] IN ScissorMode(b.x, 300, 160, 12, {DrawRectangle(b.x + Wrap(20 * i + b.v * t, 0, 180) - 20, 300, 10, 12, IF b.v = 0 THEN GRAY ELSE GOLD) : i \in 0..8}) : k \in DOMAIN Belts},
          DrawHero(x, 300, 1, IF (t \div 8) % 2 = 0 THEN "run1" ELSE "run2"), Say("stand on a belt, and run against it")>>
Window == [title |-> "A floor that moves you", width |-> 640, height |-> 360, tps |-> 60]
====
