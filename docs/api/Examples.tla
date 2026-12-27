------------------------------ MODULE Examples ------------------------------
(* What the reference says the functions give, for the checker to confirm.  *)
EXTENDS Studio, Grid, Physics, Kit

VARIABLE done
Init == done = FALSE
Next == done' = TRUE

ASSUME KeysDown({"up", "down"}) = {{}, {"up"}, {"down"}, {"up", "down"}}
ASSUME KeysPressed({"space"}) = {{}, {"space"}}
ASSUME OneAtATime({"up", "down"}) = {{}, {"up"}, {"down"}}
ASSUME <<639, 479>> \in MousePosition(640, 480)
ASSUME Vector2(3, 4) = <<3, 4>>
ASSUME Rectangle(1, 2, 30, 40) = [x |-> 1, y |-> 2, width |-> 30, height |-> 40]
ASSUME SheetRec(5, 4, 16, 16) = Rectangle(16, 16, 16, 16)
ASSUME Vector3(1, 2, 3) = <<1, 2, 3>>
ASSUME Vector3Add(<<1, 2, 3>>, <<10, 20, 30>>) = <<11, 22, 33>>
ASSUME CAMERA_PERSPECTIVE = 0
ASSUME CAMERA_ORTHOGRAPHIC = 1
ASSUME MidiNote(69) = 440
ASSUME MidiNote(60) = 261
ASSUME Min(3, 5) = 3
ASSUME Max(3, 5) = 5
ASSUME Abs(-4) = 4
ASSUME Sign(-4) = -1
ASSUME Clamp(12, 0, 10) = 10
ASSUME Wrap(12, 0, 10) = 2
ASSUME Wrap(-1, 0, 10) = 9
ASSUME Lerp(100, 200, 25) = 125
ASSUME Range(<<5, 7, 5>>) = {5, 7}
ASSUME Vector2Add(<<1, 2>>, <<10, 20>>) = <<11, 22>>
ASSUME Vector2Subtract(<<11, 22>>, <<1, 2>>) = <<10, 20>>
ASSUME Vector2Scale(<<1, 2>>, 5) = <<5, 10>>
ASSUME CheckCollisionRecs(Rectangle(0, 0, 10, 10), Rectangle(9, 9, 10, 10)) = TRUE
ASSUME CheckCollisionRecs(Rectangle(0, 0, 10, 10), Rectangle(10, 0, 10, 10)) = FALSE
ASSUME CheckCollisionPointRec(<<9, 9>>, Rectangle(0, 0, 10, 10)) = TRUE
ASSUME CheckCollisionPointRec(<<10, 9>>, Rectangle(0, 0, 10, 10)) = FALSE
ASSUME CheckCollisionPointCircle(<<3, 4>>, <<0, 0>>, 5) = TRUE
ASSUME CheckCollisionCircles(<<0, 0>>, 5, <<10, 0>>, 5) = TRUE
ASSUME CheckCollisionCircleRec(<<0, 0>>, 5, Rectangle(4, 4, 9, 9)) = FALSE
ASSUME GetCollisionRec(Rectangle(0, 0, 10, 10), Rectangle(6, 7, 10, 10)) = Rectangle(6, 7, 4, 3)
ASSUME Cells(2, 2) = {<<1, 1>>, <<1, 2>>, <<2, 1>>, <<2, 2>>}
ASSUME CellsWith(<<"#.#", "@.*">>, {".", "@"}) = {<<2, 1>>, <<1, 2>>, <<2, 2>>}
ASSUME Toward["left"] = <<-1, 0>>
ASSUME Beside(<<5, 5>>) = {<<4, 5>>, <<6, 5>>, <<5, 4>>, <<5, 6>>}
ASSUME Cardinality(Around(<<5, 5>>)) = 8
ASSUME Steps(<<1, 1>>, <<3, 4>>) = 5
ASSUME Reachable({<<1, 1>>}, CellsWith(<<"..#.">>, {"."})) = {<<1, 1>>, <<2, 1>>}
ASSUME CellRec(<<3, 1>>, 16) = Rectangle(32, 0, 16, 16)
ASSUME CellAt(<<33, 5>>, 16) = <<3, 1>>
ASSUME CellsUnder(Rectangle(10, 0, 10, 10), 16) = {<<1, 1>>, <<2, 1>>}
ASSUME MoveX(Rectangle(0, 0, 10, 10), 50, {Rectangle(30, 0, 5, 10)}) = Rectangle(20, 0, 10, 10)
ASSUME MoveY(Rectangle(0, 0, 10, 10), 50, {}) = Rectangle(0, 50, 10, 10)
ASSUME Move(Rectangle(0, 0, 10, 10), <<5, 9>>, {Rectangle(0, 12, 99, 9)}) = Rectangle(5, 2, 10, 10)
ASSUME Overlaps(Rectangle(0, 0, 10, 10), {Rectangle(5, 5, 9, 9)}) = TRUE
ASSUME OnFloor(Rectangle(0, 0, 10, 10), {Rectangle(0, 10, 99, 9)}) = TRUE
ASSUME Axis({"left"}, "left", "right") = -1
ASSUME One(3 > 2) = 1
ASSUME Approach(10, 0, 3) = 7
ASSUME Approach(1, 0, 3) = 0
ASSUME Sin(30) = 500
ASSUME Cos(180) = -1000
ASSUME Polar(<<100, 100>>, 90, 50) = <<100, 150>>
ASSUME Sqrt(17) = 4
ASSUME Distance(<<0, 0>>, <<3, 4>>) = 5
ASSUME StepTo(<<0, 0>>, <<30, 40>>, 10) = <<6, 8>>
ASSUME StepTo(<<0, 0>>, <<3, 4>>, 10) = <<3, 4>>
ASSUME EaseOut(0, 100, 1, 4) = 43
ASSUME EaseOut(0, 100, 2, 4) = 75
ASSUME EaseOut(0, 100, 3, 4) = 93
ASSUME EaseOut(0, 100, 4, 4) = 100
ASSUME EaseIn(0, 100, 1, 4) = 6
ASSUME EaseIn(0, 100, 2, 4) = 25
ASSUME EaseIn(0, 100, 3, 4) = 56
ASSUME EaseIn(0, 100, 4, 4) = 100
ASSUME EaseBoth(0, 100, 1, 4) = 12
ASSUME EaseBoth(0, 100, 2, 4) = 50
ASSUME EaseBoth(0, 100, 3, 4) = 87
ASSUME EaseBoth(0, 100, 4, 4) = 100
ASSUME EaseBack(0, 100, 4, 4) = 100
ASSUME Scatter(1) = 9
ASSUME Scatter(2) = 27
ASSUME Scatter(3) = 67
ASSUME Paint["w"] = WHITE
=============================================================================
