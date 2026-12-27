---- MODULE OneButtonForWhatIsNear ----
EXTENDS Kit

Near == << [x |-> 120, what |-> "door", verb |-> "open"], [x |-> 300, what |-> "key", verb |-> "take"], [x |-> 500, what |-> "ghost", verb |-> "talk"] >>
VARIABLES x, did, t
Init == x = 210 /\ did = "" /\ t = 0
Reach == {i \in DOMAIN Near : Abs(Near[i].x - x) < 60}
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"space"}) :
    /\ x' = Clamp(x + 4 * Axis(keys, "left", "right"), 20, 620) /\ t' = (IF "space" \in taps /\ Reach # {} THEN 60 ELSE Max(0, t - 1))
    /\ did' = IF "space" \in taps /\ Reach # {} THEN "you " \o Near[CHOOSE i \in Reach : TRUE].verb \o " the " \o Near[CHOOSE i \in Reach : TRUE].what ELSE did
Draw == <<Room, DrawSolids({Rectangle(0, 300, 640, 60)}), {DrawThing(Near[i].what, Near[i].x, 270, 5) : i \in DOMAIN Near}, {DrawTextCentered("space: " \o Near[i].verb, Near[i].x, 200, 20, GOLD) : i \in Reach}, DrawHero(x, 300, 1, "stand"), Say(IF t > 0 THEN did ELSE "walk up to something")>>
Window == [title |-> "One button for what is near", width |-> 640, height |-> 360, tps |-> 60]
====
