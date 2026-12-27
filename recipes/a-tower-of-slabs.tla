---- MODULE ATowerOfSlabs ----
EXTENDS Kit

Window == [title |-> "A tower of slabs", width |-> 360, height |-> 640, tps |-> 60]
VARIABLES tower, x, dx, over
Init == tower = <<[x |-> 0, w |-> 200]>> /\ x = -260 /\ dx = 4 /\ over = 0
Next == \E taps \in KeysPressed({"space"}) :
    LET top == tower[Len(tower)]  left == Max(x - top.w \div 2, top.x - top.w \div 2)  right == Min(x + top.w \div 2, top.x + top.w \div 2) IN
    IF over > 0 THEN over' = over - 1 /\ UNCHANGED <<x, dx>> /\ tower' = IF over = 1 THEN <<[x |-> 0, w |-> 200]>> ELSE tower
    ELSE IF taps = {} THEN x' = x + dx /\ dx' = (IF Abs(x + dx) > 260 THEN -dx ELSE dx) /\ UNCHANGED <<tower, over>>
    ELSE IF right - left < 6 THEN over' = 60 /\ UNCHANGED <<tower, x, dx>>
    ELSE tower' = Append(tower, [x |-> (left + right) \div 2, w |-> IF Abs(x - top.x) < 6 THEN top.w ELSE right - left]) /\ x' = -260 /\ dx' = 4 + Min(6, Len(tower) \div 4) /\ UNCHANGED over
Color(i) == <<120 + (60 * Sin(i * 24)) \div 1000, 150 + (60 * Cos(i * 17)) \div 1000, 200>>
Up == 40 * Len(tower)
Eye == Camera3D(<<420, Up + 420, 620>>, <<0, Up - 60, 0>>, <<0, 1, 0>>, 45, CAMERA_PERSPECTIVE)
Draw == <<ClearBackground(<<240, 214, 200>>), SmoothMode3D("eye", 200, Eye, <<[i \in DOMAIN tower |-> IF i < Len(tower) - 14 THEN <<>> ELSE DrawCube(<<tower[i].x, 40 * i - 20, 0>>, tower[i].w, 40, 200, Color(i))], IF over = 0 THEN DrawCube(<<x, Up + 20, 0>>, tower[Len(tower)].w, 40, 200, WHITE) ELSE <<>>>>), DrawTextCentered(Len(tower) - 1, 180, 60, 60, WHITE), Say("space")>>
Sound == IF Len(tower') > Len(tower) THEN PlayTone(MidiNote(60 + Min(30, Len(tower))), 120) ELSE <<>>
AlwaysNoWider == \A i \in 1..(Len(tower) - 1) : tower[i + 1].w <= tower[i].w
Small == Len(tower) < 3
====
