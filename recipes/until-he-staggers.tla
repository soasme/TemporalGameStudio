---- MODULE UntilHeStaggers ----
EXTENDS Kit

Most == 100
VARIABLES poise, down, hp
Init == poise = 0 /\ down = 0 /\ hp = 60
Next == \E taps \in KeysPressed({"space"}) :
    LET hit == "space" \in taps  now == IF hit THEN poise + 24 ELSE poise - One(poise > 0)
    IN  /\ down' = (IF down > 0 THEN down - 1 ELSE IF now >= Most THEN 100 ELSE 0) /\ poise' = (IF down > 0 \/ now >= Most THEN 0 ELSE now)
        /\ hp' = IF hp <= 0 THEN 60 ELSE IF hit THEN hp - (IF down > 0 THEN 6 ELSE 1) ELSE hp
Draw == <<Room, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(250, 300, 1, "stand"), IF down > 0 THEN DrawRectanglePro(Rectangle(370, 290, 70, 50), <<35, 25>>, 10, MAROON) ELSE DrawThing("brute", 370, 264, -6), DrawBar(300, 180, 140, 10, hp, 60, RED), DrawBar(300, 198, 140, 5, poise, Most, GOLD), Say(IF down > 0 THEN "now!" ELSE "press space, quickly")>>
Window == [title |-> "Until he staggers", width |-> 640, height |-> 360, tps |-> 60]
====
