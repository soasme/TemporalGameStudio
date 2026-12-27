---- MODULE AliveWhenNothingHappens ----
EXTENDS Kit

VARIABLES idle, x
Init == idle = 0 /\ x = 320
Next == \E keys \in KeysDown({"left", "right"}) :
    x' = Clamp(x + 4 * Axis(keys, "left", "right"), 20, 620) /\ idle' = IF keys # {} THEN 0 ELSE IF idle = 720 THEN 121 ELSE idle + 1
Draw == LET breath == (Sin(idle * 5) * 2) \div 1000  looks == IF idle \in 240..300 THEN -1 ELSE 1  hops == IF idle \in 480..520 THEN ((idle - 480) * (520 - idle)) \div 20 ELSE 0 IN
    <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(x, 300 - hops + breath, looks, IF idle = 0 THEN (IF (x \div 12) % 2 = 0 THEN "run1" ELSE "run2") ELSE IF hops > 0 THEN "jump" ELSE "stand"),
      IF idle > 600 THEN DrawText("z z", x + 20, 240 - (idle % 30) \div 3, 20, WHITE) ELSE <<>>, Say("do nothing for a while")>>
Window == [title |-> "Alive when nothing happens", width |-> 640, height |-> 360, tps |-> 60]
====
