------------------------------ MODULE Pictures ------------------------------
(***************************************************************************)
(* A picture for each command, 200 by 100. They illustrate the reference,  *)
(* and the tests hold the desktop and the browser to them:                 *)
(*                                                                         *)
(*     make pictures     draws docs/api/*.png, and docs/reference.md       *)
(***************************************************************************)
EXTENDS Studio, Grid

VARIABLE done
Init   == done = FALSE
Next   == done' = TRUE
Window == [title |-> "Pictures", width |-> 200, height |-> 100]
Draw   == ClearBackground(RAYWHITE)

Pictures == [
    ClearBackground |-> ClearBackground(SKYBLUE),
    DrawPixel |-> {DrawPixel(10 + x * 6, 10 + y * 6, DARKBLUE) : x \in 0..30, y \in 0..13},
    DrawLine |-> {DrawLine(20, 50, 180, 10 + 20 * i, DARKBLUE) : i \in 0..4},
    DrawLineEx |-> DrawLineEx(<<20, 80>>, <<180, 20>>, 9, BLUE),
    DrawLineBezier |-> DrawLineBezier(<<20, 80>>, <<180, 20>>, 5, BLUE),
    DrawCircle |-> DrawCircle(100, 50, 38, RED),
    DrawCircleV |-> DrawCircleV(<<100, 50>>, 38, MAROON),
    DrawCircleSector |-> DrawCircleSector(<<100, 50>>, 42, 30, 330, 24, GOLD),
    DrawCircleGradient |-> DrawCircleGradient(100, 50, 42, YELLOW, ORANGE),
    DrawCircleLines |-> DrawCircleLines(100, 50, 38, RED),
    DrawEllipse |-> DrawEllipse(100, 50, 70, 32, VIOLET),
    DrawEllipseLines |-> DrawEllipseLines(100, 50, 70, 32, DARKPURPLE),
    DrawRing |-> DrawRing(<<100, 50>>, 26, 40, -90, 150, 32, LIME),
    DrawRingLines |-> DrawRingLines(<<100, 50>>, 26, 40, -90, 150, 32, DARKGREEN),
    DrawRectangle |-> DrawRectangle(40, 20, 120, 60, MAROON),
    DrawRectangleV |-> DrawRectangleV(<<40, 20>>, <<120, 60>>, BROWN),
    DrawRectangleRec |-> DrawRectangleRec(Rectangle(40, 20, 120, 60), BEIGE),
    DrawRectanglePro |-> DrawRectanglePro(Rectangle(100, 50, 110, 40), <<55, 20>>, 20, ORANGE),
    DrawRectangleGradientV |-> DrawRectangleGradientV(40, 15, 120, 70, SKYBLUE, DARKBLUE),
    DrawRectangleGradientH |-> DrawRectangleGradientH(40, 15, 120, 70, GOLD, RED),
    DrawRectangleLines |-> DrawRectangleLines(40, 20, 120, 60, MAROON),
    DrawRectangleLinesEx |-> DrawRectangleLinesEx(Rectangle(40, 20, 120, 60), 8, MAROON),
    DrawRectangleRounded |-> DrawRectangleRounded(Rectangle(40, 20, 120, 60), 50, 8, GOLD),
    DrawRectangleRoundedLines |-> DrawRectangleRoundedLines(Rectangle(40, 20, 120, 60), 50, 8, BROWN),
    DrawTriangle |-> DrawTriangle(<<100, 12>>, <<50, 88>>, <<150, 88>>, GREEN),
    DrawTriangleLines |-> DrawTriangleLines(<<100, 12>>, <<50, 88>>, <<150, 88>>, DARKGREEN),
    DrawPoly |-> DrawPoly(<<100, 50>>, 6, 42, 0, PURPLE),
    DrawPolyLines |-> DrawPolyLines(<<100, 50>>, 6, 42, 0, DARKPURPLE),
    DrawPolyLinesEx |-> DrawPolyLinesEx(<<100, 50>>, 6, 42, 0, 6, DARKPURPLE),
    DrawText |-> DrawText("score 120", 45, 40, 20, DARKGRAY),
    DrawTextCentered |-> << DrawLine(100, 0, 100, 100, PINK), DrawTextCentered("game over", 100, 40, 20, DARKGRAY) >>,
    DrawTexture |-> DrawTexture("slime.png", 68, 42, WHITE),
    DrawTextureV |-> DrawTextureV("slime.png", <<68, 42>>, SKYBLUE),
    DrawTextureEx |-> DrawTextureEx("slime.png", <<30, 20>>, 8, 220, WHITE),
    DrawTextureRec |-> << DrawTextureRec("slime.png", SheetRec(1, 4, 16, 16), <<70, 42>>, WHITE),
                          DrawTextureRec("slime.png", Rectangle(16, 0, -16, 16), <<110, 42>>, WHITE) >>,
    DrawTexturePro |-> DrawTexturePro("slime.png", SheetRec(3, 4, 16, 16), Rectangle(100, 50, 80, 80), <<40, 40>>, -15, WHITE),
    DrawTiles |-> DrawTiles("slime.png", 4, 16, <<"a b c d a b", " d c b a d ", "a b c d a b">>,
                            [a |-> 0, b |-> 1, c |-> 2, d |-> 3]),
    Mode2D |-> Mode2D(Camera2D(<<100, 50>>, <<20, 10>>, 15, 300),
                      << DrawRectangle(0, 0, 40, 20, LIME), DrawText("near", 9, 6, 10, WHITE) >>),
    ScissorMode |-> ScissorMode(30, 25, 140, 50, DrawCircle(100, 50, 60, RED)) ]
=============================================================================
