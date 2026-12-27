---- MODULE SoMuchAndNoMore ----
EXTENDS Kit

Window == [title |-> "So much, and no more", width |-> 640, height |-> 360, tps |-> 20]
Deeds == [z |-> [say |-> "strike: 6", cost |-> 1, hits |-> 6, guards |-> 0], x |-> [say |-> "guard: 5", cost |-> 1, hits |-> 0, guards |-> 5], c |-> [say |-> "smash: 15", cost |-> 2, hits |-> 15, guards |-> 0]]
VARIABLES power, foe, me, guard, turn
Init == power = 3 /\ foe = 60 /\ me = 30 /\ guard = 0 /\ turn = 1
Next == \E taps \in KeysPressed(DOMAIN Deeds \cup {"space"}) :
    LET can == {k \in taps \ {"space"} : Deeds[k].cost <= power} IN
    IF foe <= 0 \/ me <= 0 THEN "space" \in taps /\ power' = 3 /\ foe' = 60 /\ me' = 30 /\ guard' = 0 /\ turn' = 1
    ELSE IF "space" \in taps THEN power' = 3 /\ guard' = 0 /\ me' = me - Max(0, 5 + 2 * turn - guard) /\ turn' = turn + 1 /\ UNCHANGED foe
    ELSE IF can = {} THEN UNCHANGED <<power, foe, me, guard, turn>>
    ELSE LET d == Deeds[CHOOSE k \in can : TRUE] IN power' = power - d.cost /\ foe' = foe - d.hits /\ guard' = guard + d.guards /\ UNCHANGED <<me, turn>>
Won == foe <= 0
Draw == <<Room, DrawSolids({Rectangle(0, 260, 640, 100)}), DrawHero(160, 260, 1, "stand"), DrawBar(110, 210, 100, 10, me, 30, RED), DrawText(<<"guard", guard>>, 110, 180, 20, SKYBLUE), DrawThing("brute", 460, 224, -6), DrawBar(410, 170, 100, 10, foe, 60, RED), DrawText(<<"will hit for", 5 + 2 * turn>>, 390, 140, 20, ORANGE), [i \in 1..power |-> DrawCircle(30 + 30 * (i - 1), 60, 11, GOLD)],
          DrawText("z  strike 6        x  guard 5        c  smash 15 (two points)", 30, 290, 20, WHITE), Say(IF foe <= 0 THEN "won! space" ELSE IF me <= 0 THEN "lost. space" ELSE "space ends the turn")>>
AlwaysPaid == power \in 0..3
====
