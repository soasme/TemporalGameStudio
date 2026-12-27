---- MODULE ThrownBack ----
EXTENDS Kit

With == 1
VARIABLES foe, push, me, kick
Init == foe = 4000 /\ push = 0 /\ me = 2000 /\ kick = 0      \* tenths
Next == \E taps \in KeysPressed({"space"}) :
    LET hit == "space" \in taps
    IN  /\ push' = (IF hit THEN 120 * With ELSE (push * 82) \div 100) /\ foe' = Clamp((IF push < 5 THEN Approach(foe, 4000, 8) ELSE foe + push), 0, 6100)
        /\ kick' = (IF hit THEN 40 * With ELSE (kick * 75) \div 100) /\ me' = IF kick < 5 THEN Approach(me, 2000, 5) ELSE me - kick
Draw == <<Room, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(me \div 10, 300, 1, "stand"), DrawThing("turret", me \div 10 + 30, 276, 3), DrawThing("slime", foe \div 10, 280, IF push > 5 THEN 5 ELSE -5), IF kick > 25 THEN DrawLineEx(<<me \div 10 + 50, 272>>, <<foe \div 10 - 10, 278>>, 4, YELLOW) ELSE <<>>, Say("space shoots")>>
Window == [title |-> "Thrown back", width |-> 640, height |-> 360, tps |-> 60]
====
