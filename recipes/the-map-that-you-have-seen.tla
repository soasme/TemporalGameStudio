---- MODULE TheMapThatYouHaveSeen ----
EXTENDS Kit

Window == [title |-> "The map that you have seen", width |-> 640, height |-> 360, tps |-> 10]
VARIABLES me, seen
Near(c) == {d \in Cells(16, 9) : Distance(c, d) <= 2}
Init == me = <<3, 5>> /\ seen = Near(<<3, 5>>)
Next == \E keys \in KeysDown(DOMAIN Toward) :
    LET to == <<Clamp(me[1] + Axis(keys, "left", "right"), 1, 16), Clamp(me[2] + Axis(keys, "up", "down"), 1, 9)>> IN me' = to /\ seen' = seen \cup Near(to)
What(c) == LET n == Scatter(c[1] * 17 + c[2] * 5) IN IF n < 12 THEN "tree" ELSE IF n < 16 THEN "chest" ELSE IF n < 24 THEN "bush" ELSE ""
Draw == <<ClearBackground(<<18, 18, 34>>), {LET now == c \in Near(me) IN <<DrawRectangleRec(CellRec(c, 40), IF now THEN <<112, 176, 120>> ELSE <<58, 84, 82>>), IF What(c) = "" THEN <<>> ELSE IF now THEN DrawThing(What(c), c[1] * 40 - 20, c[2] * 40 - 20, 3) ELSE DrawShape(What(c), c[1] * 40 - 20, c[2] * 40 - 20, 3, <<40, 62, 62>>)>> : c \in seen}, Smooth("me", 100, DrawHero(me[1] * 40 - 20, me[2] * 40 - 2, 1, "stand"))>>
AlwaysSeesItself == me \in seen
====
