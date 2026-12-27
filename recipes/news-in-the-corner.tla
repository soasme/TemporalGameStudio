---- MODULE NewsInTheCorner ----
EXTENDS Kit

Texts == <<"You found a key", "Saved", "The bridge is open", "It begins to rain", "Somebody is watching you">>
VARIABLES news, n
Init == news = <<>> /\ n = 0
Next == \E taps \in KeysPressed({"space"}) :
    LET old == SelectSeq([i \in DOMAIN news |-> [news[i] EXCEPT !.t = IF i <= 3 THEN @ + 1 ELSE @]], LAMBDA a : a.t < 150)
    IN  IF "space" \in taps /\ Len(old) < 8 THEN news' = Append(old, [id |-> n, say |-> Texts[1 + (n % 5)], t |-> 0]) /\ n' = (n + 1) % 1000 ELSE news' = old /\ UNCHANGED n
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(120, 300, 1, "stand"), [i \in 1..Min(3, Len(news)) |-> LET a == news[i]  x == IF a.t < 12 THEN EaseOut(640, 330, a.t, 12) ELSE IF a.t > 135 THEN EaseIn(330, 640, a.t - 135, 15) ELSE 330 IN Smooth(<<"news", a.id>>, 120, <<DrawRectangleRounded(Rectangle(x, 4 + 46 * i, 300, 38), 30, 6, <<28, 30, 52, 230>>), DrawText(a.say, x + 16, 13 + 46 * i, 20, WHITE)>>)], Say("space sends one")>>
Window == [title |-> "News in the corner", width |-> 640, height |-> 360, tps |-> 60]
====
