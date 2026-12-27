---- MODULE TakeOneAndPassThemOn ----
EXTENDS Kit

Window == [title |-> "Take one, and pass them on", width |-> 640, height |-> 360, tps |-> 20]
Worth == [coin |-> 1, gem |-> 3, star |-> 5, sword |-> 2, shield |-> 2, key |-> 1, potion |-> 2]      \* and a sword with a shield is worth 4 more
VARIABLES table, mine, his, at
All == <<"coin", "gem", "star", "sword", "shield", "key", "potion">>
Init == table = All /\ mine = <<>> /\ his = <<>> /\ at = 1
Without(s, i) == SubSeq(s, 1, i - 1) \o SubSeq(s, i + 1, Len(s))
RECURSIVE Sum(_)
Sum(s) == IF s = <<>> THEN 0 ELSE Worth[Head(s)] + Sum(Tail(s))
Score(s) == Sum(s) + 4 * One({"sword", "shield"} \subseteq Range(s))
Next == \E taps \in KeysPressed({"left", "right", "space"}) :
    IF table = <<>> THEN (IF "space" \in taps THEN table' = All /\ mine' = <<>> /\ his' = <<>> /\ at' = 1 ELSE UNCHANGED <<table, mine, his, at>>)
    ELSE IF "space" \notin taps THEN at' = Clamp(at + Axis(taps, "left", "right"), 1, Len(table)) /\ UNCHANGED <<table, mine, his>>
    ELSE LET left == Without(table, at)  best == {i \in DOMAIN left : \A j \in DOMAIN left : Score(Append(his, left[i])) >= Score(Append(his, left[j]))} IN
         mine' = Append(mine, table[at]) /\ at' = 1 /\ IF left = <<>> THEN table' = left /\ UNCHANGED his ELSE LET i == CHOOSE i \in best : TRUE IN table' = Without(left, i) /\ his' = Append(his, left[i])
Draw == <<Room, [i \in DOMAIN table |-> <<DrawRectangleRounded(Rectangle(28 + 86 * (i - 1), 130, 76, 90), 16, 6, IF i = at THEN GOLD ELSE <<80, 84, 130>>), DrawThing(table[i], 66 + 86 * (i - 1), 165, 5), DrawTextCentered(Worth[table[i]], 66 + 86 * (i - 1), 194, 20, WHITE)>>], [i \in DOMAIN mine |-> DrawThing(mine[i], 60 + 60 * i, 290, 4)], DrawText(<<"you", Score(mine)>>, 20, 320, 20, LIME), [i \in DOMAIN his |-> DrawThing(his[i], 60 + 60 * i, 80, 4)], DrawText(<<"he", Score(his)>>, 20, 100, 20, RED), Say(IF table = <<>> THEN "space: again" ELSE "sword and shield are worth four more together")>>
AlwaysOnce == Cardinality(Range(table) \cup Range(mine) \cup Range(his)) = Len(table) + Len(mine) + Len(his)
====
