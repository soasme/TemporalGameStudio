---- MODULE OneOrderKeptInMind ----
EXTENDS Kit

With == 1
Moves == [z |-> 24, x |-> 40]      \* a stab and a swing, in ticks
VARIABLES move, left, next, wait
Init == move = "none" /\ left = 0 /\ next = "none" /\ wait = 0
Next == \E taps \in KeysPressed({"z", "x"}) :
    LET asked == IF "x" \in taps THEN "x" ELSE IF "z" \in taps THEN "z" ELSE IF wait > 0 THEN next ELSE "none"
        free  == left <= 1
    IN  /\ move' = IF free THEN asked ELSE move
        /\ left' = IF free THEN (IF asked = "none" THEN 0 ELSE Moves[asked]) ELSE left - 1
        /\ next' = IF free \/ With = 0 THEN "none" ELSE asked
        /\ wait' = IF taps # {} THEN 15 ELSE Max(0, wait - 1)
Draw == <<Room, DrawHero(300, 260, 1, IF left > 0 THEN "run1" ELSE "stand"),
          IF left > 0 THEN DrawThing("sword", 350 + (IF move = "x" THEN left ELSE left \div 3), 240, IF move = "x" THEN 7 ELSE 4) ELSE <<>>,
          DrawBar(260, 290, 80, 8, left, 40, GOLD), DrawText(IF next = "none" THEN "" ELSE "next: " \o next, 270, 306, 20, WHITE), Say("z stabs, x swings: press the next one early")>>
Window == [title |-> "One order kept in mind", width |-> 640, height |-> 360, tps |-> 60]
====
