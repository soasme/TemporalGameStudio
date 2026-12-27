---- MODULE TheRightMotionRoughly ----
EXTENDS Kit

With == 1
Window == [title |-> "The right motion, roughly", width |-> 640, height |-> 360, tps |-> 60]
VARIABLES past, ball
Init == past = <<>> /\ ball = -1
Fresh == SelectSeq(past, LAMBDA p : p[2] < 30)
Keys == [i \in DOMAIN Fresh |-> Fresh[i][1]]
Loose == \E i, j \in DOMAIN Keys : i < j /\ Keys[i] = "down" /\ Keys[j] = "right"
Strict == Len(Keys) >= 2 /\ Keys[Len(Keys) - 1] = "down" /\ Keys[Len(Keys)] = "right" /\ Fresh[Len(Keys) - 1][2] < 10
Next == \E taps \in KeysPressed({"left", "right", "up", "down", "space"}) :
    LET older == [i \in DOMAIN Fresh |-> <<Fresh[i][1], Fresh[i][2] + 1>>]
        dirs  == taps \ {"space"}
    IN  /\ past' = IF dirs = {} THEN older ELSE Append(older, <<CHOOSE k \in dirs : TRUE, 0>>)
        /\ ball' = IF "space" \in taps /\ (IF With = 1 THEN Loose ELSE Strict) THEN 0 ELSE IF ball < 0 \/ ball > 480 THEN -1 ELSE ball + 8
Way == [left |-> -1, right |-> 1, up |-> 0, down |-> 0]
Draw == <<Room, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(120, 300, 1, IF ball \in 0..120 THEN "run1" ELSE "stand"),
          IF ball >= 0 THEN DrawCircleGradient(150 + ball, 276, 22, YELLOW, RED) ELSE <<>>,
          [i \in DOMAIN Fresh |-> DrawText(Fresh[i][1], 20 + 70 * i, 60, 20, <<255, 255, 255, 255 - 8 * Fresh[i][2]>>)], Say("down, right, space")>>
====
