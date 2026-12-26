------------------------------ MODULE Breakout ------------------------------
EXTENDS Studio

CONSTANTS W, H,
          Cols, Rows,        \* of bricks
          BrickH, Top,       \* brick height, and the gap above them
          PadW, Ball, Speed, Lives

VARIABLES pad,       \* left edge of the paddle
          ball,      \* [x, y, dx, dy]
          bricks,    \* the set of <<col, row>> still standing
          lives, phase
vars == <<pad, ball, bricks, lives, phase>>

Window == [title |-> "Breakout", width |-> W, height |-> H]
BrickW == W \div Cols
PadY   == H - 3 * Ball
Wall   == {<<c, r>> : c \in 0..Cols-1, r \in 0..Rows-1}   \* see "Three tips" in the README
Resting(p) == [x |-> p + (PadW - Ball) \div 2, y |-> PadY - Ball, dx |-> 0, dy |-> 0]

Init ==
    /\ pad = (W - PadW) \div 2
    /\ ball = Resting(pad)
    /\ bricks = Wall
    /\ lives = Lives
    /\ phase = "ready"

-----------------------------------------------------------------------------
Hit(x, y) == {b \in bricks :
    Overlap(x, y, Ball, Ball, b[1] * BrickW, Top + b[2] * BrickH, BrickW, BrickH)}

Steer(keys) ==
    pad' = Clamp(pad + (IF "right" \in keys THEN Speed + 2 ELSE 0)
                     - (IF "left" \in keys THEN Speed + 2 ELSE 0), 0, W - PadW)

Ready(taps) ==
    /\ phase = "ready"
    /\ IF "space" \in taps
       THEN /\ \E dx \in {-Speed, Speed} : ball' = [Resting(pad') EXCEPT !.dx = dx, !.dy = -Speed]
            /\ phase' = "fly"
       ELSE ball' = Resting(pad') /\ UNCHANGED phase
    /\ UNCHANGED <<bricks, lives>>

\* Where on the paddle the ball lands decides the angle it leaves at.
Aim(x) == LET off == (x + Ball \div 2) - (pad' + PadW \div 2)
          IN  Clamp((off * Speed * 2) \div PadW, -Speed, Speed)

Fly ==
    /\ phase = "fly"
    /\ LET x     == Clamp(ball.x + ball.dx, 0, W - Ball)
           y     == Max(ball.y + ball.dy, 0)
           onPad == ball.dy > 0 /\ Overlap(x, y, Ball, Ball, pad', PadY, PadW, Ball)
           hit   == Hit(x, y)
           \* Would we have hit without moving sideways? Then it was the top or bottom.
           flat  == hit # {} /\ Hit(ball.x, y) # {}
           dx    == IF onPad THEN Aim(x)
                    ELSE IF x \in {0, W - Ball} \/ (hit # {} /\ ~flat) THEN -ball.dx ELSE ball.dx
           dy    == IF onPad THEN -Abs(ball.dy)
                    ELSE IF y = 0 THEN Abs(ball.dy)
                    ELSE IF flat THEN -ball.dy ELSE ball.dy
       IN  /\ bricks' = bricks \ hit
           /\ IF y > H
              THEN /\ lives' = lives - 1
                   /\ phase' = IF lives = 1 THEN "lost" ELSE "ready"
                   /\ ball' = Resting(pad')
              ELSE /\ ball' = [x |-> x, y |-> y, dx |-> dx, dy |-> dy]
                   /\ phase' = IF bricks' = {} THEN "won" ELSE "fly"
                   /\ UNCHANGED lives

Over(taps) ==
    /\ phase \in {"won", "lost"}
    /\ IF "space" \in taps
       THEN /\ bricks' = Wall /\ lives' = Lives /\ phase' = "ready"
            /\ ball' = Resting(pad')
       ELSE UNCHANGED <<bricks, lives, phase, ball>>

Next ==
    \E keys \in Held({"left", "right"}), taps \in Tapped({"space"}) :
        /\ Steer(keys)
        /\ Ready(taps) \/ Fly \/ Over(taps)

Spec == Init /\ [][Next]_vars

-----------------------------------------------------------------------------
Palette == <<"red", "orange", "gold", "lime", "skyblue", "violet">>

Message ==
    CASE phase = "ready" -> "space to launch"
      [] phase = "won"   -> "you win! space to play again"
      [] phase = "lost"  -> "game over, space to try again"
      [] OTHER           -> ""

Draw == <<
    Clear(<<20, 18, 34>>),
    {Pill(b[1] * BrickW + 2, Top + b[2] * BrickH + 2, BrickW - 4, BrickH - 4, 30,
          Palette[(b[2] % Len(Palette)) + 1]) : b \in bricks},
    Pill(pad, PadY, PadW, Ball, 100, "raywhite"),
    Circle(ball.x + Ball \div 2, ball.y + Ball \div 2, Ball \div 2, "yellow"),
    {Circle(16 + 18 * i, 16, 5, "red") : i \in 0..(lives - 1)},
    Label(Message, W \div 2, H \div 2 + 20, 20, "lightgray")
  >>

Sound ==
    IF bricks' # bricks THEN Beep(500 + 12 * Cardinality(Wall \ bricks), 60)
    ELSE IF lives' < lives THEN Beep(130, 400)
    ELSE IF phase = "fly" /\ ball'.dy # ball.dy THEN Beep(300, 40)
    ELSE <<>>

-----------------------------------------------------------------------------
PadOnScreen  == pad \in 0..(W - PadW)
BallOnScreen == ball.x \in 0..(W - Ball) /\ ball.y \in 0..H
LivesMakeSense == lives \in 0..Lives /\ (lives = 0 <=> phase = "lost")
WonMeansClear  == phase = "won" <=> bricks = {}
=============================================================================
