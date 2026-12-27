---- MODULE ItWobbles ----
EXTENDS Kit

Stiff == 12    \* percent
Loss  == 8     \* percent
VARIABLES at, v
Init == at = 0 /\ v = 0
Next == \E taps \in KeysPressed({"space"}) :
    LET now == ((v - (at * Stiff) \div 100) * (100 - Loss)) \div 100 + (IF "space" \in taps THEN 400 ELSE 0)
    IN  v' = now /\ at' = Clamp(at + now, -3000, 3000)
Draw == <<Room, DrawRectangle(316, 190, 8, 170, BROWN), DrawRectanglePro(Rectangle(320, 200, 220, 80), <<110, 80>>, at \div 100, BEIGE), DrawRectanglePro(Rectangle(320, 200, 160, 8), <<80, 44>>, at \div 100, BROWN), Say("space knocks on the sign")>>
Window == [title |-> "It wobbles", width |-> 640, height |-> 360, tps |-> 60]
====
