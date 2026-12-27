---- MODULE AHeartThatBeats ----
EXTENDS Kit

VARIABLES life, t
Init == life = 100 /\ t = 0
Every == IF life > 40 THEN 0 ELSE 22 + life
Next == \E keys \in KeysDown({"left", "right"}) : life' = Clamp(life + Axis(keys, "left", "right"), 1, 100) /\ t' = IF Every = 0 \/ t >= Every THEN 0 ELSE t + 1
Draw == <<Room, DrawThing("heart", 320, 180, 14 + One(Every > 0 /\ t < 8) * 3), DrawBar(170, 290, 300, 14, life, 100, IF life > 40 THEN LIME ELSE RED), Say("left takes life, right gives it")>>
Sound == IF Every > 0 /\ (t' = 1 \/ t' = 10) THEN PlayToneEx("sine", 70, 45, 110, 90) ELSE <<>>
Window == [title |-> "A heart that beats", width |-> 640, height |-> 360, tps |-> 60]
====
