---- MODULE LettersThatComeOneByOne ----
EXTENDS Kit

Text == "The bridge is out. You will have to go through the old mine..."
VARIABLES n, wait
Init == n = 0 /\ wait = 0
Next == \E taps \in KeysPressed({"space"}) :
    IF "space" \in taps THEN n' = (IF n < Len(Text) THEN Len(Text) ELSE 0) /\ wait' = 0
    ELSE IF wait > 0 THEN wait' = wait - 1 /\ UNCHANGED n
    ELSE n' = Min(n + 1, Len(Text)) /\ wait' = IF n < Len(Text) /\ SubSeq(Text, n + 1, n + 1) = "." THEN 20 ELSE 2
Draw == <<Night, DrawHero(70, 262, 1, IF wait = 1 THEN "jump" ELSE "stand"), DrawRectangleRounded(Rectangle(20, 266, 600, 80), 20, 6, WHITE), DrawText(SubSeq(Text, 1, Min(n, 38)), 40, 280, 20, BLACK), DrawText(SubSeq(Text, 39, n), 40, 308, 20, BLACK), Say("space shows all of it")>>
Sound == IF n' = n + 1 /\ n' % 2 = 0 THEN PlayToneEx("square", 300 + 2 * Scatter(n), 300, 30, 15) ELSE <<>>
Window == [title |-> "Letters that come one by one", width |-> 640, height |-> 360, tps |-> 60]
====
