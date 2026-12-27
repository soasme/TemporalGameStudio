------------------------------- MODULE Cards --------------------------------
(* Is the next card higher or lower? The cards that are gone do not return.*)
EXTENDS Studio

CONSTANT Ranks
VARIABLES deck,     \* the cards still in it: <<rank, suit>>
          shown,    \* those on the table, in order
          state     \* "guess", "won" or "lost"
vars == <<deck, shown, state>>

Suits  == {"hearts", "spades"}
Cards  == (1..Ranks) \X Suits
Need   == 6         \* cards in a row
Last   == shown[Len(shown)]
Won    == state = "won"
Window == [title |-> "Cards", width |-> 640, height |-> 300, tps |-> 30]

Deal == \E c \in Cards : shown' = <<c>> /\ deck' = Cards \ {c} /\ state' = "guess"
Init == \E c \in Cards : shown = <<c>> /\ deck = Cards \ {c} /\ state = "guess"

\* The dice draw the card. A card of the same rank is a win for either guess.
Guess(up) ==
    \E c \in deck :
        LET right == IF up THEN c[1] >= Last[1] ELSE c[1] <= Last[1]
        IN  /\ shown' = Append(shown, c)
            /\ deck' = deck \ {c}
            /\ state' = IF ~right THEN "lost" ELSE IF Len(shown) + 1 = Need THEN "won" ELSE "guess"

Next ==
    \E taps \in KeysPressed({"up", "down", "space"}) :
        IF state # "guess" THEN "space" \in taps /\ Deal
        ELSE ("up" \in taps /\ Guess(TRUE)) \/ ("down" \in taps /\ Guess(FALSE))

Name(r) == IF r = 1 THEN "A" ELSE IF r = 11 THEN "J" ELSE IF r = 12 THEN "Q" ELSE IF r = 13 THEN "K" ELSE ToString(r)
Card(c, i) ==
    LET x == 20 + (i - 1) * 102  ink == IF c[2] = "hearts" THEN RED ELSE BLACK
    IN  << DrawRectangleRounded(Rectangle(x, 70, 90, 130), 15, 6, WHITE),
           DrawText(Name(c[1]), x + 10, 80, 30, ink),
           IF c[2] = "hearts" THEN << DrawCircle(x + 38, 150, 9, ink), DrawCircle(x + 52, 150, 9, ink),
                                      DrawTriangle(<<x + 29, 153>>, <<x + 45, 174>>, <<x + 61, 153>>, ink) >>
           ELSE << DrawCircle(x + 38, 160, 9, ink), DrawCircle(x + 52, 160, 9, ink),
                   DrawTriangle(<<x + 29, 157>>, <<x + 45, 136>>, <<x + 61, 157>>, ink), DrawRectangle(x + 43, 162, 4, 14, ink) >> >>
Draw == <<
    ClearBackground(DARKGREEN),
    [i \in 1..Need |-> DrawRectangleRoundedLines(Rectangle(20 + (i - 1) * 102, 70, 90, 130), 15, 6, LIME)],
    [i \in DOMAIN shown |-> Card(shown[i], i)],
    DrawTextCentered(IF Won THEN "six in a row! space to deal" ELSE IF state = "lost" THEN "no. space to deal"
                     ELSE "up: higher   down: lower", 320, 240, 20, RAYWHITE)
  >>
Sound == IF state' = "lost" THEN PlayToneEx("square", 200, 90, 250, 70) ELSE PlayTone(300 + 60 * Len(shown'), 80)

NoneTwice == deck \cap Range(shown) = {} /\ Cardinality(Range(shown)) = Len(shown)
NoneLost  == deck \cup Range(shown) = Cards
=============================================================================
