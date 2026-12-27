------------------------------ MODULE Thousand ------------------------------
(* A thousand things that move, to see how long that takes: make bench      *)
EXTENDS Studio
CONSTANT Many
VARIABLE stars
Window == [title |-> "Thousand", width |-> 640, height |-> 480]
Init == stars = [i \in 1..Many |-> [x |-> (i * 97) % 640, y |-> (i * 61) % 480, v |-> 1 + (i % 5)]]
Next == \E keys \in KeysDown({"left"}) :
    stars' = [i \in 1..Many |-> [stars[i] EXCEPT !.x = (@ + (IF "left" \in keys THEN -1 ELSE 1) * stars[i].v) % 640]]
Draw == <<ClearBackground(BLACK), [i \in 1..Many |-> DrawPixel(stars[i].x, stars[i].y, WHITE)]>>
=============================================================================
