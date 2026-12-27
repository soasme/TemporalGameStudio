---- MODULE Mines ----
EXTENDS Kit

Window == [title |-> "Mines", width |-> 640, height |-> 360, tps |-> 20]
Board == Cells(12, 8)
VARIABLES mines, open, over, s
Near(c, m) == Cardinality(Around(c) \cap m)
Init == mines = {} /\ open = {} /\ over = FALSE /\ s = 1
Next == \E taps \in KeysPressed({"mouse_left"}), m \in MousePosition(640, 360) : s' = (s % 97) + 1 /\
    LET c == <<1 + (m[1] - 80) \div 40, 1 + (m[2] - 36) \div 40>>
        now == TLCEval(IF mines = {} THEN {d \in Board : Scatter(d[1] * 17 + d[2] * 29 + s * 7) < 14 /\ d \notin Around(c) \cup {c}} ELSE mines)
        zero == TLCEval({d \in Board \ now : Near(d, now) = 0})
        shown == IF c \in zero THEN LET z == TLCEval(Reachable({c}, zero)) IN z \cup ((UNION {Around(d) : d \in z}) \cap Board) ELSE {c}
    IN  IF "mouse_left" \notin taps \/ (~over /\ c \notin Board) THEN UNCHANGED <<mines, open, over>>
        ELSE IF over \/ (mines # {} /\ open = Board \ mines) THEN mines' = {} /\ open' = {} /\ over' = FALSE
        ELSE mines' = now /\ open' = open \cup shown /\ over' = (c \in now)
Draw == <<Room, {LET x == 80 + 40 * (c[1] - 1)  y == 36 + 40 * (c[2] - 1)  n == Near(c, mines) IN IF c \in open THEN <<DrawRectangle(x + 1, y + 1, 38, 38, <<214, 218, 230>>), IF c \in mines THEN DrawThing("bomb", x + 20, y + 20, 4) ELSE IF n > 0 THEN DrawTextCentered(n, x + 20, y + 6, 30, <<BLUE, DARKGREEN, RED, PURPLE, MAROON, BLACK, BLACK, BLACK>>[n]) ELSE <<>>>> ELSE DrawRectangle(x + 1, y + 1, 38, 38, <<110, 116, 170>>) : c \in Board}, Say(IF over THEN "oh. click for another" ELSE IF mines # {} /\ open = Board \ mines THEN "all found!" ELSE "click")>>
====
