-------------------------------- MODULE Pong --------------------------------
(* You are the left paddle. First to Goal wins. *)
EXTENDS Studio

CONSTANTS W, H, PaddleH, Ball, Speed, Goal

VARIABLES left, right,   \* the top of each paddle
          ball,          \* [x, y, dx, dy]
          score,         \* <<you, them>>
          phase          \* "serve", "rally" or "over"
vars == <<left, right, ball, score, phase>>

Window == [title |-> "Pong", width |-> W, height |-> H]
Thick  == Ball
Keys   == {"up", "down"}

Centre(dx, dy) == [x |-> (W - Ball) \div 2, y |-> (H - Ball) \div 2, dx |-> dx, dy |-> dy]

Init ==
    /\ left = (H - PaddleH) \div 2
    /\ right = (H - PaddleH) \div 2
    /\ ball = Centre(0, 0)
    /\ score = <<0, 0>>
    /\ phase = "serve"

-----------------------------------------------------------------------------
Slide(paddle, by) == Clamp(paddle + by, 0, H - PaddleH)

MyMove(keys) ==
    (IF "down" \in keys THEN Speed ELSE 0) - (IF "up" \in keys THEN Speed ELSE 0)

\* The opponent follows the ball, a little slower than you can.
TheirMove ==
    LET gap == (ball.y + Ball \div 2) - (right + PaddleH \div 2)
        top == Max(1, (Speed * 2) \div 3)
    IN  Clamp(gap, -top, top)

Paddles(keys) ==
    /\ left' = Slide(left, MyMove(keys))
    /\ right' = Slide(right, TheirMove)

\* Nobody knows which way the serve goes: TLC tries all four, the runtime rolls dice.
Serve(taps) ==
    /\ phase = "serve"
    /\ IF "space" \in taps
       THEN /\ \E dx, dy \in {-Speed, Speed} : ball' = Centre(dx, dy)
            /\ phase' = "rally"
       ELSE UNCHANGED <<ball, phase>>
    /\ UNCHANGED score

Touches(paddleX, paddleY, x, y) ==
    CheckCollisionRecs(Rectangle(paddleX, paddleY, Thick, PaddleH), Rectangle(x, y, Ball, Ball))

Rally ==
    /\ phase = "rally"
    /\ LET x  == ball.x + ball.dx
           y  == Clamp(ball.y + ball.dy, 0, H - Ball)
           dy == IF y \in {0, H - Ball} THEN -ball.dy ELSE ball.dy
           dx == IF Touches(0, left', x, y) THEN Abs(ball.dx)
                 ELSE IF Touches(W - Thick, right', x, y) THEN -Abs(ball.dx)
                 ELSE ball.dx
       IN  IF x + Ball <= 0 \/ x >= W
           THEN LET new == IF x >= W THEN [score EXCEPT ![1] = @ + 1]
                                     ELSE [score EXCEPT ![2] = @ + 1]
                IN  /\ score' = new
                    /\ ball' = Centre(0, 0)
                    /\ phase' = IF Goal \in Range(new) THEN "over" ELSE "serve"
           ELSE /\ ball' = [x |-> x, y |-> y, dx |-> dx, dy |-> dy]
                /\ UNCHANGED <<score, phase>>

Restart(taps) ==
    /\ phase = "over"
    /\ IF "space" \in taps
       THEN phase' = "serve" /\ score' = <<0, 0>>
       ELSE UNCHANGED <<phase, score>>
    /\ UNCHANGED ball

Next ==
    \E keys \in KeysDown(Keys), taps \in KeysPressed({"space"}) :
        /\ Paddles(keys)
        /\ Serve(taps) \/ Rally \/ Restart(taps)

Spec == Init /\ [][Next]_vars

-----------------------------------------------------------------------------
Message ==
    CASE phase = "serve" -> "space to serve"
      [] phase = "over"  -> IF score[1] = Goal THEN "you win!" ELSE "you lose"
      [] OTHER           -> ""

Draw == <<
    ClearBackground(<<18, 20, 28>>),
    {DrawRectangle(W \div 2 - 1, y * 24, 2, 12, <<60, 64, 80>>) : y \in 0..(H \div 24)},
    DrawTextCentered(score[1], W \div 4, 20, 40, <<110, 116, 140>>),
    DrawTextCentered(score[2], (3 * W) \div 4, 20, 40, <<110, 116, 140>>),
    DrawRectangle(0, left, Thick, PaddleH, SKYBLUE),
    DrawRectangle(W - Thick, right, Thick, PaddleH, ORANGE),
    DrawRectangle(ball.x, ball.y, Ball, Ball, RAYWHITE),
    DrawTextCentered(Message, W \div 2, H - 60, 20, RAYWHITE)
  >>

Sound ==
    IF score' # score THEN PlayTone(160, 300)
    ELSE IF phase = "rally" /\ ball'.dx # ball.dx THEN PlayTone(520, 60)
    ELSE IF phase = "rally" /\ ball'.dy # ball.dy THEN PlayTone(390, 40)
    ELSE <<>>

Effects ==
    IF score' # score THEN Shake(6, 250)
    ELSE IF phase = "rally" /\ ball'.dx # ball.dx
         THEN Burst(<<ball'.x + Ball \div 2, ball'.y + Ball \div 2>>, 10, RAYWHITE, 140, 300)
    ELSE <<>>

-----------------------------------------------------------------------------
PaddlesOnCourt == left \in 0..(H - PaddleH) /\ right \in 0..(H - PaddleH)
BallOnCourt    == ball.x \in (-Ball)..W /\ ball.y \in 0..(H - Ball)
FairScore      == score[1] <= Goal /\ score[2] <= Goal /\ score # <<Goal, Goal>>
=============================================================================
