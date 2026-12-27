---- MODULE TheWorldGoesOnWithoutWaitingForThePicture ----
EXTENDS Kit

Window == [title |-> "Ticks and frames", width |-> 640, height |-> 360, tps |-> 6]
VARIABLE t
Init == t = 0
Next == t' = (t + 1) % 24
Path(n) == <<60 + 22 * n, 240 - (Sin(15 * n) * 60) \div 1000>>
Draw == <<Room, DrawText("as it is", 20, 60, 20, GRAY), DrawCircle(Path(t)[1], 110, 14, GRAY), DrawText("with Smooth", 20, 170, 20, GOLD), Smooth(<<"ball", t = 0>>, 167, DrawCircleV(Path(t), 14, GOLD)), Say("six ticks a second, and sixty frames")>>
====
