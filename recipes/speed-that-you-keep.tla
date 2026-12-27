---- MODULE SpeedThatYouKeep ----
EXTENDS Kit

With == 1
Run == 45
Lose == 1      \* of the speed above a run, in each tick
VARIABLES x, v
High(at) == 60 + (Cos((at \div 10) % 360) * 50) \div 1000          \* a valley, and a hill, and a valley
Slope(at) == High(at + 100) - High(at)                              \* over ten pixels
Init == x = 100 /\ v = 0
Next == \E keys \in KeysDown({"left", "right"}) :
    LET go   == Axis(keys, "left", "right")
        push == IF Abs(v) > Run /\ go * v > 0 THEN v - Sign(v) * Lose ELSE Approach(v, go * Run, 4)
        roll == push - Slope(x)
    IN  v' = (IF With = 1 THEN Clamp(roll, -130, 130) ELSE Clamp(roll, -Run, Run)) /\ x' = Wrap(x + v', 0, 7200)
Draw == <<Meadow, {DrawRectangle(10 * i, 300 - High(100 * i), 10, 300, <<96, 190, 110>>) : i \in 0..63}, DrawHero(x \div 10, 302 - High(x), IF v < 0 THEN -1 ELSE 1, IF (x \div 120) % 2 = 0 THEN "run1" ELSE "run2"),
          DrawBar(12, 44, 200, 10, Abs(v), 130, IF Abs(v) > Run THEN GOLD ELSE LIME), Say("run down the hill")>>
Window == [title |-> "Speed that you keep", width |-> 640, height |-> 360, tps |-> 60]
====
