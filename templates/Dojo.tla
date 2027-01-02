------------------------------- MODULE Dojo ---------------------------------
(* Two fighters on a line. Arrows walk, z strikes, x blocks; strike again in time to follow up. *)
EXTENDS Studio

CONSTANTS Width,     \* the mat is cells 0 to Width
          Hp
VARIABLES me, foe    \* each: x, hp, act, t (frames into it, or frames of stun left), chain (hits taken in this stun)
vars == <<me, foe>>

\* A strike has startup frames, then active frames that can hit, then recovery.
Moves == [palm  |-> [s |-> 2, a |-> 1, r |-> 3, reach |-> 2, dmg |-> 1, stun |-> 6, push |-> 0],
          sweep |-> [s |-> 3, a |-> 2, r |-> 5, reach |-> 3, dmg |-> 2, stun |-> 5, push |-> 2]]
Link    == 2         \* frames after a palm lands in which z still follows up with a sweep
Habits  == <<"wait", "forward", "forward", "attack", "attack", "block", "back">>   \* what the foe does, by the dice
Px      == 48
Wide    == (Width + 1) * Px
Window  == [title |-> "Dojo", width |-> Wide, height |-> 240, tps |-> 15]

Start(x) == [x |-> x, hp |-> Hp, act |-> "stand", t |-> 0, chain |-> 0]
Init     == me = Start(1) /\ foe = Start(Width - 1)
Won      == foe.hp = 0
Over     == Won \/ me.hp = 0
Total(m) == m.s + m.a + m.r
Strikes(f) == f.act \in DOMAIN Moves /\ f.t > Moves[f.act].s /\ f.t <= Moves[f.act].s + Moves[f.act].a
Free(f)    == f.act \in {"stand", "block"}
Stand(f)   == [f EXCEPT !.act = "stand", !.t = 0, !.chain = 0]

\* A fighter f, facing g, after a tick of its own. Only a palm that has landed can be followed up, and only early.
Tick(f, want, g) ==
    IF f.act = "stun" THEN IF f.t <= 1 THEN Stand(f) ELSE [f EXCEPT !.t = @ - 1]
    ELSE IF f.act = "palm" /\ want = "attack" /\ g.act = "stun" /\ f.t >= Moves.palm.s + Moves.palm.a /\ f.t <= Moves.palm.s + Moves.palm.a + Link
         THEN [f EXCEPT !.act = "sweep", !.t = 1]
    ELSE IF f.act \in DOMAIN Moves THEN IF f.t >= Total(Moves[f.act]) THEN Stand(f) ELSE [f EXCEPT !.t = @ + 1]
    ELSE IF want = "attack" THEN [f EXCEPT !.act = "palm", !.t = 1]
    ELSE IF want = "block" THEN [f EXCEPT !.act = "block"]
    ELSE Stand(f)

Walk(f, want, dir) == IF f.act = "stand" THEN Clamp(f.x + dir * (IF want = "forward" THEN 1 ELSE IF want = "back" THEN -1 ELSE 0), 0, Width) ELSE f.x

\* g is hit by f: a block takes the blow and slides back. Anything else is hurt, and stunned.
Lands(f, g) == Strikes(f) /\ Abs(f.x - g.x) <= Moves[f.act].reach /\ (g.act # "stun" \/ (f.act = "sweep" /\ g.chain < 2))
Hurt(g, f)  ==
    LET m == Moves[f.act]  away == Sign(g.x - f.x)
    IN  IF g.act = "block" THEN [g EXCEPT !.x = Clamp(@ + away, 0, Width)]
        ELSE [g EXCEPT !.hp = Max(0, @ - m.dmg), !.act = "stun", !.t = m.stun, !.chain = @ + 1, !.x = Clamp(@ + away * m.push, 0, Width)]

Fight(mine, his) ==
    LET a  == Tick(me, mine, foe)
        b  == Tick(foe, his, me)
        a2 == [a EXCEPT !.x = Min(Walk(me, mine, 1), b.x - 1)]      \* you step first, so the foe never walks through you
        b2 == [b EXCEPT !.x = Max(Walk(foe, his, -1), a2.x + 1)]
    IN  /\ me'  = IF Lands(b2, a2) THEN Hurt(a2, b2) ELSE a2
        /\ foe' = IF Lands(a2, b2) THEN Hurt(b2, a2) ELSE b2

Want(keys, taps) ==
    IF "z" \in taps THEN "attack" ELSE IF "x" \in keys THEN "block"
    ELSE IF "right" \in keys THEN "forward" ELSE IF "left" \in keys THEN "back" ELSE "wait"

Next ==
    \E keys \in KeysDown({"left", "right", "x"}), taps \in KeysPressed({"z", "space"}), i \in DOMAIN Habits :
        IF Over THEN "space" \in taps /\ me' = Start(1) /\ foe' = Start(Width - 1)
        ELSE Fight(Want(keys, taps), Habits[i])

Gi(f) == LET k == f.act IN
    << "..hh....", "..hh....", IF k = "palm" THEN ".ggggggh" ELSE IF k = "stun" THEN ".ggg...." ELSE ".gggg...",
       IF k = "block" THEN ".ghhg..." ELSE "..gg....", "..bb....",
       IF k = "sweep" THEN ".g..ggg." ELSE ".g..g...", IF k = "sweep" THEN ".f....ff" ELSE ".f..f..." >>
Fighter(f, id, side, coat) == Smooth(id, 100, DrawPixels(Gi(f), f.x * Px + (IF side < 0 THEN 40 ELSE 4), 150, 5 * side,
                                   [h |-> BEIGE, g |-> IF f.act = "stun" THEN GRAY ELSE coat, b |-> BLACK, f |-> BROWN]))
Gauge(f, x) == <<DrawRectangle(x, 10, Hp * 16, 10, DARKGRAY), DrawRectangle(x, 10, f.hp * 16, 10, IF f.hp * 3 <= Hp THEN RED ELSE GREEN)>>
Draw == <<
    ClearBackground(<<236, 226, 200>>),
    DrawRectangle(0, 190, Wide, 50, <<150, 110, 70>>),
    Fighter(me, "me", 1, SKYBLUE), Fighter(foe, "foe", -1, ORANGE),
    Gauge(me, 10), Gauge(foe, Wide - 10 - Hp * 16),
    IF foe.chain > 1 THEN DrawTextCentered(<<foe.chain, "hit">>, Wide \div 2, 60, 30, RED) ELSE <<>>,
    IF Over THEN DrawTextCentered(IF Won THEN "you win, space to go on" ELSE "you lose, space to go on", Wide \div 2, 100, 20, BLACK) ELSE <<>>
  >>
Sound   == IF me'.hp < me.hp \/ foe'.hp < foe.hp THEN PlayToneEx("noise", 600, 150, 90, 60)
           ELSE IF (me'.act = "block" /\ me'.x # me.x) \/ (foe'.act = "block" /\ foe'.x # foe.x) THEN PlayTone(200, 40) ELSE <<>>
Effects == IF foe'.hp < foe.hp THEN Burst(<<foe'.x * Px + 24, 170>>, 10, WHITE, 200, 300)
           ELSE IF me'.hp < me.hp THEN Shake(6, 200) ELSE <<>>

InTheMat == me.x >= 0 /\ foe.x <= Width /\ me.x < foe.x /\ me.hp \in 0..Hp /\ foe.hp \in 0..Hp
Escapes  == me.chain <= 2 /\ foe.chain <= 2            \* one string of blows is two hits, never an endless stun
=============================================================================
