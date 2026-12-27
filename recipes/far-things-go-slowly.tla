---- MODULE FarThingsGoSlowly ----
EXTENDS Kit

With == 1
VARIABLE x
Init == x = 0
Next == \E keys \in KeysDown({"left", "right"}) : x' = Clamp(x + 8 * Axis(keys, "left", "right"), 0, 3000)
Layer(part, frame) == Mode2D(Camera2D(<<0, 0>>, <<IF With = 1 THEN (x * part) \div 100 ELSE x, 0>>, 0, 100), frame)
Draw == <<ClearBackground(<<168, 220, 240>>), Layer(10, {DrawEllipse(400 * i, 330, 300, 190, <<140, 206, 196>>) : i \in 0..9}), Layer(30, {DrawEllipse(300 * i, 340, 200, 110, <<110, 180, 160>>) : i \in 0..12}), Layer(60, {DrawThing("tree", 170 * i, 262, 8) : i \in 0..21}),
          Layer(100, <<DrawSolids({Rectangle(-100, 300, 3900, 60)}), {DrawThing("bush", 230 * i, 296, 6) : i \in 0..16}>>), DrawHero(320, 300, 1, IF (x \div 16) % 2 = 0 THEN "run1" ELSE "run2"), Say("run")>>
Window == [title |-> "Far things go slowly", width |-> 640, height |-> 360, tps |-> 60]
====
