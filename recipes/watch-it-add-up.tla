---- MODULE WatchItAddUp ----
EXTENDS Kit

VARIABLES true, shown
Init == true = 0 /\ shown = 0
Next == \E taps \in KeysPressed({"space"}), win \in {50, 120, 777} :
    true' = (IF "space" \in taps THEN Min(true + win, 99999) ELSE true) /\ shown' = shown + (true - shown + 9) \div 10
Draw == <<Room, DrawTextCentered(shown, 320, 140 - Min(20, (true - shown) \div 8), 60 + Clamp((true - shown) \div 10, 0, 24), IF shown # true THEN GOLD ELSE WHITE), DrawThing("coin", 200, 170, 6), Say("space wins something")>>
Sound == IF shown' # shown /\ shown' % 3 = 0 THEN PlayToneEx("square", 900, 900, 20, 15) ELSE <<>>
AlwaysBehind == shown <= true
Window == [title |-> "Watch it add up", width |-> 640, height |-> 360, tps |-> 60]
====
