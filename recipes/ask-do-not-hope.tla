---- MODULE AskDoNotHope ----
EXTENDS Kit

Window == [title |-> "Ask, do not hope", width |-> 640, height |-> 360, tps |-> 20]
With == 1
VARIABLES keys_, doors, at
\* One key opens either door. Behind the first is another key. Behind the second is the gem.
Init == keys_ = 1 /\ doors = {} /\ at = 1
Next == \E taps \in KeysPressed({"left", "right", "space"}) :
    LET open == "space" \in taps /\ keys_ > 0 /\ at \notin doors /\ (With = 0 \/ at = 1 \/ 1 \in doors) IN
    /\ at' = Clamp(at + Axis(taps, "left", "right"), 1, 2)
    /\ IF open THEN doors' = doors \cup {at} /\ keys_' = keys_ - 1 + One(at = 1) ELSE UNCHANGED <<doors, keys_>>
Draw == <<Room, DrawSolids({Rectangle(0, 300, 640, 60)}), {<<DrawThing("door", 100 + 220 * i, 240, 14), IF i \in doors THEN <<DrawRectangle(66 + 220 * i, 180, 68, 120, <<20, 20, 40>>), DrawThing(<<"key", "gem">>[i], 100 + 220 * i, 240, 5)>> ELSE <<>>>> : i \in 1..2}, DrawHero(40 + 220 * at, 300, 1, "stand"), [i \in 1..keys_ |-> DrawThing("key", 30 + 50 * i, 60, 4)], Say(IF doors = {1, 2} THEN "all is open" ELSE IF keys_ = 0 THEN "and now you are stuck" ELSE "left, right, space")>>
NeverStuck == ~(keys_ = 0 /\ doors # {1, 2})
====
