------------------------------- MODULE Masks --------------------------------
(* Find the trickster at a masked ball by naming a mask at each vote.     *)
EXTENDS Studio, Kit

CONSTANT N           \* how many sit at the table, you are 1
VARIABLES role,      \* who is what: "trickster", "seer", "jester" or "guest"
          alive,     \* who is still at the table
          phase,     \* "night", "vote" or "reveal"
          muted,     \* the guest whose vote token the trickster took, or 0
          known,     \* the seats whose role you have seen
          votes,     \* who each seat named, or 0
          out,       \* who went last, or 0
          winner     \* "" while it goes on, then "guests", "trickster" or "jester"
vars == <<role, alive, phase, muted, known, votes, out, winner>>

Players == 1..N
Cast    == SubSeq(<<"trickster", "seer", "jester", "guest", "guest">>, 1, N)
Names   == <<"Moth", "Crow", "Lily", "Heron", "Fern">>
Tints   == <<ORANGE, SKYBLUE, PINK, LIME, VIOLET>>
Keys    == {"2", "3", "4", "5", "space"}
Window  == [title |-> "Masks", width |-> 640, height |-> 360, tps |-> 20]

\* Every way to hand out the roles, as dice
Hands   == {[p \in Players |-> Cast[f[p]]] : f \in {f \in [Players -> Players] : \A p, q \in Players : p # q => f[p] # f[q]}}
NoVotes == [p \in Players |-> 0]
Trick   == CHOOSE p \in Players : role[p] = "trickster"
Side(p) == IF role[p] = "trickster" THEN "trickster" ELSE IF role[p] = "jester" THEN "jester" ELSE "guests"
Over    == winner # ""
Won     == Over /\ winner = Side(1)
Acts    == 1 \in alive /\ role[1] \in {"trickster", "seer"}
Num(k)  == CHOOSE p \in 2..5 : ToString(p) = k
Pick(taps) == {Num(k) : k \in taps \cap {"2", "3", "4", "5"}} \cap (alive \ {1})

Init == \E r \in Hands : role = r /\ alive = Players /\ phase = "night" /\ muted = 0 /\ known = {1} /\ votes = NoVotes /\ out = 0 /\ winner = ""
Deal == \E r \in Hands : role' = r /\ alive' = Players /\ phase' = "night" /\ muted' = 0 /\ known' = {1} /\ votes' = NoVotes /\ out' = 0 /\ winner' = ""

\* The trickster takes a token, and the seer looks at a mask. The others are dice.
Whisper(taps) ==
    /\ phase' = "vote"
    /\ UNCHANGED <<role, alive, votes, out, winner>>
    /\ IF Acts THEN \E t \in Pick(taps) :
           \E m \in alive \ {Trick} :
               /\ muted' = IF role[1] = "trickster" THEN t ELSE m
               /\ known' = IF role[1] = "seer" THEN known \cup {t} ELSE known
       ELSE "space" \in taps /\ (\E m \in alive \ {Trick} : muted' = m) /\ UNCHANGED known

\* Who has won once e goes. The trickster wins when two are left.
Verdict(e) ==
    IF role[e] = "trickster" THEN "guests"
    ELSE IF role[e] = "jester" THEN "jester"
    ELSE IF Cardinality(alive) <= 3 THEN "trickster" ELSE ""

\* Everybody with a token names a mask. Most names goes, and ties are dice.
Vote(taps) ==
    LET voters == alive \ {1, muted}
        mine   == 1 \in alive /\ muted # 1
    IN  \E b \in {b \in [voters -> alive] : \A p \in voters : b[p] # p} :
        \E t \in IF mine THEN Pick(taps) ELSE IF "space" \in taps THEN {0} ELSE {} :
            LET c     == [p \in Players |-> IF p = 1 THEN t ELSE IF p \in voters THEN b[p] ELSE 0]
                n(q)  == Cardinality({p \in Players : c[p] = q})
                top   == CHOOSE m \in {n(q) : q \in alive} : \A q \in alive : n(q) <= m
            IN  \E e \in {q \in alive : n(q) = top} :
                /\ votes' = c /\ out' = e /\ alive' = alive \ {e} /\ phase' = "reveal"
                /\ winner' = Verdict(e)
                /\ UNCHANGED <<role, muted, known>>

Next ==
    \E taps \in KeysPressed(Keys) :
        IF phase = "reveal" THEN "space" \in taps /\ (IF Over THEN Deal
                                 ELSE phase' = "night" /\ muted' = 0 /\ votes' = NoVotes /\ out' = 0 /\ UNCHANGED <<role, alive, known, winner>>)
        ELSE IF phase = "night" THEN Whisper(taps) ELSE Vote(taps)

Seat(p)  == Polar(<<320, 140>>, (90 + ((p - 1) * 360) \div N) % 360, 105)
Shown(p) == Over \/ p \in known \/ p \notin alive
Guest(p) ==
    LET s == Seat(p)  x == s[1]  y == s[2]
    IN  << DrawCircle(x, y, 27, IF p \in alive THEN BEIGE ELSE DARKGRAY),
           DrawRectangle(x - 27, y - 11, 54, 15, IF p \in alive THEN Tints[p] ELSE GRAY),
           DrawCircle(x - 11, y - 4, 4, BLACK), DrawCircle(x + 11, y - 4, 4, BLACK),
           DrawTextCentered(Names[p] \o IF p = 1 THEN " (you)" ELSE "", x, y + 32, 20, WHITE),
           DrawTextCentered(IF Shown(p) THEN role[p] ELSE "?", x, y + 54, 20, IF Shown(p) THEN GOLD ELSE GRAY),
           IF p = muted /\ phase # "night" THEN DrawTextCentered("no token", x, y - 52, 20, RED) ELSE <<>> >>
Prompt ==
    IF phase = "reveal" THEN
        IF Over THEN IF Won THEN "Your side wins. Space: a new party." ELSE "Your side loses. Space: a new party."
        ELSE Names[out] \o " goes. Space: the next night."
    ELSE IF ~(1 \in alive) THEN "You are out. Space."
    ELSE IF phase = "night" THEN
        IF role[1] = "trickster" THEN "Night. A number takes that guest's token."
        ELSE IF role[1] = "seer" THEN "Night. A number shows you that mask."
        ELSE "Night. You sleep. Space."
    ELSE IF muted = 1 THEN "Your token is gone. Space." ELSE "Vote. A number names that guest."
Draw == <<
    ClearBackground(<<38, 26, 48>>),
    DrawCircle(320, 140, 70, <<70, 48, 60>>),
    {DrawLineEx(Seat(p), Seat(votes[p]), 2, Tints[p]) : p \in {p \in Players : votes[p] # 0}},
    {Guest(p) : p \in Players},
    DrawTextCentered(Prompt, 320, 330, 20, RAYWHITE)
  >>
Sound   == IF ~Over /\ Over' THEN PlayToneEx("triangle", 300, 600, 300, 70) ELSE IF out' # out /\ out' # 0 THEN PlayTone(200, 150)
           ELSE IF known' # known THEN PlayTone(700, 60) ELSE <<>>
Effects == IF out' # out /\ out' # 0 THEN Shake(4, 200) ELSE <<>>

Count(q) == Cardinality({p \in Players : votes[p] = q})
OneTrickster == Cardinality({p \in Players : role[p] = "trickster"}) = 1
Enough       == Cardinality(alive) >= 2
MostGoes     == phase = "reveal" => \A q \in alive : Count(q) <= Count(out)
=============================================================================
