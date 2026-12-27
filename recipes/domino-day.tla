---- MODULE DominoDay ----
EXTENDS Kit

N == 24
VARIABLE fall
Init == fall = [i \in 1..N |-> 0]
Next == \E taps \in KeysPressed({"space"}) :
    fall' = IF "space" \in taps THEN (IF fall[1] = 0 THEN [fall EXCEPT ![1] = 1] ELSE [i \in 1..N |-> 0]) ELSE [i \in 1..N |-> IF fall[i] > 0 \/ (i > 1 /\ fall[i - 1] > 28) THEN Min(IF i = N THEN 90 ELSE 68, fall[i] + 2 + fall[i] \div 12) ELSE 0]
Place(i) == <<(260 * Sin(14 * i - 175)) \div 1000, 0, (200 * Cos(14 * i - 175)) \div 1000>>
Eye == Camera3D(<<0, 420, 560>>, <<0, 0, 20>>, <<0, 1, 0>>, 45, CAMERA_PERSPECTIVE)
Draw == <<ClearBackground(<<250, 232, 210>>), Mode3D(Eye, <<DrawPlane(<<0, 0, 0>>, <<760, 620>>, <<196, 160, 130>>), [i \in 1..N |-> Turn3D(Place(i), <<0, 1, 0>>, 14 * i - 85, Turn3D(Place(i), <<1, 0, 0>>, fall[i], DrawCube(<<Place(i)[1], 40, Place(i)[3]>>, 44, 80, 12, <<RED, GOLD, LIME, SKYBLUE>>[1 + (i % 4)])))]>>), Say("space pushes the first, and puts them up again")>>
Sound == IF \E i \in 2..N : fall[i] = 0 /\ fall'[i] > 0 THEN PlayToneEx("square", 900, 500, 25, 25) ELSE <<>>
Window == [title |-> "Domino day", width |-> 640, height |-> 360, tps |-> 60]
====
