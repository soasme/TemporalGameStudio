---- MODULE ShakeThatAddsUp ----
EXTENDS Kit

With == 1
VARIABLES shock, t      \* shock from 0 to 100
Init == shock = 0 /\ t = 0
Next == \E taps \in KeysPressed({"z", "x"}) :
    t' = (t + 1) % 3600 /\ shock' = Clamp(shock + 25 * One("z" \in taps) + 65 * One("x" \in taps) - 1, 0, 100)
Off(a) == With * ((shock * shock * (Sin(t * a) + Sin(t * (a + 24)))) \div 800000)
Draw == <<ClearBackground(BLACK), Mode2D(Camera2D(<<320 + Off(47), 180 + Off(61)>>, <<320, 180>>, Off(31) \div 8, 104), <<Room, DrawSolids({Rectangle(-40, 300, 720, 80)}), DrawHero(260, 300, 1, "stand"), DrawThing("bomb", 380, 276, 5)>>), DrawBar(12, 44, 100, 8, shock, 100, RED), Say("z is a knock, x a bang. add them up")>>
Window == [title |-> "Shake that adds up", width |-> 640, height |-> 360, tps |-> 60]
====
