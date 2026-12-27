---- MODULE HoldThePictureThatSaysIt ----
EXTENDS Kit

VARIABLES t, dark
Init == t = 0 /\ dark = FALSE
Next == \E taps \in KeysPressed({"space", "x"}) :
    t' = (IF "space" \in taps /\ t = 0 THEN 1 ELSE IF t = 0 \/ t = 40 THEN 0 ELSE t + 1) /\ dark' = (IF "x" \in taps THEN ~dark ELSE dark)
Pose == IF t = 0 THEN 1 ELSE IF t < 8 THEN 2 ELSE IF t < 28 THEN 3 ELSE 1      \* stand, wind up, strike
C(c) == IF dark THEN BLACK ELSE c
Draw == <<ClearBackground(IF dark THEN RAYWHITE ELSE <<44, 46, 74>>), DrawRectangle(0, 300, 640, 60, C(BROWN)),
          CASE Pose = 1 -> <<DrawRectangle(290, 200, 40, 100, C(LIME)), DrawRectangle(330, 230, 8, 60, C(LIGHTGRAY))>>
            [] Pose = 2 -> <<DrawRectanglePro(Rectangle(290, 300, 40, 90), <<20, 90>>, -20, C(LIME)), DrawRectanglePro(Rectangle(250, 230, 100, 8), <<100, 4>>, 40, C(LIGHTGRAY))>>
            [] OTHER -> <<DrawRectanglePro(Rectangle(360, 300, 40, 90), <<20, 90>>, 30, C(LIME)), DrawRectanglePro(Rectangle(390, 240, 150, 12), <<0, 6>>, 10, C(WHITE)), IF t < 12 THEN DrawRing(<<390, 240>>, 110, 150, -100, 10, 20, <<255, 255, 255, 90>>) ELSE <<>>>>,
          Say("space strikes, x makes it black")>>
Window == [title |-> "Hold the picture that says it", width |-> 640, height |-> 360, tps |-> 60]
====
