---- MODULE WordsAboveTheHead ----
EXTENDS Kit

Talk == [ hello |-> [say |-> "Are you here for the dragon?", to |-> <<<<"yes", "brave">>, <<"which dragon?", "which">>>>],
          which |-> [say |-> "The one behind you.", to |-> <<<<"oh.", "brave">>, <<"very funny", "bye">>>>],
          brave |-> [say |-> "Then take this. You will need it.", to |-> <<<<"thank you", "bye">>, <<"what is it?", "what">>>>],
          what  |-> [say |-> "Nobody knows. It hums.", to |-> <<<<"...", "bye">>>>], bye |-> [say |-> "Good luck.", to |-> <<<<"(again)", "hello">>>>] ]
VARIABLES line, at, has
Init == line = "hello" /\ at = 1 /\ has = FALSE
Next == \E taps \in KeysPressed({"up", "down", "space"}) :
    IF "space" \in taps THEN line' = Talk[line].to[at][2] /\ at' = 1 /\ has' = (has \/ line = "brave")
    ELSE at' = Clamp(at + Axis(taps, "up", "down"), 1, Len(Talk[line].to)) /\ UNCHANGED <<line, has>>
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(160, 300, 1, "stand"), DrawThing("ghost", 460, 270, 6), DrawRectangleRounded(Rectangle(220, 50, 400, 60), 30, 6, WHITE), DrawText(Talk[line].say, 236, 70, 20, BLACK), DrawTriangle(<<440, 108>>, <<470, 108>>, <<456, 136>>, WHITE),
          [i \in DOMAIN Talk[line].to |-> DrawText(Talk[line].to[i][1], 40, 140 + 30 * i, 20, IF i = at THEN MAROON ELSE DARKGRAY)], IF has THEN DrawThing("gem", 160, 240, 4) ELSE <<>>, Say("up, down, space")>>
Window == [title |-> "Words above the head", width |-> 640, height |-> 360, tps |-> 60]
====
