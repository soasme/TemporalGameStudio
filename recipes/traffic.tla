---- MODULE Traffic ----
EXTENDS Kit

Window == [title |-> "Traffic", width |-> 640, height |-> 360, tps |-> 8]
N == 11
Long == 60
VARIABLES at, v, t
Init == at = [i \in 1..N |-> 5 * i] /\ v = [i \in 1..N |-> 0] /\ t = 0
Next == \E keys \in KeysDown({"space"}) :
    LET Gap(i) == LET a == at[(i % N) + 1] IN ((a - at[i] + Long) % Long) - 1
        Want(i) == IF i = 1 /\ "space" \in keys THEN 0 ELSE Max(0, Min(Min(v[i] + 1, 4), Gap(i)) - One(Scatter(i * 31 + t * 7) < 15))
    IN  t' = (t + 1) % 991 /\ v' = [i \in 1..N |-> Min(Want(i), Gap(i))] /\ at' = [i \in 1..N |-> (at[i] + v'[i]) % Long]
Place(p) == Polar(<<320, 190>>, 6 * p, 120)
Draw == <<Field, DrawRing(<<320, 190>>, 98, 142, 0, 360, 60, <<70, 74, 90>>), [i \in 1..N |-> LET p == Place(at[i]) IN DrawRectanglePro(Rectangle(p[1], p[2], 22, 12), <<11, 6>>, 6 * at[i] + 90, IF i = 1 THEN GOLD ELSE IF v[i] = 0 THEN RED ELSE SKYBLUE)], Say("hold space: the yellow one brakes")>>
AlwaysApart == \A i, j \in 1..N : i # j => at[i] # at[j]
====
