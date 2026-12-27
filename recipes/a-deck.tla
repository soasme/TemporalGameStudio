---- MODULE ADeck ----
EXTENDS Kit

Window == [title |-> "A deck", width |-> 640, height |-> 360, tps |-> 20]
All == 1..10
VARIABLES deck, hand, heap
Init == deck = All /\ hand = <<>> /\ heap = {}
Next == \E taps \in KeysPressed({"space", "x"}) :
    IF "x" \in taps /\ hand # <<>> THEN heap' = heap \cup {hand[1]} /\ hand' = Tail(hand) /\ UNCHANGED deck
    ELSE IF "space" \in taps /\ Len(hand) < 5
         THEN LET from == IF deck = {} THEN heap ELSE deck IN from # {} /\ \E c \in from : deck' = from \ {c} /\ hand' = Append(hand, c) /\ heap' = IF deck = {} THEN {} ELSE heap
         ELSE UNCHANGED <<deck, hand, heap>>
Card(x, y, c) == <<DrawRectangleRounded(Rectangle(x, y, 70, 100), 16, 6, RAYWHITE), DrawText(c, x + 10, y + 8, 30, IF c % 2 = 0 THEN RED ELSE BLACK)>>
Draw == <<ClearBackground(DARKGREEN), [i \in 1..Cardinality(deck) |-> DrawRectangleRounded(Rectangle(40 + 2 * i, 60 - i, 70, 100), 16, 6, IF i % 2 = 0 THEN MAROON ELSE RED)], [i \in 1..Cardinality(heap) |-> DrawRectangleRounded(Rectangle(520 + 2 * i, 60 - i, 70, 100), 16, 6, LIGHTGRAY)], [i \in DOMAIN hand |-> Smooth(<<"card", hand[i]>>, 200, Card(110 + 85 * (i - 1), 220, hand[i]))], Say("space draws, x throws away")>>
AlwaysTen == Cardinality(deck) + Len(hand) + Cardinality(heap) = 10
====
