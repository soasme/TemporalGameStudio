---- MODULE TheLiftGivesYouItsSpeed ----
EXTENDS Kit

With == 1
Keep == 8      \* ticks
VARIABLES lift, up, best, age, y, v
Init == lift = 0 /\ up = 4 /\ best = 0 /\ age = 0 /\ y = 0 /\ v = 0
Next == \E taps \in KeysPressed({"space"}) :
    LET rides == y = lift
        speed == IF lift + up > 120 THEN 0 ELSE up
        kept  == IF speed > 0 THEN speed ELSE IF age < Keep THEN best ELSE 0
        jump  == rides /\ "space" \in taps
        rise  == IF jump THEN 9 + 2 * With * kept ELSE v - 1
        next  == IF lift + up \in 0..120 THEN lift + up ELSE lift
    IN  /\ lift' = next /\ up' = IF lift + up > 120 THEN -1 ELSE IF lift + up < 0 THEN 4 ELSE up
        /\ best' = kept /\ age' = IF speed > 0 THEN 0 ELSE Min(age + 1, 99)
        /\ y' = (IF rides /\ ~jump THEN next ELSE Max(next, y + rise)) /\ v' = IF y' = next THEN 0 ELSE rise
Draw == <<Room, DrawRectangle(0, 40, 640, 2, <<90, 94, 130>>), DrawRectangle(270, 320 - lift, 100, 14, GOLD), DrawHero(320, 320 - y, 1, IF y > lift THEN "jump" ELSE "stand"),
          Say("jump when the lift is quickest: can you touch the line?")>>
Window == [title |-> "The lift gives you its speed", width |-> 640, height |-> 360, tps |-> 60]
====
