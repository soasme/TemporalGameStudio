---- MODULE HelpThatWaits ----
EXTENDS Kit

VARIABLES code, tries, still, open
Right == <<2, 3, 1>>
Init == code = <<>> /\ tries = 0 /\ still = 0 /\ open = 0
Next == \E taps \in KeysPressed({"1", "2", "3"}) :
    LET n == IF "1" \in taps THEN 1 ELSE IF "2" \in taps THEN 2 ELSE 3  now == IF taps = {} THEN code ELSE Append(code, n)  full == Len(now) = 3
    IN  /\ code' = (IF full THEN <<>> ELSE now) /\ still' = (IF taps # {} THEN 0 ELSE Min(still + 1, 999)) /\ open' = (IF full /\ now = Right THEN 120 ELSE Max(0, open - 1))
        /\ tries' = IF full THEN (IF now = Right THEN 0 ELSE tries + 1) ELSE tries
Draw == <<Room, IF open > 0 THEN DrawThing("opened", 320, 160, 12) ELSE DrawThing("chest", 320, 160, 12), [i \in DOMAIN code |-> DrawText(code[i], 260 + 40 * i, 240, 40, GOLD)],
          IF tries >= 5 \/ still > 900 THEN DrawTextCentered("two, three, one", 320, 300, 20, LIME) ELSE IF tries >= 3 \/ still > 500 THEN DrawTextCentered("it begins with a two", 320, 300, 20, GRAY) ELSE <<>>, Say("three numbers: 1, 2 or 3")>>
Window == [title |-> "Help that waits", width |-> 640, height |-> 360, tps |-> 60]
====
