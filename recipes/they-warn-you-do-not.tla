---- MODULE TheyWarnYouDoNot ----
EXTENDS Kit

Warn == 40     \* ticks before the foe strikes
VARIABLES mine, his, hits
Init == mine = 0 /\ his = 0 /\ hits = 0
Next == \E taps \in KeysPressed({"space"}) :
    /\ mine' = (IF "space" \in taps /\ mine = 0 THEN 24 ELSE Max(0, mine - 1)) /\ his' = (his + 1) % 160
    /\ hits' = hits + One(mine' = 24)
Winds == his \in 100..(99 + Warn)
Draw == <<Room, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(240 + (IF mine > 12 THEN 12 ELSE mine), 300, 1, IF mine > 0 THEN "run1" ELSE "stand"), IF mine > 0 THEN DrawThing("sword", 262 + 2 * mine, 280, 4) ELSE <<>>,
          IF Winds THEN DrawShape("brute", 420 + (his - 100) \div 4, 270, -5, <<255, 200 - 4 * (his - 100), 120>>) ELSE DrawThing("brute", IF his > 99 + Warn THEN 360 ELSE 420, 270, -5),
          IF Winds THEN DrawText("!", 440, 200, 40, RED) ELSE <<>>, Say("space strikes at once. he does not")>>
Window == [title |-> "They warn, you do not", width |-> 640, height |-> 360, tps |-> 60]
====
