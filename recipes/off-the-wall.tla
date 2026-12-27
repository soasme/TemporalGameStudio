---- MODULE OffTheWall ----
EXTENDS Kit

VARIABLE balls
Init == balls = {[id |-> 1, x |-> 100, y |-> 200, dx |-> 5, dy |-> 3]}
Next == \E taps \in KeysPressed({"space"}) :
    balls' = {LET x == b.x + b.dx  y == b.y + b.dy IN [b EXCEPT !.x = Clamp(x, 14, 626), !.y = Clamp(y, 46, 346), !.dx = IF x \in 14..626 THEN @ ELSE -@, !.dy = IF y \in 46..346 THEN @ ELSE -@] : b \in balls}
             \cup (IF "space" \in taps /\ Cardinality(balls) < 12 THEN {[id |-> Cardinality(balls) + 1, x |-> 320, y |-> 180, dx |-> (Cardinality(balls) % 5) + 2, dy |-> -4]} ELSE {})
Draw == <<Room, {DrawCircle(b.x, b.y, 14, <<GOLD, RED, LIME, SKYBLUE>>[1 + (b.id % 4)]) : b \in balls}, Say("space for one more")>>
AlwaysInside == \A b \in balls : b.x \in 14..626 /\ b.y \in 46..346
Window == [title |-> "Off the wall", width |-> 640, height |-> 360, tps |-> 60]
====
