---- MODULE CommonRareAndWhatWasThat ----
EXTENDS Kit

Ranks == <<[name |-> "common", color |-> LIGHTGRAY, thing |-> "sword"], [name |-> "rare", color |-> SKYBLUE, thing |-> "shield"], [name |-> "legend", color |-> GOLD, thing |-> "star"]>>
VARIABLES rank, t, seen
Init == rank = 1 /\ t = 0 /\ seen = <<0, 0, 0>>
Next == \E taps \in KeysPressed({"space"}), d \in 1..20 :
    LET r == IF d = 1 THEN 3 ELSE IF d <= 6 THEN 2 ELSE 1
    IN  IF "space" \in taps THEN rank' = r /\ t' = 1 /\ seen' = [seen EXCEPT ![r] = (@ + 1) % 1000] ELSE t' = Min(60, t + One(t > 0)) /\ UNCHANGED <<rank, seen>>
Draw == LET r == Ranks[rank] IN <<Night, IF t > 0 THEN <<DrawRectangleGradientV(300 - 10 * rank, 0, 40 + 20 * rank, 250, <<255, 255, 255, 0>>, r.color), DrawThing(r.thing, 320, 240 - (Sin(6 * t) * 6) \div 1000, 4 + 2 * rank), DrawTextCentered(r.name, 320, 290, 20 + 6 * rank, r.color)>> ELSE <<>>, DrawText(<<seen[1], seen[2], seen[3]>>, 20, 330, 20, GRAY), Say("space draws one")>>
Sound == IF t' = 1 THEN PlayToneEx("sine", 300 * rank', 400 * rank', 200 * rank', 50) ELSE <<>>
Window == [title |-> "Common, rare, and what was that?", width |-> 640, height |-> 360, tps |-> 60]
====
