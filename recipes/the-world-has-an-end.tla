---- MODULE TheWorldHasAnEnd ----
EXTENDS Kit

With == 1
World == <<1280, 640>>
VARIABLE at
Init == at = <<200, 200>>
Next == \E keys \in KeysDown({"left", "right", "up", "down"}) : at' = <<Clamp(at[1] + 6 * Axis(keys, "left", "right"), 20, World[1] - 20), Clamp(at[2] + 6 * Axis(keys, "up", "down"), 40, World[2])>>
Draw == LET cam == IF With = 0 THEN at ELSE <<Clamp(at[1], 320, World[1] - 320), Clamp(at[2], 180, World[2] - 180)>> IN
    <<ClearBackground(BLACK), Mode2D(Camera2D(<<320, 180>>, cam, 0, 100), <<DrawRectangle(0, 0, World[1], World[2], <<112, 176, 120>>), {DrawThing("bush", 40 + ((i * 906) % 1200), 40 + ((i * 319) % 560), 4) : i \in 1..30}, DrawHero(at[1], at[2], 1, "stand")>>), Say("walk to a corner of the world")>>
Window == [title |-> "The world has an end", width |-> 640, height |-> 360, tps |-> 60]
====
