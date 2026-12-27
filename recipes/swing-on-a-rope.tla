---- MODULE SwingOnARope ----
EXTENDS Kit

Long == 150    \* pixels of rope
Hook == <<320, 40>>
VARIABLES angle, turn, at, v, hangs      \* angle in tenths of a degree, 900 is straight down
Init == angle = 1500 /\ turn = 0 /\ at = Polar(Hook, 150, Long) /\ v = <<0, 0>> /\ hangs = TRUE
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"space"}) :
    IF hangs
    THEN LET spin == turn + (Cos(angle \div 10) * 13) \div 1000 - 2 * Axis(keys, "left", "right")
             to   == Polar(Hook, (angle + spin) \div 10, Long)
         IN  /\ turn' = (spin * 998) \div 1000 /\ angle' = angle + spin /\ at' = to
             /\ hangs' = ("space" \notin taps) /\ v' = <<-(spin * Long * Sin(angle \div 10)) \div 573000, (spin * Long * Cos(angle \div 10)) \div 573000>>
    ELSE IF at[2] > 380 \/ at[1] \notin -40..680 THEN angle' = 1500 /\ turn' = 0 /\ hangs' = TRUE /\ UNCHANGED <<at, v>>
         ELSE at' = <<at[1] + v[1], at[2] + v[2]>> /\ v' = <<v[1], v[2] + 1>> /\ UNCHANGED <<angle, turn, hangs>>
Draw == <<Room, DrawCircleV(Hook, 6, GOLD), IF hangs THEN DrawLineEx(Hook, at, 3, BEIGE) ELSE <<>>, DrawHero(at[1], at[2] + 34, IF turn > 0 THEN -1 ELSE 1, "jump"), Say("swing with left and right, let go with space")>>
Window == [title |-> "Swing on a rope", width |-> 640, height |-> 360, tps |-> 60]
====
