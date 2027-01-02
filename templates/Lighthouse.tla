----------------------------- MODULE Lighthouse -----------------------------
(* A night in a lighthouse: the hours run out, and what you take shuts doors. *)
EXTENDS Studio

CONSTANT Dawn        \* the hour when the night is over
VARIABLES page, bag, hour, choice
vars == <<page, bag, hour, choice>>

Window == [title |-> "Lighthouse", width |-> 640, height |-> 360, tps |-> 30]

\* A way: the words, the page it leads to, the hours it takes, what it needs, what it uses up, what it gives, and what shuts it.
Way(say, to, cost, needs, takes, gives, unless) ==
    [say |-> say, to |-> to, cost |-> cost, needs |-> needs, takes |-> takes, gives |-> gives, unless |-> unless]
Go(say, to) == Way(say, to, 1, {}, {}, {}, {})

Pages == [
    stair    |-> [text |-> <<"You keep Skerry Light. The storm has put the lamp out,", "and a ship is feeling its way toward the rocks.">>,
                  ways |-> <<Go("Climb to the lamp room", "lamproom"), Go("Go down to the store", "store"), Go("Go out to the jetty", "jetty"),
                             Way("Sit by the stove until it is over", "asleep", 0, {}, {}, {}, {})>>],
    store    |-> [text |-> <<"Tins, rope, the smell of paraffin.", "You can carry the oil or the flare gun up the stair, not both.">>,
                  ways |-> <<Way("Take the can of oil", "store", 0, {}, {}, {"oil", "chose"}, {"chose"}),
                             Way("Take the flare gun", "store", 0, {}, {}, {"flare", "chose"}, {"chose"}),
                             Way("Take the coil of rope", "store", 0, {}, {}, {"rope"}, {"rope"}),
                             Go("Go back up the stair", "stair")>>],
    lamproom |-> [text |-> <<"The lamp room. The great lens is cold and black.", "It wants oil, and a flame.">>,
                  ways |-> <<Way("Fill the lamp with oil", "lamproom", 1, {"oil"}, {"oil"}, {"full"}, {"full"}),
                             Way("Light the lamp", "lit", 1, {"full", "match"}, {"match"}, {}, {}),
                             Way("Fire the flare gun from the gallery", "flare", 1, {"flare"}, {"flare"}, {}, {}),
                             Go("Go down the stair", "stair")>>],
    jetty    |-> [text |-> <<"The jetty, white with spray. A boat strains at its rope.", "The boathouse door bangs in the wind.">>,
                  ways |-> <<Way("Search the boathouse", "jetty", 1, {}, {}, {"match"}, {"match"}),
                             Way("Row out to the ship, with the rope", "rowed", 2, {"rope"}, {"rope"}, {}, {}),
                             Go("Go back to the stair", "stair")>>],
    lit      |-> [text |-> <<"The lamp catches. The beam swings out over the water,", "and the Marigold turns away from the rocks.", "THE END">>, ways |-> <<>>],
    flare    |-> [text |-> <<"The flare bursts red. The Marigold turns,", "but the harbour never hears that the light went out.", "THE END">>, ways |-> <<>>],
    rowed    |-> [text |-> <<"You throw the rope, and the crew haul you both round.", "The boat is lost. The Marigold is not.", "THE END">>, ways |-> <<>>],
    asleep   |-> [text |-> <<"You wake to a quiet sea, and a wreck on the rocks.", "THE END">>, ways |-> <<>>],
    late     |-> [text |-> <<"Grey light comes up, too late.", "The Marigold lies broken on the rocks.", "THE END">>, ways |-> <<>>] ]

Things  == <<"oil", "flare", "rope", "match", "full">>      \* shown at the bottom, when you have them
Ways    == Pages[page].ways
Ended   == Ways = <<>>
Open(w) == w.needs \subseteq bag /\ w.unless \cap bag = {}
Init    == page = "stair" /\ bag = {} /\ hour = 0 /\ choice = 1
Begin   == page' = "stair" /\ bag' = {} /\ hour' = 0 /\ choice' = 1

\* A way takes its hours. When they are used up it is dawn, whatever the way led to.
Landing(w, h) == IF h >= Dawn THEN "late" ELSE w.to
Next ==
    \E taps \in KeysPressed({"up", "down", "space"}) :
        IF Ended THEN "space" \in taps /\ Begin
        ELSE IF "space" \in taps
        THEN LET w == Ways[choice]  h == Min(Dawn, hour + w.cost)
             IN  /\ Open(w)
                 /\ page' = Landing(w, h)
                 /\ bag' = (bag \ w.takes) \cup w.gives
                 /\ hour' = h /\ choice' = 1
        ELSE /\ choice' = Wrap(choice + (IF "down" \in taps THEN 1 ELSE 0) - (IF "up" \in taps THEN 1 ELSE 0), 1, Len(Ways) + 1)
             /\ UNCHANGED <<page, bag, hour>>

Mix(a, b, f) == [i \in 1..3 |-> a[i] + (((b[i] - a[i]) * f) \div 100)]
Draw == <<
    ClearBackground(Mix(<<16, 22, 44>>, <<110, 120, 140>>, (hour * 100) \div Dawn)),
    IF page = "lit" THEN DrawTriangle(<<600, 150>>, <<640, 60>>, <<640, 240>>, <<255, 230, 140, 120>>) ELSE <<>>,
    [i \in DOMAIN Pages[page].text |-> DrawText(Pages[page].text[i], 40, 20 + 32 * i, 20, RAYWHITE)],
    IF Ended THEN DrawText("space: from the beginning", 60, 300, 20, GRAY)
    ELSE << Smooth("hand", 80, DrawTriangle(<<40, 172 + 32 * choice>>, <<40, 188 + 32 * choice>>, <<52, 180 + 32 * choice>>, GOLD)),
            [i \in DOMAIN Ways |-> DrawText(Ways[i].say, 60, 170 + 32 * i, 20, IF ~Open(Ways[i]) THEN DARKGRAY ELSE IF i = choice THEN GOLD ELSE LIGHTGRAY)] >>,
    [i \in 1..Dawn |-> DrawCircle(24 + 20 * i, 340, 6, IF i > hour THEN GOLD ELSE DARKGRAY)],
    [i \in DOMAIN Things |-> IF Things[i] \in bag THEN DrawText(Things[i], 290 + 62 * (i - 1), 330, 20, GOLD) ELSE <<>>]
  >>
Sound   == IF page' # page THEN PlayToneEx("triangle", 300, 500, 150, 80) ELSE IF bag' # bag THEN PlayTone(700, 60) ELSE IF choice' # choice THEN PlayTone(400, 30) ELSE <<>>
Effects == IF page' = "late" /\ page # "late" THEN Flash(<<200, 200, 220>>, 500) ELSE <<>>

AllWays == UNION {{Pages[p].ways[i] : i \in DOMAIN Pages[p].ways} : p \in DOMAIN Pages}
\* Every way leads to a page that there is, and what a way needs is given by some other.
NoLooseEnds   == \A w \in AllWays : w.to \in DOMAIN Pages
NeedsAreGiven == \A w \in AllWays : w.needs \subseteq UNION {v.gives : v \in AllWays}
ThereIsAChoice == ~Ended => choice \in DOMAIN Ways
InTime == hour <= Dawn
=============================================================================
