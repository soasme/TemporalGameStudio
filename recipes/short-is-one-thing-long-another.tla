---- MODULE ShortIsOneThingLongAnother ----
EXTENDS Kit

Long == 18
VARIABLES held, shield, balls
Init == held = 0 /\ shield = FALSE /\ balls = {}
Next == \E keys \in KeysDown({"space"}) :
    LET down == "space" \in keys
        tap  == ~down /\ held \in 1..Long
    IN  /\ held' = (IF down THEN Min(held + 1, 99) ELSE 0) /\ shield' = (down /\ held >= Long)
        /\ balls' = {b + 9 : b \in {b \in balls : b < 640}} \cup (IF tap THEN {240} ELSE {})
Draw == <<Room, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(220, 300, 1, "stand"), IF shield THEN DrawThing("shield", 256, 276, 5) ELSE <<>>, {DrawCircle(b, 274, 7, ORANGE) : b \in balls}, Say("tap space to throw, hold it for the shield")>>
Window == [title |-> "Short is one thing, long another", width |-> 640, height |-> 360, tps |-> 60]
====
