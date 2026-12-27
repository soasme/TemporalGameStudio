---- MODULE TurnACard ----
EXTENDS Kit

VARIABLES up, t, who
Init == up = {} /\ t = 0 /\ who = 1
Next == \E taps \in KeysPressed({"mouse_left"}), m \in MousePosition(640, 360) :
    LET at == {i \in 1..5 : CheckCollisionPointRec(m, Rectangle(30 + 118 * (i - 1), 110, 104, 150))}
    IN  IF t > 0 THEN t' = t - 1 /\ up' = (IF t = 10 THEN (up \ {who}) \cup ({who} \ up) ELSE up) /\ UNCHANGED who
        ELSE IF "mouse_left" \in taps /\ at # {} THEN t' = 20 /\ who' = (CHOOSE i \in at : TRUE) /\ UNCHANGED up ELSE UNCHANGED <<up, t, who>>
Draw == <<Room, [i \in 1..5 |-> LET w == IF i = who THEN Max(6, (104 * Abs(Cos(9 * (20 - t)))) \div 1000) ELSE 104  r == Rectangle(82 + 118 * (i - 1) - w \div 2, 110, w, 150) IN
          <<DrawRectangleRounded(r, 16, 6, IF i \in up THEN RAYWHITE ELSE MAROON), IF i \in up /\ w > 60 THEN DrawThing(<<"heart", "sword", "gem", "skull", "star">>[i], 82 + 118 * (i - 1), 185, 6) ELSE <<>>>>], Say("click a card")>>
Window == [title |-> "Turn a card", width |-> 640, height |-> 360, tps |-> 60]
====
