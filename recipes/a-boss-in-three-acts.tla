---- MODULE ABossInThreeActs ----
EXTENDS Kit

VARIABLES hp, roar, t
Init == hp = 60 /\ roar = 0 /\ t = 0
Act(h) == IF h > 40 THEN 1 ELSE IF h > 20 THEN 2 ELSE 3
Next == \E taps \in KeysPressed({"space"}) :
    LET now == IF roar = 0 /\ "space" \in taps THEN hp - 2 ELSE hp
    IN  hp' = (IF now <= 0 THEN 60 ELSE now) /\ roar' = (IF now > 0 /\ Act(now) # Act(hp) THEN 60 ELSE Max(0, roar - 1)) /\ t' = (t + 1) % 360
Draw == LET a == Act(hp) IN <<Night, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawThing("brute", 420 + (IF roar > 0 THEN (roar % 3) * 3 ELSE (Sin(t * a * 2) * 30 * a) \div 1000), 244, -7 - a),
      IF roar = 0 THEN {DrawCircle(400 - ((t * 5 + 120 * i) % 420), 280 - (IF a = 1 THEN 0 ELSE (Abs(Sin(t * 6 + 90 * i)) * 70) \div 1000), 8, <<YELLOW, ORANGE, RED>>[a]) : i \in 1..a} ELSE <<>>, DrawHero(120, 300, 1, "stand"), DrawBar(120, 44, 400, 12, hp, 60, <<LIME, ORANGE, RED>>[a]), {DrawRectangle(120 + (400 * i) \div 3, 42, 3, 16, BLACK) : i \in 1..2}, Say("space strikes")>>
Effects == IF roar' = 60 THEN <<Shake(12, 700)>> ELSE <<>>
Sound == IF roar' = 60 THEN PlayToneEx("noise", 300, 60, 900, 90) ELSE IF hp' < hp THEN PlayToneEx("square", 300, 200, 50, 30) ELSE <<>>
Window == [title |-> "A boss in three acts", width |-> 640, height |-> 360, tps |-> 60]
====
