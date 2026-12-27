---- MODULE ChanceAsPeopleFeelIt ----
EXTENDS Kit

With == 1
Odds == 70     \* percent, as it is shown
VARIABLES past, bonus
Init == past = <<>> /\ bonus = 0
Next == \E taps \in KeysPressed({"space"}), roll \in {10 * i - 5 : i \in 1..10} :
    IF "space" \notin taps THEN UNCHANGED <<past, bonus>>
    ELSE LET hit == roll < Odds + With * bonus IN past' = Append(IF Len(past) = 24 THEN Tail(past) ELSE past, hit) /\ bonus' = IF hit THEN 0 ELSE bonus + 20
Draw == <<Room, DrawTextCentered(ToString(Odds) \o " percent", 320, 60, 40, WHITE), [i \in DOMAIN past |-> DrawRectangleRounded(Rectangle(62 + 44 * ((i - 1) % 12), 150 + 60 * ((i - 1) \div 12), 36, 44), 20, 4, IF past[i] THEN LIME ELSE RED)], Say("space: how many reds in a row?")>>
NeverThreeMisses == \A i \in 1..(Len(past) - 2) : past[i] \/ past[i + 1] \/ past[i + 2]
Small == Len(past) < 6
Window == [title |-> "Chance as people feel it", width |-> 640, height |-> 360, tps |-> 60]
====
