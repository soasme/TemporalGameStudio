---- MODULE APlaceToTryThings ----
EXTENDS Kit

Rocks == {Rectangle(0, 320, 640, 40), Rectangle(80, 240, 80, 12), Rectangle(200, 170, 80, 12), Rectangle(460, 120, 30, 200), Rectangle(580, 60, 30, 200)}
VARIABLES man, v, two, balls
Init == man = Man(300, 286) /\ v = 0 /\ two = TRUE /\ balls = [i \in 1..3 |-> [x |-> 330 + 40 * i, y |-> 300, dx |-> 0, dy |-> 0]]
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"space"}) :
    LET go == Axis(keys, "left", "right")  stand == OnFloor(man, Rocks)  wall == go # 0 /\ Overlaps([man EXCEPT !.x = @ + go], Rocks)
        jump == "space" \in taps /\ (stand \/ wall \/ two)  up == IF jump THEN -13 ELSE IF wall /\ v > 0 THEN 2 ELSE Min(12, v + 1)  to == Move(man, <<4 * go, up>>, Rocks)
    IN  /\ man' = [to EXCEPT !.x = Clamp(@, 0, 616), !.y = Max(@, -60)] /\ v' = (IF to.y = man.y + up THEN up ELSE 0) /\ two' = (stand \/ wall \/ (two /\ ~jump))
        /\ balls' = [i \in DOMAIN balls |-> LET b == balls[i]  hit == Abs(b.x - man.x - 12) < 22 /\ Abs(b.y - man.y - 17) < 26 IN
              IF hit THEN [b EXCEPT !.dx = 4 * go + Sign(b.x - man.x - 12) * 3, !.dy = -9, !.y = @ - 9] ELSE [b EXCEPT !.x = Clamp(@ + b.dx, 10, 440), !.dx = IF @ + b.x \in 10..440 THEN @ ELSE -@, !.y = Min(310, @ + b.dy), !.dy = IF b.y + @ >= 310 THEN (IF @ > 3 THEN -(@ * 2) \div 3 ELSE 0) ELSE @ + 1]]
Draw == <<Room, DrawSolids(Rocks), [i \in DOMAIN balls |-> DrawCircle(balls[i].x, balls[i].y, 10, <<RED, GOLD, SKYBLUE>>[i])], DrawMan(man, 1, v), Say("jump, jump again, climb the walls, kick the balls")>>
Window == [title |-> "A place to try things", width |-> 640, height |-> 360, tps |-> 60]
====
