---- MODULE AWheelOfChoices ----
EXTENDS Kit

What == <<"sword", "shield", "bomb", "potion", "key", "star">>
VARIABLES open, has, aim
Init == open = FALSE /\ has = 1 /\ aim = 0
Next == \E keys \in KeysDown({"space"}), m \in MousePosition(640, 360) :
    LET near == {i \in 1..6 : \A j \in 1..6 : Distance(Polar(<<320, 190>>, 60 * i - 150, 100), m) <= Distance(Polar(<<320, 190>>, 60 * j - 150, 100), m)}
        on == "space" \in keys
    IN  open' = on /\ aim' = (IF on THEN CHOOSE i \in near : TRUE ELSE 0) /\ has' = IF open /\ ~on /\ aim > 0 THEN aim ELSE has
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(100, 300, 1, "stand"), DrawThing(What[has], 140, 276, 4), IF open THEN <<DrawRectangle(0, 0, 640, 360, <<0, 0, 0, 120>>), {<<DrawCircleSector(<<320, 190>>, IF i = aim THEN 150 ELSE 135, 60 * i - 178, 60 * i - 122, 12, IF i = aim THEN GOLD ELSE <<80, 84, 130>>), DrawThing(What[i], Polar(<<320, 190>>, 60 * i - 150, 96)[1], Polar(<<320, 190>>, 60 * i - 150, 96)[2], 5)>> : i \in 1..6}>> ELSE <<>>, Say("hold space, point with the mouse, let go")>>
Window == [title |-> "A wheel of choices", width |-> 640, height |-> 360, tps |-> 60]
====
