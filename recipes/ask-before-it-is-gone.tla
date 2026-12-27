---- MODULE AskBeforeItIsGone ----
EXTENDS Kit

With == 1
Long == 45     \* ticks
VARIABLES held, saves
Init == held = 0 /\ saves = 3
Next == \E keys \in KeysDown({"x"}) :
    LET now == IF "x" \in keys THEN held + 1 ELSE 0
        does == now = (IF With = 1 THEN Long ELSE 1)
    IN  /\ held' = Min(now, Long + 1) /\ saves' = IF does THEN (IF saves = 0 THEN 3 ELSE saves - 1) ELSE saves
Draw == <<Room, [i \in 1..saves |-> <<DrawRectangleRounded(Rectangle(60 + 180 * (i - 1), 100, 160, 100), 20, 6, <<90, 96, 150>>), DrawTextCentered("save " \o ToString(i), 140 + 180 * (i - 1), 140, 20, WHITE)>>],
          DrawRing(<<320, 280>>, 22, 32, 0, 360, 32, DARKGRAY), DrawRing(<<320, 280>>, 22, 32, -90, -90 + (360 * Min(held, Long)) \div Long, 32, RED), DrawTextCentered("x", 320, 270, 20, WHITE), Say("hold x to delete a save")>>
Window == [title |-> "Ask before it is gone", width |-> 640, height |-> 360, tps |-> 60]
====
