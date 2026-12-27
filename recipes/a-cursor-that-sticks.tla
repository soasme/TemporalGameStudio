---- MODULE ACursorThatSticks ----
EXTENDS Kit

With == 1
Reach == 60    \* pixels
Gems == {<<120, 120>>, <<230, 220>>, <<320, 110>>, <<430, 250>>, <<520, 140>>}
VARIABLES at, got
Init == at = <<320, 200>> /\ got = {}
Best == LET near == {g \in Gems : Distance(at, g) <= (IF With = 1 THEN Reach ELSE 12)} IN {g \in near : \A h \in near : Distance(at, g) <= Distance(at, h)}
Next == \E taps \in KeysPressed({"mouse_left"}), m \in MousePosition(640, 360) :
    at' = m /\ got' = IF "mouse_left" \notin taps THEN got ELSE IF got = Gems THEN {} ELSE got \cup Best
Draw == <<Room, {DrawThing("gem", g[1], g[2], IF g \in got THEN 5 ELSE 3) : g \in Gems}, {DrawRing(g, 24, 28, 0, 360, 24, GOLD) : g \in Best}, DrawCircleLines(at[1], at[2], 5, WHITE), Say("click near a gem")>>
Window == [title |-> "A cursor that sticks", width |-> 640, height |-> 360, tps |-> 60]
====
