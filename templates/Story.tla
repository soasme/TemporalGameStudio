------------------------------- MODULE Story --------------------------------
(* A story that you choose your way through. Write more pages: the checker *)
(* says whether each can be reached, and whether each leads to an end.     *)
EXTENDS Studio

\* Each page: what it says, and up to three choices: the words, the page they lead to, and what is needed or got.
Pages == [
    gate    |-> [text |-> <<"The garden gate is locked.", "Something shines in the well.">>,
                 ways |-> <<[say |-> "Climb down the well", to |-> "well", needs |-> "", gives |-> ""],
                            [say |-> "Unlock the gate", to |-> "garden", needs |-> "key", gives |-> ""],
                            [say |-> "Go home", to |-> "home", needs |-> "", gives |-> ""]>>],
    well    |-> [text |-> <<"It is dark, and your feet are wet.", "There is a key, and a frog on it.">>,
                 ways |-> <<[say |-> "Ask the frog for the key", to |-> "gate", needs |-> "", gives |-> "key"],
                            [say |-> "Climb out again", to |-> "gate", needs |-> "", gives |-> ""]>>],
    garden  |-> [text |-> <<"Every tree is in flower.", "You stay until it is evening.", "THE END">>, ways |-> <<>>],
    home    |-> [text |-> <<"You never find out what was behind it.", "THE END">>, ways |-> <<>>] ]

VARIABLES page, bag, choice
vars == <<page, bag, choice>>

Window == [title |-> "Story", width |-> 640, height |-> 360, tps |-> 30]
Ways   == Pages[page].ways
Ended  == Ways = <<>>
Open(w) == w.needs = "" \/ w.needs \in bag
Init   == page = "gate" /\ bag = {} /\ choice = 1

Next ==
    \E taps \in KeysPressed({"up", "down", "space"}) :
        IF Ended THEN "space" \in taps /\ page' = "gate" /\ bag' = {} /\ choice' = 1
        ELSE IF "space" \in taps
        THEN LET w == Ways[choice]
             IN  Open(w) /\ page' = w.to /\ choice' = 1 /\ bag' = bag \cup (IF w.gives = "" THEN {} ELSE {w.gives})
        ELSE /\ choice' = Wrap(choice + (IF "down" \in taps THEN 1 ELSE 0) - (IF "up" \in taps THEN 1 ELSE 0), 1, Len(Ways) + 1)
             /\ UNCHANGED <<page, bag>>

Draw == <<
    ClearBackground(<<40, 32, 50>>),
    [i \in DOMAIN Pages[page].text |-> DrawText(Pages[page].text[i], 40, 20 + 32 * i, 20, RAYWHITE)],
    IF Ended THEN DrawText("space: from the beginning", 60, 300, 20, GRAY)
    ELSE << Smooth("hand", 80, DrawTriangle(<<40, 172 + 32 * choice>>, <<40, 188 + 32 * choice>>, <<52, 180 + 32 * choice>>, GOLD)),
            [i \in DOMAIN Ways |-> DrawText(Ways[i].say, 60, 170 + 32 * i, 20, IF ~Open(Ways[i]) THEN DARKGRAY ELSE IF i = choice THEN GOLD ELSE LIGHTGRAY)] >>,
    {DrawText("you have a " \o x, 440, 330, 20, GOLD) : x \in bag}
  >>
Sound   == IF page' # page THEN PlayToneEx("triangle", 300, 500, 150, 80) ELSE IF choice' # choice THEN PlayTone(400, 30) ELSE <<>>
Effects == IF page' # page THEN Flash(<<40, 32, 50>>, 400) ELSE <<>>

\* Every way leads to a page that there is.
NoLooseEnds == \A p \in DOMAIN Pages : \A i \in DOMAIN Pages[p].ways : Pages[p].ways[i].to \in DOMAIN Pages
ThereIsAChoice == ~Ended => choice \in DOMAIN Ways
=============================================================================
