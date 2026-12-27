---- MODULE EverythingInATable ----
EXTENDS Kit

Kinds == [ slime |-> [speed |-> 1, hop |-> 8, life |-> 2, size |-> 4], bat |-> [speed |-> 3, hop |-> 60, life |-> 1, size |-> 3], brute |-> [speed |-> 1, hop |-> 0, life |-> 5, size |-> 7], ghost |-> [speed |-> 2, hop |-> 30, life |-> 1, size |-> 4] ]
VARIABLES foes, t
Init == foes = <<>> /\ t = 0
Names == <<"slime", "bat", "brute", "ghost">>
Next == \E taps \in KeysPressed({"1", "2", "3", "4"}) :
    LET new == {i \in 1..4 : ToString(i) \in taps}  walk == SelectSeq([i \in DOMAIN foes |-> [foes[i] EXCEPT !.x = @ - Kinds[foes[i].kind].speed]], LAMBDA f : f.x > -30) IN
    t' = (t + 1) % 3600 /\ foes' = IF new = {} \/ Len(walk) > 12 THEN walk ELSE Append(walk, [kind |-> Names[CHOOSE i \in new : TRUE], x |-> 660])
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), [i \in DOMAIN foes |-> LET f == foes[i]  k == Kinds[f.kind] IN <<DrawThing(f.kind, f.x, 300 - 5 * k.size - Abs((k.hop * Sin(3 * f.x)) \div 1000), k.size), DrawHearts(f.x - 9 * k.life, 306, k.life, k.life)>>], Say("1, 2, 3, 4 send one")>>
Window == [title |-> "Everything in a table", width |-> 640, height |-> 360, tps |-> 60]
====
