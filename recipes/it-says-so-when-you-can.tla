---- MODULE ItSaysSoWhenYouCan ----
EXTENDS Kit

VARIABLES x, done, t
Init == x = 100 /\ done = 0 /\ t = 0
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"space"}) :
    LET at == x \in 380..460 /\ t = 0 /\ "space" \in taps IN x' = Clamp(x + 4 * Axis(keys, "left", "right"), 20, 620) /\ done' = (IF at THEN done + 1 ELSE done) /\ t' = IF at THEN 60 ELSE Max(0, t - 1)
Draw == <<Room, DrawSolids({Rectangle(0, 300, 640, 60)}), IF t > 0 THEN DrawThing("opened", 420, 279, 6) ELSE DrawThing("chest", 420, 276, 6), IF t > 0 THEN DrawThing("coin", 420, 240 - (60 - t), 4) ELSE <<>>,
          IF done < 2 /\ x \in 380..460 /\ t = 0 THEN <<DrawRectangleRounded(Rectangle(380, 190, 80, 30), 40, 6, WHITE), DrawTextCentered("space", 420, 195, 20, BLACK)>> ELSE <<>>, DrawHero(x, 300, 1, "stand"), Say("opened " \o ToString(done) \o " times")>>
Window == [title |-> "It says so when you can", width |-> 640, height |-> 360, tps |-> 60]
====
