---- MODULE AllOfItAtOnce ----
EXTENDS Kit

Leap  == 1     \* it jumps
Spark == 1
Tone  == 1
Quake == 1
VARIABLES t, n
Init == t = 0 /\ n = 0
Next == \E taps \in KeysPressed({"space"}) : IF "space" \in taps THEN t' = 14 /\ n' = n + 1 ELSE t' = Max(0, t - 1) /\ UNCHANGED n
Draw == <<Room, DrawThing("chest", 320, 220 - (Leap * t * (14 - t)) \div 2, 8 + Leap * One(t > 8)), DrawTextCentered(n, 320, 80, 40, GOLD), Say("space. then set some of the numbers to 0")>>
Effects == IF t' = 14 THEN <<IF Spark = 1 THEN Burst(<<320, 200>>, 24, GOLD, 350, 500) ELSE <<>>, IF Quake = 1 THEN Shake(6, 150) ELSE <<>>>> ELSE <<>>
Sound == IF t' = 14 /\ Tone = 1 THEN <<PlayToneEx("noise", 500, 100, 120, 60), PlayToneEx("sine", 500, 900, 160, 50)>> ELSE <<>>
Window == [title |-> "All of it at once", width |-> 640, height |-> 360, tps |-> 60]
====
