---- MODULE FireInTheWood ----
EXTENDS Kit

Window == [title |-> "Fire in the wood", width |-> 640, height |-> 360, tps |-> 10]
VARIABLES trees, fire, ash, t
Wood == {c \in Cells(32, 17) : c[2] > 2 /\ Scatter(c[1] * 13 + c[2] * 41) < 72}
Init == trees = Wood /\ fire = {} /\ ash = {} /\ t = 0
Next == \E taps \in KeysPressed({"mouse_left", "space"}), m \in MousePosition(640, 360) :
    LET c == <<1 + m[1] \div 20, 1 + m[2] \div 20>>  lit == {d \in trees : Beside(d) \cap fire # {} /\ Scatter(d[1] * 7 + d[2] * 3 + t) < 60} \cup (IF "mouse_left" \in taps THEN {c} \cap trees ELSE {})
        out == {d \in fire : Scatter(d[1] + d[2] * 9 + t) < 30}
    IN  t' = (t + 1) % 1000 /\ IF "space" \in taps THEN trees' = Wood /\ fire' = {} /\ ash' = {} ELSE trees' = trees \ lit /\ fire' = (fire \cup lit) \ out /\ ash' = ash \cup out
Draw == <<ClearBackground(<<96, 120, 80>>), {DrawCircle(c[1] * 20 - 10, c[2] * 20 - 10, 9, DARKGREEN) : c \in trees}, {DrawCircle(c[1] * 20 - 10, c[2] * 20 - 10, 8 + ((t + c[1]) % 3), IF (t + c[2]) % 2 = 0 THEN ORANGE ELSE YELLOW) : c \in fire}, {DrawCircle(c[1] * 20 - 10, c[2] * 20 - 10, 4, <<60, 50, 50>>) : c \in ash}, Say("click on a tree. space: a new wood")>>
====
