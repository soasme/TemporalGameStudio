---- MODULE AMenuThatIsNiceToTouch ----
EXTENDS Kit

Items == <<"go on", "sound", "controls", "leave">>
VARIABLES at, push
Init == at = 1 /\ push = 0
Next == \E taps \in KeysPressed({"up", "down", "space"}) : at' = Wrap(at + Axis(taps, "up", "down"), 1, 5) /\ push' = IF "space" \in taps THEN 14 ELSE Max(0, push - 1)
Draw == <<Night, [i \in DOMAIN Items |-> Smooth(<<"item", i>>, 110, <<DrawRectangleRounded(Rectangle(IF i = at THEN 90 + push ELSE 60, 44 + 72 * i - 60 + 20, IF i = at THEN 330 ELSE 280, 54), 30, 6, IF i = at THEN GOLD ELSE <<60, 64, 110>>), DrawText(Items[i], IF i = at THEN 120 + push ELSE 84, 58 + 72 * i - 60 + 20, 30, IF i = at THEN BLACK ELSE WHITE)>>)], DrawHero(520, 260, -1, IF push > 0 THEN "jump" ELSE "stand"), Say("up, down, space")>>
Sound == IF at' # at THEN PlayToneEx("sine", 500 + 60 * at', 520 + 60 * at', 40, 40) ELSE IF push' = 14 THEN PlayToneEx("square", 500, 900, 110, 30) ELSE <<>>
Window == [title |-> "A menu that is nice to touch", width |-> 640, height |-> 360, tps |-> 60]
====
