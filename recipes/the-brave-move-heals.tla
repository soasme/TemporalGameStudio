---- MODULE TheBraveMoveHeals ----
EXTENDS Kit

VARIABLES x, life, t
Init == x = 100 /\ life = 40 /\ t = 0
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"space"}) :
    LET near == x > 380  bites == near /\ (t + 1) % 90 = 0
    IN  /\ x' = Clamp(x + 5 * Axis(keys, "left", "right"), 20, 430) /\ t' = (t + 1) % 90
        /\ life' = Clamp(life - (IF bites THEN 25 ELSE 0) + (IF "space" \in taps /\ near THEN 6 ELSE 0), 0, 100)
Draw == <<Room, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawRectangle(380, 300, 90, 8, IF t > 60 THEN RED ELSE GOLD), DrawThing("brute", 500 - (IF t < 8 THEN 30 ELSE 0), 264, -6), DrawHero(x, 300, 1, IF life = 0 THEN "hurt" ELSE "stand"), DrawBar(12, 44, 200, 12, life, 100, RED), Say("strike from the gold line, and step back when it is red")>>
Effects == IF life' > life THEN Burst(<<x, 260>>, 5, RED, 100, 300) ELSE <<>>
Window == [title |-> "The brave move heals", width |-> 640, height |-> 360, tps |-> 60]
====
