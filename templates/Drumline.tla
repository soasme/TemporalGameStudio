----------------------------- MODULE Drumline -------------------------------
(* Drums fall down four lanes. Press the lane's key as one reaches its ring. *)
EXTENDS Studio

CONSTANTS Lanes,     \* how many lanes
          Song,      \* a beat at a time: the lane it falls in, or 0 for a rest
          Gap        \* ticks from one beat to the next
VARIABLES clock, gone,    \* gone: the beats that were hit or missed
          score, combo, said,
          perfects, goods, misses
vars == <<clock, gone, score, combo, said, perfects, goods, misses>>

Fall    == 6         \* pixels a tick
Line    == 315       \* where the rings are
Perfect == 3         \* pixels from the line. Its width must reach a whole step, or a beat could be stepped over
Good    == 18
Wd      == 80
Keys    == <<"d", "f", "j", "k">>
Hue     == <<RED, GOLD, SKYBLUE, LIME>>
Window  == [title |-> "Drumline", width |-> Lanes * Wd, height |-> 400, tps |-> 30]

Tune  == <<1, 0, 2, 0, 3, 0, 4, 0, 1, 2, 3, 4, 0, 4, 3, 2, 1, 0, 1, 1, 0, 3, 3, 0, 2, 4, 1, 3, 0, 0, 2, 1>>
Short == <<1, 0, 2, 3, 0, 1>>
Notes == Cardinality({b \in DOMAIN Song : Song[b] > 0})
Over  == clock >= (Len(Song) - 1) * Gap + (Line + Good) \div Fall + 2
Mult  == 1 + Min(combo \div 5, 3)          \* the score is worth more in a streak

Init == clock = 0 /\ gone = {} /\ score = 0 /\ combo = 0 /\ said = "" /\ perfects = 0 /\ goods = 0 /\ misses = 0

\* Beat b starts at the top when the clock reaches its turn, and falls from there.
Y(b)      == (clock - (b - 1) * Gap) * Fall
Live      == {b \in DOMAIN Song : Song[b] > 0 /\ b \notin gone /\ Y(b) >= 0}
Near(l)   == {b \in Live : Song[b] = l /\ Abs(Y(b) - Line) <= Good}
Oldest(l) == CHOOSE b \in Near(l) : \A c \in Near(l) : b <= c

Play(taps) ==
    LET struck == {l \in 1..Lanes : Keys[l] \in taps}
        hit    == {Oldest(l) : l \in {l \in struck : Near(l) # {}}}
        ace    == {b \in hit : Abs(Y(b) - Line) <= Perfect}
        late   == {b \in Live \ hit : Y(b) + Fall > Line + Good}      \* out of reach after this tick
        slip   == late # {} \/ \E l \in struck : Near(l) = {}          \* a miss, or a press at nothing
    IN  /\ clock' = clock + 1
        /\ gone' = gone \cup hit \cup late
        /\ score' = score + Mult * (3 * Cardinality(ace) + Cardinality(hit \ ace))
        /\ combo' = IF slip THEN 0 ELSE combo + Cardinality(hit)
        /\ perfects' = perfects + Cardinality(ace)
        /\ goods' = goods + Cardinality(hit \ ace)
        /\ misses' = misses + Cardinality(late)
        /\ said' = IF slip THEN "miss" ELSE IF hit = {} THEN said ELSE IF ace # {} THEN "perfect" ELSE "good"

Again == clock' = 0 /\ gone' = {} /\ score' = 0 /\ combo' = 0 /\ said' = "" /\ perfects' = 0 /\ goods' = 0 /\ misses' = 0

Next == \E taps \in KeysPressed({Keys[l] : l \in 1..Lanes} \cup {"space"}) :
    IF Over THEN "space" \in taps /\ Again ELSE Play(taps)

Mid(l)  == (l - 1) * Wd + Wd \div 2
Draw == <<
    ClearBackground(<<20, 16, 32>>),
    {DrawRectangle((l - 1) * Wd + 3, 0, Wd - 6, 400, <<32, 26, 50>>) : l \in 1..Lanes},
    {DrawCircleLines(Mid(l), Line, 30, Hue[l]) : l \in 1..Lanes},
    {DrawTextCentered(Keys[l], Mid(l), Line + 44, 20, Hue[l]) : l \in 1..Lanes},
    {<<DrawCircle(Mid(Song[b]), Y(b), 24, Hue[Song[b]]), DrawCircle(Mid(Song[b]), Y(b), 10, WHITE)>> : b \in Live},
    DrawText(score, 10, 8, 20, WHITE),
    IF combo > 1 THEN DrawText(<<"x", Mult, "streak", combo>>, 10, 32, 10, GOLD) ELSE <<>>,
    DrawTextCentered(said, (Lanes * Wd) \div 2, 150, 20, WHITE),
    IF Over THEN DrawTextCentered(<<"space to play again, missed", misses>>, (Lanes * Wd) \div 2, 200, 10, WHITE) ELSE <<>>
  >>
Sound   == IF perfects' > perfects THEN PlayToneEx("triangle", 660, 880, 90, 70)
           ELSE IF goods' > goods THEN PlayTone(440, 80)
           ELSE IF misses' > misses THEN PlayToneEx("noise", 300, 100, 120, 40) ELSE <<>>
Effects == IF score' > score THEN Burst(<<(Lanes * Wd) \div 2, Line>>, 12, GOLD, 200, 350) ELSE <<>>

Fair     == score >= 3 * perfects + goods /\ perfects + goods + misses <= Notes
Finished == Over => \A b \in DOMAIN Song : Song[b] = 0 \/ b \in gone
=============================================================================
