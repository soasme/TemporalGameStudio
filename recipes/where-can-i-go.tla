---- MODULE WhereCanIGo ----
EXTENDS Kit

Window == [title |-> "Where can I go?", width |-> 640, height |-> 360, tps |-> 20]
Map == <<"................", "...tt......ww...", "...ttt....www...", "....tt....www...", "..........ww....", "...ww......tt...", "..www.....tttt..", "...w.......tt...", "................">>
Cost(c) == IF c \in CellsWith(Map, {"t"}) THEN 2 ELSE 1
Land == CellsWith(Map, {".", "t"})
Steps_ == 4
VARIABLES me, over, can      \* `can` is what is left on each cell, worked out once for each step
RECURSIVE Go(_, _)
Go(left, n) == IF n = 0 THEN left ELSE LET more == TLCEval({d \in (UNION {Beside(c) : c \in DOMAIN left}) \cap Land : \E c \in Beside(d) \cap DOMAIN left : left[c] >= Cost(d)})
                  Best(d) == LET ways == {left[c] - Cost(d) : c \in Beside(d) \cap DOMAIN left} \cup (IF d \in DOMAIN left THEN {left[d]} ELSE {}) IN CHOOSE v \in ways : \A u \in ways : u <= v
              IN  Go(TLCEval([d \in DOMAIN left \cup more |-> Best(d)]), n - 1)
Reach(c) == Go([d \in {c} |-> Steps_], Steps_)
Init == me = <<7, 5>> /\ over = <<7, 5>> /\ can = Reach(<<7, 5>>)
Next == \E taps \in KeysPressed({"mouse_left"}), m \in MousePosition(640, 360) : LET c == CellAt(m, 40)  go == "mouse_left" \in taps /\ c \in DOMAIN can IN over' = c /\ me' = (IF go THEN c ELSE me) /\ can' = IF go THEN Reach(c) ELSE can
Draw == <<ClearBackground(<<70, 140, 210>>), {DrawRectangleRec(CellRec(c, 40), IF Cost(c) = 2 THEN <<70, 140, 90>> ELSE <<130, 190, 130>>) : c \in Land}, {DrawThing("tree", c[1] * 40 - 20, c[2] * 40 - 22, 3) : c \in CellsWith(Map, {"t"})}, {DrawRectangleRec(CellRec(c, 40), <<255, 240, 140, 90>>) : c \in DOMAIN can}, IF over \in DOMAIN can THEN DrawTextCentered(can[over], over[1] * 40 - 20, over[2] * 40 - 32, 20, BLACK) ELSE <<>>, Smooth("me", 200, DrawHero(me[1] * 40 - 20, me[2] * 40 - 2, 1, "stand"))>>
====
