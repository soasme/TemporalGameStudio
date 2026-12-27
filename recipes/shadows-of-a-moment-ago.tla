---- MODULE ShadowsOfAMomentAgo ----
EXTENDS Kit

VARIABLES x, past
Init == x = 100 /\ past = <<>>
Next == \E keys \in KeysDown({"left", "right", "x"}) :
    LET to == Wrap(x + Axis(keys, "left", "right") * (IF "x" \in keys THEN 11 ELSE 4), 0, 640)
    IN  x' = to /\ past' = IF Len(past) > 12 THEN Append(Tail(past), <<x, Abs(to - x) > 8>>) ELSE Append(past, <<x, Abs(to - x) > 8>>)
Draw == <<Night, DrawSolids({Rectangle(0, 300, 640, 60)}), [i \in DOMAIN past |-> IF i % 3 = 0 /\ past[i][2] THEN DrawHeroShape(past[i][1], 300, 1, "run1", <<120, 220, 255, 12 * i>>) ELSE <<>>], DrawHero(x, 300, 1, IF (x \div 16) % 2 = 0 THEN "run1" ELSE "run2"), Say("run, and hold x to run fast")>>
Window == [title |-> "Shadows of a moment ago", width |-> 640, height |-> 360, tps |-> 60]
====
