---- MODULE Crouch ----
EXTENDS Kit

With == 1
Rocks == {Rectangle(0, 300, 640, 60), Rectangle(240, 180, 160, 96)}
VARIABLE man
Tall(m) == [m EXCEPT !.y = 266, !.height = 34]
Low(m)  == [m EXCEPT !.y = 280, !.height = 20]
Init == man = Man(100, 266)
Next == \E keys \in KeysDown({"left", "right", "down"}) :
    LET bent == man.height = 20
        want == IF "down" \in keys \/ (bent /\ With = 1 /\ Overlaps(Tall(man), Rocks)) THEN Low(man) ELSE Tall(man)
        to   == Move(want, <<(IF want.height = 20 THEN 2 ELSE 4) * Axis(keys, "left", "right"), 0>>, Rocks)
    IN  man' = [to EXCEPT !.x = Clamp(@, 0, 616)]
Draw == <<Room, DrawSolids(Rocks), IF man.height = 20 THEN DrawThing("slime", man.x + 12, 288, 3) ELSE DrawMan(man, 1, 0), DrawRectangleLines(man.x, man.y, 24, man.height, GOLD), Say("hold down to crawl, and let go in the tunnel")>>
NeverInTheRock == ~Overlaps(man, Rocks)
Window == [title |-> "Crouch", width |-> 640, height |-> 360, tps |-> 60]
====
