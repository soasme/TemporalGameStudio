---- MODULE TimeHoldsItsBreath ----
EXTENDS Kit

With == 1
VARIABLES x, y, v, slow, wait
Init == x = 100 /\ y = 0 /\ v = 0 /\ slow = 0 /\ wait = 0
Next == \E taps \in KeysPressed({"space"}) :
    LET near == Abs(x - 380) < 40 /\ y > 20
        run  == slow = 0 \/ slow % 4 = 0
        up   == IF y = 0 THEN (IF "space" \in taps THEN 14 ELSE 0) ELSE v - 1
    IN  /\ slow' = (IF near /\ slow = 0 /\ wait = 0 THEN 48 * With ELSE Max(0, slow - 1)) /\ wait' = (IF near THEN 90 ELSE Max(0, wait - 1))
        /\ IF run THEN x' = Wrap(x + 5, 0, 660) /\ y' = Max(0, y + up) /\ v' = (IF y + up <= 0 THEN 0 ELSE up) ELSE UNCHANGED <<x, y, v>>
Draw == <<IF slow > 0 THEN Night ELSE Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawThing("bomb", 380, 282, 4), DrawHero(x, 300 - y, 1, IF y > 0 THEN "jump" ELSE IF (x \div 12) % 2 = 0 THEN "run1" ELSE "run2"), Say("jump over the bomb")>>
Window == [title |-> "Time holds its breath", width |-> 640, height |-> 360, tps |-> 60]
====
