---- MODULE Blink ----
EXTENDS Kit

Far == 120
Rocks == {Rectangle(0, 300, 640, 60), Rectangle(300, 200, 20, 100), Rectangle(480, 80, 24, 220)}
VARIABLES man, side, was, t
Init == man = Man(60, 266) /\ side = 1 /\ was = Man(60, 266) /\ t = 0
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"space"}) :
    LET go   == Axis(keys, "left", "right")
        free == {d \in 0..Far : ~Overlaps([man EXCEPT !.x = @ + side * d], Rocks)}
        best == CHOOSE d \in free : \A e \in free : e <= d
        jump == "space" \in taps /\ t = 0
        to   == IF jump THEN [man EXCEPT !.x = @ + side * best] ELSE MoveX(man, 3 * go, Rocks)
    IN  man' = [to EXCEPT !.x = Clamp(@, 0, 616)] /\ side' = (IF go = 0 THEN side ELSE go) /\ was' = (IF jump THEN man ELSE was) /\ t' = IF jump THEN 20 ELSE Max(0, t - 1)
Draw == <<Room, DrawSolids(Rocks), IF t > 0 THEN DrawHeroShape(was.x + 12, 300, side, "stand", <<190, 140, 255, 10 * t>>) ELSE <<>>, DrawMan(man, side, 0), Say("space goes right through a thin wall")>>
Effects == IF t' = 20 THEN Burst(<<man.x + 12, 280>>, 12, VIOLET, 200, 300) ELSE <<>>
Window == [title |-> "Blink", width |-> 640, height |-> 360, tps |-> 60]
====
