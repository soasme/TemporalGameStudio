---- MODULE TheHappyAccident ----
EXTENDS Kit

VARIABLES man, v, foes, hops
Floor == {Rectangle(0, 320, 640, 40)}
Init == man = Man(60, 280) /\ v = 0 /\ foes = {<<160, 230>>, <<270, 200>>, <<380, 170>>, <<490, 140>>, <<590, 110>>} /\ hops = 0
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"space"}) :
    LET stand == OnFloor(man, Floor)  hit == {f \in foes : v > 0 /\ CheckCollisionRecs(man, Rectangle(f[1] - 22, f[2] - 14, 44, 28))}
        up == IF hit # {} THEN -12 ELSE IF "space" \in taps /\ stand THEN -15 ELSE Min(12, v + 1)  to == Move(man, <<4 * Axis(keys, "left", "right"), up>>, Floor)
    IN  man' = [to EXCEPT !.x = Clamp(@, 0, 616)] /\ v' = (IF to.y = man.y + up THEN up ELSE 0) /\ hops' = (IF stand THEN 0 ELSE hops + One(hit # {})) /\ UNCHANGED foes
Draw == <<Night, DrawSolids(Floor), {DrawThing("bat", f[1], f[2], 4) : f \in foes}, DrawMan(man, 1, v), IF hops > 1 THEN DrawText(<<hops, "!">>, man.x, man.y - 34, 30, GOLD) ELSE <<>>, Say("nobody planned that you can walk on bats")>>
Sound == IF hops' > hops THEN PlayTone(MidiNote(66 + 3 * Min(10, hops')), 90) ELSE <<>>
Window == [title |-> "The happy accident", width |-> 640, height |-> 360, tps |-> 60]
====
