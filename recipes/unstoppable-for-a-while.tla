---- MODULE UnstoppableForAWhile ----
EXTENDS Kit

Long == 480
VARIABLES x, t, foes
Init == x = 320 /\ t = 0 /\ foes = {60, 580}
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"space"}) :
    LET near == {f \in foes : Abs(f - x) < 26}
    IN  /\ x' = Clamp(x + (IF t > 0 THEN 6 ELSE 4) * Axis(keys, "left", "right"), 20, 620) /\ t' = (IF "space" \in taps /\ t = 0 THEN Long ELSE Max(0, t - 1))
        /\ foes' = LET left == IF t > 0 THEN foes \ near ELSE foes IN IF left = {} THEN {40, 600} ELSE {f + (IF t > 0 THEN Sign(f - x) ELSE Sign(x - f)) * One(f \in 30..610) : f \in left}
Music == IF t > 0 THEN PlayTune([i \in 1..8 |-> MidiNote(<<72, 76, 79, 84, 79, 76, 74, 77>>[i])], 90, "square", 25) ELSE PlayTune(<<MidiNote(48), 0, MidiNote(51), 0>>, 250, "triangle", 40)
Draw == <<Night, DrawSolids({Rectangle(0, 300, 640, 60)}), {IF t > 0 THEN DrawShape("slime", f, 284, 4, SKYBLUE) ELSE DrawThing("slime", f, 284, 4) : f \in foes}, IF t > 100 \/ (t \div 8) % 2 = 1 THEN DrawHeroShape(x, 300, 1, "run1", <<RED, GOLD, LIME, SKYBLUE, VIOLET>>[1 + ((t \div 4) % 5)]) ELSE DrawHero(x, 300, 1, "stand"), DrawBar(12, 44, 200, 10, t, Long, GOLD), Say("space takes the star")>>
Window == [title |-> "Unstoppable, for a while", width |-> 640, height |-> 360, tps |-> 60]
====
