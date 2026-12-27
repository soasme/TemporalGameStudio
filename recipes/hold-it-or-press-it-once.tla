---- MODULE HoldItOrPressItOnce ----
EXTENDS Kit

Toggle == 1    \* 1: press once, 0: hold
VARIABLES x, runs
Init == x = 60 /\ runs = FALSE
Next == \E keys \in KeysDown({"left", "right", "x"}), taps \in KeysPressed({"x"}) :
    LET now == IF Toggle = 1 THEN (IF taps # {} THEN ~runs ELSE runs) ELSE "x" \in keys IN runs' = now /\ x' = Wrap(x + Axis(keys, "left", "right") * (IF now THEN 8 ELSE 3), 0, 640)
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(x, 300, 1, IF (x \div 14) % 2 = 0 THEN "run1" ELSE "run2"), DrawTextCentered(IF runs THEN "running" ELSE "walking", 320, 120, 30, WHITE), Say(IF Toggle = 1 THEN "press x once" ELSE "hold x")>>
Window == [title |-> "Hold it, or press it once", width |-> 640, height |-> 360, tps |-> 60]
====
