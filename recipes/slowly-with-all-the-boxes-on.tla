---- MODULE SlowlyWithAllTheBoxesOn ----
EXTENDS Kit

VARIABLES t, part, slow, boxes, y, v
Init == t = 0 /\ part = 0 /\ slow = FALSE /\ boxes = TRUE /\ y = 0 /\ v = 0
Next == \E keys \in KeysDown({"space"}), taps \in KeysPressed({"z", "x"}) :
    LET up == IF y = 0 THEN (IF "space" \in keys THEN 13 ELSE 0) ELSE v - 1  go == ~slow \/ part = 0 IN
    /\ slow' = (IF "z" \in taps THEN ~slow ELSE slow) /\ boxes' = (IF "x" \in taps THEN ~boxes ELSE boxes) /\ part' = (part + 1) % 10
    /\ IF go THEN t' = (t + 1) % 130 /\ y' = Max(0, y + up) /\ v' = (IF y + up <= 0 THEN 0 ELSE up) ELSE UNCHANGED <<t, y, v>>
Foe == Rectangle(630 - 5 * t, 274, 30, 26)
Me == Rectangle(190, 270 - y, 20, 30)
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawThing("slime", Foe.x + 15, 284, 4), DrawHero(200, 300 - y, 1, IF y > 0 THEN "jump" ELSE "stand"), IF boxes THEN <<DrawRectangleLinesEx(Foe, 2, RED), DrawRectangleLinesEx(Me, 2, IF CheckCollisionRecs(Me, Foe) THEN RED ELSE BLUE)>> ELSE <<>>, Say("z slows it, x shows the boxes, space jumps")>>
Window == [title |-> "Slowly, with all the boxes on", width |-> 640, height |-> 360, tps |-> 60]
====
