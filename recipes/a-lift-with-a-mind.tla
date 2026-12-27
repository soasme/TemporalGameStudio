---- MODULE ALiftWithAMind ----
EXTENDS Kit

Window == [title |-> "A lift with a mind", width |-> 640, height |-> 360, tps |-> 6]
VARIABLES at, way, calls, door
Init == at = 1 /\ way = 1 /\ calls = {} /\ door = 0
Next == \E taps \in KeysPressed({"1", "2", "3", "4"}) :
    LET new == calls \cup {n \in 1..4 : ToString(n) \in taps}  ahead == {c \in new : (c - at) * way > 0}  back == {c \in new : (c - at) * way < 0} IN
    IF at \in new THEN calls' = new \ {at} /\ door' = 4 /\ UNCHANGED <<at, way>>
    ELSE IF door > 0 THEN door' = door - 1 /\ calls' = new /\ UNCHANGED <<at, way>>
    ELSE /\ calls' = new /\ door' = 0 /\ way' = (IF ahead = {} /\ back # {} THEN -way ELSE way) /\ at' = IF new = {} THEN at ELSE at + way'
Draw == <<Room, {<<DrawRectangle(200, 340 - 76 * n + 70, 300, 4, GRAY), DrawText(n, 170, 340 - 76 * n + 40, 30, IF n \in calls THEN GOLD ELSE GRAY)>> : n \in 1..4}, Smooth("lift", 166, <<DrawRectangle(300, 340 - 76 * at + 8, 70, 62, BEIGE), DrawRectangle(300 + (IF door > 0 THEN 0 ELSE 34), 340 - 76 * at + 8, IF door > 0 THEN 8 ELSE 2, 62, BROWN), DrawRectangle(IF door > 0 THEN 362 ELSE 334, 340 - 76 * at + 8, IF door > 0 THEN 8 ELSE 2, 62, BROWN)>>), Say("1, 2, 3, 4")>>
AlwaysInTheHouse == at \in 1..4
====
