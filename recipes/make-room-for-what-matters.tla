---- MODULE MakeRoomForWhatMatters ----
EXTENDS Kit

With == 1
VARIABLES say, level
Init == say = 0 /\ level = 60
Next == \E taps \in KeysPressed({"space"}) :
    say' = (IF "space" \in taps THEN 90 ELSE Max(0, say - 1)) /\ level' = IF say > 0 /\ With = 1 THEN 15 ELSE Min(60, level + 1)
Tune == <<MidiNote(60), MidiNote(64), MidiNote(67), MidiNote(72), MidiNote(67), MidiNote(64), MidiNote(62), MidiNote(65)>>
Music == PlayTune(Tune, 180, "triangle", level)
Draw == <<Room, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(200, 300, 1, "stand"), DrawHero(420, 300, -1, IF (say \div 6) % 2 = 1 THEN "jump" ELSE "stand"), IF say > 0 THEN <<DrawRectangleRounded(Rectangle(300, 170, 240, 60), 40, 6, WHITE), DrawTextCentered("listen to me!", 420, 190, 20, BLACK)>> ELSE <<>>, DrawBar(20, 330, 150, 8, level, 60, SKYBLUE), Say("space: she speaks")>>
Sound == IF say' > 0 /\ say' % 9 = 0 THEN PlayToneEx("square", 380 + 2 * Scatter(say), 330, 60, 60) ELSE <<>>
Window == [title |-> "Make room for what matters", width |-> 640, height |-> 360, tps |-> 60]
====
