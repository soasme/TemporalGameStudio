---- MODULE HelpWithoutAWordAboutIt ----
EXTENDS Kit

Speed  == 100   \* percent
Hearts == 3
Hurts  == 1     \* 0: nothing does
VARIABLES t, part, y, v, life
Init == t = 0 /\ part = 0 /\ y = 0 /\ v = 0 /\ life = Hearts
Next == \E keys \in KeysDown({"space"}) :
    IF part + Speed < 100 THEN part' = part + Speed /\ UNCHANGED <<t, y, v, life>>
    ELSE LET up == IF y = 0 THEN (IF "space" \in keys THEN 13 ELSE 0) ELSE v - 1  x == 500 - ((t * 5) % 560) IN
         part' = (part + Speed) % 100 /\ t' = (t + 1) % 1120 /\ y' = Max(0, y + up) /\ v' = (IF y + up <= 0 THEN 0 ELSE up) /\ life' = IF Hurts = 1 /\ x = 150 /\ y < 30 THEN (IF life <= 1 THEN Hearts ELSE life - 1) ELSE Min(life, Max(1, Hearts))
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawThing("slime", 500 - ((t * 5) % 560), 284, 4), DrawHero(150, 300 - y, 1, IF y > 0 THEN "jump" ELSE "stand"), DrawHearts(12, 44, life, Max(1, Hearts)), Say("jump with space. set the numbers as you like")>>
Window == [title |-> "Help without a word about it", width |-> 640, height |-> 360, tps |-> 60]
====
