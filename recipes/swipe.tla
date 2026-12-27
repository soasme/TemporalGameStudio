---- MODULE Swipe ----
EXTENDS Kit

Window == [title |-> "Swipe", width |-> 640, height |-> 360, tps |-> 20]
VARIABLES at, color
Colors == <<RED, GOLD, LIME, SKYBLUE, VIOLET>>
Init == at = <<8, 5>> /\ color = 1
Next == \E taps \in KeysPressed(DOMAIN Toward \cup {"space"}) :
    /\ color' = (IF "space" \in taps THEN (color % 5) + 1 ELSE color)
    /\ at' = <<Wrap(at[1] + Axis(taps, "left", "right"), 1, 17), Wrap(at[2] + Axis(taps, "up", "down"), 2, 10)>>
Draw == <<Room, Smooth("me", 80, DrawRectangleRounded(CellRec(at, 40), 40, 6, Colors[color])), Say("swipe, or use the arrows. tap, or press space")>>
====
