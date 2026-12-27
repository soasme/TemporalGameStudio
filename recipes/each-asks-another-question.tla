---- MODULE EachAsksAnotherQuestion ----
EXTENDS Kit

Window == [title |-> "Each asks another question", width |-> 640, height |-> 360, tps |-> 30]
VARIABLES me, slime, bat, ghost, t
Init == me = <<320, 280>> /\ slime = <<60, 80>> /\ bat = <<600, 80>> /\ ghost = <<600, 300>> /\ t = 0
Next == \E keys \in KeysDown({"left", "right", "up", "down"}) :
    LET to == <<Clamp(me[1] + 6 * Axis(keys, "left", "right"), 20, 620), Clamp(me[2] + 6 * Axis(keys, "up", "down"), 60, 340)>>
    IN  /\ me' = to /\ t' = (t + 1) % 360
        /\ slime' = StepTo(slime, me, 3)                                                       \* always comes nearer
        /\ bat' = StepTo(bat, <<2 * to[1] - me[1] + 14 * (to[1] - me[1]), to[2] + 15 * (to[2] - me[2])>>, 4)     \* goes where you will be
        /\ ghost' = IF Distance(ghost, me) < 170 THEN StepTo(ghost, <<2 * ghost[1] - me[1], 2 * ghost[2] - me[2]>>, 3) ELSE StepTo(ghost, me, 2)     \* keeps its distance
Draw == <<Field, DrawHero(me[1], me[2] + 18, 1, "stand"), DrawThing("slime", slime[1], slime[2], 3), DrawThing("bat", bat[1], bat[2], 4), DrawCircleLines(ghost[1], ghost[2], 60, <<255, 255, 255, 90>>), DrawThing("ghost", ghost[1], ghost[2], 3), Say("one follows, one cuts you off, one keeps away")>>
====
