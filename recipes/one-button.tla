---- MODULE OneButton ----
EXTENDS Kit

Every == 45    \* ticks for each choice
VARIABLES t, at
Way == <<"right", "down", "left", "up">>
Init == t = 0 /\ at = <<5, 5>>
Next == \E taps \in KeysPressed({"space"}) :
    LET k == Way[1 + (t \div Every)] IN IF "space" \in taps THEN t' = 0 /\ at' = <<Clamp(at[1] + Toward[k][1], 1, 16), Clamp(at[2] + Toward[k][2], 2, 9)>> ELSE t' = (t + 1) % (4 * Every) /\ UNCHANGED at
Draw == LET k == Way[1 + (t \div Every)]  p == <<at[1] * 40 - 20, at[2] * 40 - 20>> IN <<Field, DrawThing("gem", 580, 100, 4), DrawCircleV(<<p[1] + 40 * Toward[k][1], p[2] + 40 * Toward[k][2]>>, 14, GOLD), Smooth("me", 120, DrawHero(p[1], p[2] + 18, 1, "stand")), Say("space goes where the light is")>>
Window == [title |-> "One button", width |-> 640, height |-> 360, tps |-> 60]
====
