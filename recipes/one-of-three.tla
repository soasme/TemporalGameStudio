---- MODULE OneOfThree ----
EXTENDS Kit

All == << [name |-> "sword", say |-> "strike harder"], [name |-> "shield", say |-> "one more heart"], [name |-> "potion", say |-> "heal in peace"], [name |-> "bomb", say |-> "once, and all"], [name |-> "key", say |-> "a secret door"], [name |-> "star", say |-> "luck"] >>
VARIABLES offer, at, bag
Offers(b) == {<<i, j, k>> \in (1..6) \X (1..6) \X (1..6) : i < j /\ j < k /\ {i, j, k} \cap Range(b) = {}}
Init == offer \in Offers(<<>>) /\ at = 2 /\ bag = <<>>
Next == \E taps \in KeysPressed({"left", "right", "space"}) :
    /\ at' = Clamp(at + Axis(taps, "left", "right"), 1, 3)
    /\ IF "space" \notin taps THEN UNCHANGED <<offer, bag>> ELSE LET now == IF Len(bag) >= 3 THEN <<>> ELSE Append(bag, offer[at]) IN bag' = now /\ offer' \in Offers(IF Len(now) > 3 THEN <<>> ELSE now)
Draw == <<Room, [i \in 1..3 |-> LET it == All[offer[i]] IN <<DrawRectangleRounded(Rectangle(40 + 195 * (i - 1), IF i = at THEN 66 ELSE 80, 170, 190), 12, 6, IF i = at THEN GOLD ELSE <<90, 96, 150>>), DrawThing(it.name, 125 + 195 * (i - 1), 150, 8), DrawTextCentered(it.say, 125 + 195 * (i - 1), 220, 20, IF i = at THEN BLACK ELSE WHITE)>>],
          [i \in DOMAIN bag |-> DrawThing(All[bag[i]].name, 40 + 60 * (i - 1), 318, 4)], Say("left, right, space")>>
AlwaysNew == \A i, j \in DOMAIN bag : i # j => bag[i] # bag[j]
Window == [title |-> "One of three", width |-> 640, height |-> 360, tps |-> 60]
====
