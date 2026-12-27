---- MODULE SixSidesAreBetterThanFour ----
EXTENDS Kit

Window == [title |-> "Six sides are better than four", width |-> 640, height |-> 360, tps |-> 20]
Ways == {<<1, 0>>, <<-1, 0>>, <<0, 1>>, <<0, -1>>, <<1, -1>>, <<-1, 1>>}
Board == {<<q, r>> \in (-4..4) \X (-3..3) : Abs(q + r) <= 4}
Far(a, b) == (Abs(a[1] - b[1]) + Abs(a[2] - b[2]) + Abs((a[1] + a[2]) - (b[1] + b[2]))) \div 2
Spot(c) == <<320 + 52 * c[1] + 26 * c[2], 194 + 45 * c[2]>>
VARIABLES me, over
Init == me = <<0, 0>> /\ over = <<1, 0>>
Next == \E taps \in KeysPressed({"mouse_left"}), m \in MousePosition(640, 360) :
    LET c == CHOOSE c \in Board : \A d \in Board : Distance(Spot(c), m) <= Distance(Spot(d), m) IN over' = c /\ me' = IF "mouse_left" \in taps /\ Far(me, c) <= 2 THEN c ELSE me
Draw == <<Room, {DrawPoly(Spot(c), 6, 28, 30, IF c = over THEN GOLD ELSE IF Far(me, c) <= 2 THEN LIME ELSE <<90, 96, 150>>) : c \in Board}, DrawTextCentered(Far(me, over), Spot(over)[1], Spot(over)[2] - 10, 20, BLACK), Smooth("me", 150, DrawHero(Spot(me)[1], Spot(me)[2] + 14, 1, "stand")), Say("two steps at a time")>>
====
