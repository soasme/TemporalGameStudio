---- MODULE CoinsThatComeToYou ----
EXTENDS Kit

With == 1
Near == 110
VARIABLES me, coins
Init == me = <<60, 200>> /\ coins = {[id |-> i, at |-> <<120 + ((i * 362) % 480), 70 + ((i * 148) % 260)>>, v |-> 0] : i \in 1..16}
Next == \E keys \in KeysDown({"left", "right", "up", "down"}) :
    LET to == <<Clamp(me[1] + 5 * Axis(keys, "left", "right"), 20, 620), Clamp(me[2] + 5 * Axis(keys, "up", "down"), 60, 340)>>
    IN  me' = to /\ coins' = {LET pulled == With = 1 /\ (c.v > 0 \/ Distance(c.at, to) < Near) IN [c EXCEPT !.v = IF pulled THEN @ + 1 ELSE 0, !.at = IF pulled THEN StepTo(@, to, c.v) ELSE @] : c \in {c \in coins : Distance(c.at, me) > 16}}
Draw == <<Field, {DrawThing("coin", c.at[1], c.at[2], 3) : c \in coins}, DrawHero(me[1], me[2] + 18, 1, "stand"), IF coins = {} THEN DrawTextCentered("all of them!", 320, 160, 40, GOLD) ELSE <<>>, Say("walk among the coins")>>
Sound == IF Cardinality(coins') < Cardinality(coins) THEN PlayTone(MidiNote(84 - Cardinality(coins')), 70) ELSE <<>>
Window == [title |-> "Coins that come to you", width |-> 640, height |-> 360, tps |-> 60]
====
