---- MODULE GlideButNotForEver ----
EXTENDS Kit

Part == 8      \* one in so many
VARIABLES at, cam
Init == at = <<320, 200>> /\ cam = <<3200, 2000>>
Step(from, to) == from + ((to - from) \div Part) + Sign(to - from) * One(Abs(to - from) >= 5)
Next == \E keys \in KeysDown({"left", "right", "up", "down"}) :
    /\ at' = <<Clamp(at[1] + 6 * Axis(keys, "left", "right"), 0, 1500), Clamp(at[2] + 6 * Axis(keys, "up", "down"), 0, 900)>>
    /\ cam' = <<Step(cam[1], 10 * at[1]), Step(cam[2], 10 * at[2])>>
Draw == <<Field, Mode2D(Camera2D(<<320, 200>>, <<cam[1] \div 10, cam[2] \div 10>>, 0, 100), <<{DrawThing("bush", 40 + ((i * 211) % 1500), 20 + ((i * 97) % 900), 4) : i \in 1..50}, DrawHero(at[1], at[2] + 18, 1, "stand")>>), Say("walk, and stop")>>
Window == [title |-> "Glide, but not for ever", width |-> 640, height |-> 360, tps |-> 60]
====
