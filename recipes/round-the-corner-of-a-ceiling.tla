---- MODULE RoundTheCornerOfACeiling ----
EXTENDS Kit

With == 1
Slip == 9      \* pixels to either side
Rocks == {Rectangle(0, 300, 640, 60), Rectangle(260, 190, 120, 24)}
VARIABLES man, v
Init == man = Man(232, 266) /\ v = 0
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"space"}) :
    LET up   == IF "space" \in taps /\ OnFloor(man, Rocks) THEN -15 ELSE v + 1
        side == Move(man, <<3 * Axis(keys, "left", "right"), 0>>, Rocks)
        Try(d) == [side EXCEPT !.x = @ + d]
        free == {d \in -Slip..Slip : ~Overlaps([Try(d) EXCEPT !.y = @ + up], Rocks)}
        from == IF With = 1 /\ up < 0 /\ free # {} THEN Try(CHOOSE d \in free : \A e \in free : Abs(d) <= Abs(e)) ELSE side
        to   == Move(from, <<0, up>>, Rocks)
    IN  man' = to /\ v' = IF to.y = man.y + up THEN up ELSE 0
Draw == <<Meadow, DrawSolids(Rocks), DrawMan(man, 1, v), Say("jump up at the edge of the block")>>
Window == [title |-> "Round the corner of a ceiling", width |-> 640, height |-> 360, tps |-> 60]
====
