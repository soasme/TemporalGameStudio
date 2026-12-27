---- MODULE ASwarm ----
EXTENDS Kit

Window == [title |-> "A swarm", width |-> 640, height |-> 360, tps |-> 30]
N == 14
VARIABLES at, v      \* in tenths
Init == at = [i \in 1..N |-> <<(i * 1370) % 6400, (i * 890) % 3600>>] /\ v = [i \in 1..N |-> <<30 - ((i * 17) % 60), 30 - ((i * 23) % 60)>>]
SumOf(S, f(_)) == LET RECURSIVE G(_) G(T) == IF T = {} THEN 0 ELSE LET x == CHOOSE x \in T : TRUE IN f(x) + G(T \ {x}) IN G(S)
Next == \E m \in MousePosition(640, 360) :
    LET near(i) == {j \in 1..N \ {i} : Distance(at[i], at[j]) < 900}
        Wish(i, k) == LET S == near(i)  n == Max(1, Cardinality(S)) IN
            IF S = {} THEN 0 ELSE LET mean(j) == at[j][k]  speed(j) == v[j][k]  push(j) == IF Distance(at[i], at[j]) < 260 THEN Sign(at[i][k] - at[j][k]) * 9 ELSE 0 IN
                (SumOf(S, mean) \div n - at[i][k]) \div 110 + (SumOf(S, speed) \div n - v[i][k]) \div 6 + SumOf(S, push)
        New(i, k) == Clamp(v[i][k] + Wish(i, k) + (10 * m[k] - at[i][k]) \div 300, -75, 75)
    IN  v' = [i \in 1..N |-> <<New(i, 1), New(i, 2)>>] /\ at' = [i \in 1..N |-> <<at[i][1] + v[i][1], at[i][2] + v[i][2]>>]
Draw == <<Meadow, [i \in 1..N |-> DrawThing("bird", at[i][1] \div 10, at[i][2] \div 10, IF v[i][1] < 0 THEN -2 ELSE 2)], Say("they like the mouse")>>
====
