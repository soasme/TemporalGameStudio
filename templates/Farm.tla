-------------------------------- MODULE Farm --------------------------------
(* Farm for one year: plant, water, harvest and sell, and be rich by the end of winter. *)
EXTENDS Studio

CONSTANTS Plots,     \* how many plots there are
          Days,      \* days in a season
          Goal       \* the money that a good year ends with
VARIABLES crop,      \* for each plot: 0 is bare, 1 a seed, and Ripe is ready to pick
          wet,       \* the plots watered today
          at,        \* the plot that you stand at
          basket,    \* what you have picked and not sold
          money, day, season     \* the seasons go 1 to 4, and 5 is the year's end
vars == <<crop, wet, at, basket, money, day, season>>

Ripe   == 3          \* a seed needs two days of water
Cost   == 1          \* a seed costs this
Sells  == <<2, 3, 4, 2>>     \* what a crop fetches in spring, summer, autumn and winter
Names  == <<"spring", "summer", "autumn", "winter">>
Px     == 90
Window == [title |-> "Farm", width |-> 640, height |-> 360, tps |-> 20]
Over   == season = 5
Won    == Over /\ money >= Goal

Init == crop = [p \in 1..Plots |-> 0] /\ wet = {} /\ at = 1 /\ basket = 0 /\ money = 2 * Cost /\ day = 1 /\ season = 1

\* One press does one thing at the plot that you stand at.
Work ==
    \/ /\ crop[at] = 0 /\ season < 4 /\ money >= Cost          \* sow
       /\ crop' = [crop EXCEPT ![at] = 1] /\ money' = money - Cost
       /\ UNCHANGED <<wet, at, basket, day, season>>
    \/ /\ crop[at] \in 1..Ripe-1 /\ at \notin wet              \* water
       /\ wet' = wet \cup {at}
       /\ UNCHANGED <<crop, at, basket, money, day, season>>
    \/ /\ crop[at] = Ripe                                      \* pick
       /\ crop' = [crop EXCEPT ![at] = 0] /\ basket' = basket + 1
       /\ UNCHANGED <<wet, at, money, day, season>>
Sell == /\ basket > 0 /\ money' = money + basket * Sells[season] /\ basket' = 0
        /\ UNCHANGED <<crop, wet, at, day, season>>
\* With nothing at all, you can find a coin. So nobody is stuck for good.
Scrounge == /\ money < Cost /\ basket = 0 /\ money' = money + Cost
            /\ UNCHANGED <<crop, wet, at, basket, day, season>>
\* At night the watered crops grow. With a new season, whatever is in the ground dies.
Sleep ==
    /\ day' = IF day = Days THEN 1 ELSE day + 1
    /\ season' = IF day = Days THEN season + 1 ELSE season
    /\ crop' = [p \in 1..Plots |-> IF day = Days THEN 0 ELSE IF p \in wet /\ crop[p] \in 1..Ripe-1 THEN crop[p] + 1 ELSE crop[p]]
    /\ wet' = {}
    /\ UNCHANGED <<at, basket, money>>
Again == /\ crop' = [p \in 1..Plots |-> 0] /\ wet' = {} /\ at' = 1 /\ basket' = 0 /\ money' = 2 * Cost /\ day' = 1 /\ season' = 1

Next ==
    \E taps \in KeysPressed({"left", "right", "space", "s", "f", "enter"}) :
        IF Over THEN "space" \in taps /\ Again
        ELSE \E k \in taps :
            \/ k = "left" /\ at' = Max(1, at - 1) /\ UNCHANGED <<crop, wet, basket, money, day, season>>
            \/ k = "right" /\ at' = Min(Plots, at + 1) /\ UNCHANGED <<crop, wet, basket, money, day, season>>
            \/ k = "space" /\ Work
            \/ k = "s" /\ Sell
            \/ k = "f" /\ Scrounge
            \/ k = "enter" /\ Sleep

X0 == (640 - Plots * Px) \div 2
Sky == <<<<150, 220, 120>>, <<120, 200, 240>>, <<230, 170, 90>>, <<190, 200, 220>>>>
Fruit == <<GREEN, ORANGE, RED, WHITE>>
Draw == <<
    ClearBackground(IF Over THEN DARKGRAY ELSE Sky[season]),
    [p \in 1..Plots |-> << DrawRectangle(X0 + (p - 1) * Px + 4, 150, Px - 8, 100, BROWN),
                           IF crop[p] = 0 THEN <<>> ELSE DrawCircle(X0 + (p - 1) * Px + Px \div 2, 215 - 12 * crop[p], 6 + 6 * crop[p], IF Over THEN GRAY ELSE Fruit[season]),
                           IF p \in wet THEN DrawCircle(X0 + (p - 1) * Px + Px \div 2, 165, 5, BLUE) ELSE <<>> >>],
    Smooth("at", 80, DrawRectangleLinesEx(Rectangle(X0 + (at - 1) * Px + 2, 148, Px - 4, 104), 3, YELLOW)),
    DrawText(IF Over THEN (IF Won THEN "a fine year! space: another" ELSE "a poor year. space: another") ELSE <<Names[season], "day", day>>, 20, 20, 30, BLACK),
    DrawText(<<"money", money, "  basket", basket, "  goal", Goal>>, 20, 290, 20, BLACK),
    DrawText("arrows, space: sow, water, pick   s: sell   enter: sleep   f: scrounge", 20, 325, 10, BLACK)
  >>
Sound   == IF money' > money THEN PlayTone(880, 80) ELSE IF basket' > basket THEN PlayTone(520, 60) ELSE IF wet' # wet THEN PlayToneEx("noise", 900, 400, 80, 30) ELSE <<>>
Effects == IF money' > money THEN Burst(<<320, 290>>, 10, GOLD, 120, 400) ELSE <<>>

NoDebts     == money >= 0
CropsInSeason == \A p \in 1..Plots : crop[p] \in 0..Ripe /\ ((season = 4 \/ Over) => crop[p] = 0)
=============================================================================
