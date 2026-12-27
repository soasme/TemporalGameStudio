---- MODULE AJumpFromItsHeightAndItsTime ----
EXTENDS Kit

High == 100    \* pixels
Up   == 22     \* ticks to the top
Gravity == (200 * High) \div (Up * Up)
VARIABLES y, v
Init == y = 0 /\ v = 0
Next == \E taps \in KeysPressed({"space"}) :
    LET up == IF y = 0 /\ "space" \in taps THEN Gravity * Up ELSE v - Gravity
    IN  y' = Max(0, y + up) /\ v' = IF y + up <= 0 THEN 0 ELSE up
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawLine(200, 300 - High, 440, 300 - High, GOLD), DrawHero(320, 300 - y \div 100, 1, IF y > 0 THEN "jump" ELSE "stand"), Say("space jumps just as high as the line")>>
Window == [title |-> "A jump from its height and its time", width |-> 640, height |-> 360, tps |-> 60]
====
