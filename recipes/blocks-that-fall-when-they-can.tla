---- MODULE BlocksThatFallWhenTheyCan ----
EXTENDS Kit

Window == [title |-> "Blocks that fall when they can", width |-> 640, height |-> 360, tps |-> 12]
VARIABLES blocks, score
Kind(c) == 1 + ((c[1] * 7 + c[2] * 11 + (c[1] * c[2])) % 4)
Init == blocks = [c \in {c \in Cells(10, 8) : c[2] > 2} |-> Kind(c)] /\ score = 0
Next == \E taps \in KeysPressed({"mouse_left"}), m \in MousePosition(640, 360) :
    LET c == <<1 + (m[1] - 120) \div 40, 1 + (m[2] - 36) \div 40>>
        loose == {d \in DOMAIN blocks : d[2] < 8 /\ <<d[1], d[2] + 1>> \notin DOMAIN blocks}
        To(d) == IF d \in loose THEN <<d[1], d[2] + 1>> ELSE d
        fallen == [e \in {To(d) : d \in DOMAIN blocks} |-> blocks[CHOOSE d \in DOMAIN blocks : To(d) = e]]
        same == IF c \in DOMAIN blocks THEN Reachable({c}, {d \in DOMAIN blocks : blocks[d] = blocks[c]}) ELSE {}
    IN  IF loose # {} THEN blocks' = fallen /\ UNCHANGED score
        ELSE IF Cardinality(DOMAIN blocks) < 8 THEN blocks' = [d \in {d \in Cells(10, 8) : d[2] > 2} |-> Kind(<<d[1] + score, d[2]>>)] /\ UNCHANGED score
        ELSE IF "mouse_left" \in taps /\ Cardinality(same) > 1 THEN blocks' = [d \in DOMAIN blocks \ same |-> blocks[d]] /\ score' = score + Cardinality(same) * Cardinality(same) ELSE UNCHANGED <<blocks, score>>
Draw == <<Room, {DrawRectangleRounded(Rectangle(122 + 40 * (c[1] - 1), 38 + 40 * (c[2] - 1), 36, 36), 30, 4, <<RED, GOLD, LIME, SKYBLUE>>[blocks[c]]) : c \in DOMAIN blocks}, Say("click where two or more are alike. " \o ToString(score))>>
Sound == IF score' > score THEN PlayToneEx("square", 300, 300 + 20 * (score' - score), 120, 30) ELSE <<>>
====
