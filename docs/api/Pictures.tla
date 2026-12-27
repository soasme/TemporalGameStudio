------------------------------ MODULE Pictures ------------------------------
(***************************************************************************)
(* A picture for each command, 200 by 100. They illustrate the reference,  *)
(* and the tests hold the desktop and the browser to them:                 *)
(*                                                                         *)
(*     make pictures     draws docs/api/*.png, and docs/reference.md       *)
(***************************************************************************)
EXTENDS Kit

VARIABLE done
Init   == done = FALSE
Next   == done' = TRUE
Window == [title |-> "Pictures", width |-> 200, height |-> 100]
Draw   == ClearBackground(RAYWHITE)

\* What looks at the pictures of space.
Eye == Camera3D(<<300, 260, 400>>, <<0, 40, 0>>, <<0, 1, 0>>, 40, CAMERA_PERSPECTIVE)
InSpace(frame) == Mode3D(Eye, <<DrawGrid(6, 100), frame>>)
\* Scenery is for a window of 640 by 360.
Small(frame) == Mode2D(Camera2D(<<0, 0>>, <<0, 0>>, 0, 31), frame)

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
    DrawPixels |-> LET Bug == << "..k...k..", "...kkk...", "..ggggg..", ".gwkgwkg.", ".ggggggg.", "..ggggg..", ".k.k.k.k." >>
                       Hue == [g |-> LIME, k |-> DARKGREEN, w |-> WHITE]
                   IN  << DrawPixels(Bug, 20, 22, 8, Hue), DrawPixels(Bug, 120, 36, -4, [Hue EXCEPT !.g = ORANGE]) >>,
    Mode2D |-> Mode2D(Camera2D(<<100, 50>>, <<20, 10>>, 15, 300),
                      << DrawRectangle(0, 0, 40, 20, LIME), DrawText("near", 9, 6, 10, WHITE) >>),
    ScissorMode |-> ScissorMode(30, 25, 140, 50, DrawCircle(100, 50, 60, RED)),
    Mode3D |-> Mode3D(Camera3D(<<300, 260, 400>>, <<0, 40, 0>>, <<0, 1, 0>>, 40, CAMERA_PERSPECTIVE),
                      << DrawGrid(6, 100), DrawCube(<<-80, 50, 0>>, 100, 100, 100, RED), DrawSphere(<<80, 50, 0>>, 50, GOLD) >>),
    SmoothMode3D |-> SmoothMode3D("eye", 200, Camera3D(<<0, 500, 1>>, <<0, 0, 0>>, <<0, 1, 0>>, 400, CAMERA_ORTHOGRAPHIC),
                                  << DrawGrid(6, 100), DrawCube(<<0, 50, 0>>, 100, 100, 100, RED) >>),
    Turn3D |-> InSpace(Turn3D(<<0, 0, 0>>, <<0, 0, 1>>, 30, DrawCube(<<0, 60, 0>>, 80, 120, 80, ORANGE))),
    DrawLine3D |-> InSpace(DrawLine3D(<<-200, 0, 0>>, <<150, 150, 0>>, RED)),
    DrawTriangle3D |-> InSpace(DrawTriangle3D(<<-100, 0, 0>>, <<100, 0, 0>>, <<0, 150, -50>>, VIOLET)),
    DrawPlane |-> InSpace(DrawPlane(<<0, 0, 0>>, <<300, 200>>, LIME)),
    DrawCube |-> InSpace(DrawCube(<<0, 50, 0>>, 150, 100, 100, RED)),
    DrawCubeV |-> InSpace(DrawCubeV(<<0, 50, 0>>, <<100, 100, 150>>, BLUE)),
    DrawCubeWires |-> InSpace(DrawCubeWires(<<0, 50, 0>>, 150, 100, 100, MAROON)),
    DrawCubeWiresV |-> InSpace(DrawCubeWiresV(<<0, 50, 0>>, <<100, 100, 150>>, DARKBLUE)),
    DrawSphere |-> InSpace(DrawSphere(<<0, 70, 0>>, 70, GOLD)),
    DrawCylinder |-> InSpace(<< DrawCylinder(<<-90, 0, 0>>, 40, 40, 100, 16, SKYBLUE), DrawCylinder(<<80, 0, 0>>, 0, 60, 120, 16, PURPLE) >>),
    DrawGrid |-> Mode3D(Eye, DrawGrid(6, 100)),
    DrawBillboard |-> InSpace(DrawBillboard(Eye, "slime.png", <<0, 60, 0>>, 80, WHITE)),
    DrawModel |-> InSpace(DrawModel("tree.obj", <<0, 0, 0>>, 100, GREEN)),
    DrawModelEx |-> InSpace(DrawModelEx("tree.obj", <<0, 0, 0>>, <<0, 1, 0>>, 45, <<100, 60, 100>>, LIME)),
    Things |-> [i \in 1..28 |-> DrawThing(<<"coin", "gem", "heart", "hollow", "star", "key", "potion", "bomb", "chest", "opened", "crate", "skull", "flag", "tree", "bush", "torch", "slime", "bat", "brute", "ghost", "turret", "sword", "shield", "arrow", "door", "ship", "car", "fish">>[i], 14 + 28 * ((i - 1) % 7), 14 + 24 * ((i - 1) \div 7), 2)],
    DrawThing |-> <<DrawThing("bat", 60, 50, 6), DrawThing("car", 145, 50, -5)>>,
    DrawShape |-> <<DrawShape("brute", 60, 50, 6, DARKBLUE), DrawShape("key", 145, 50, 5, ORANGE)>>,
    DrawHero |-> [i \in 1..5 |-> DrawHero(37 * i - 10, 68, IF i = 5 THEN -1 ELSE 1, <<"stand", "run1", "run2", "jump", "hurt">>[i])],
    DrawHeroShape |-> <<DrawHeroShape(90, 68, 1, "run1", LIGHTGRAY), DrawHero(110, 68, 1, "run1")>>,
    DrawMan |-> <<DrawMan(Man(50, 33), 1, 0), DrawMan(Man(120, 33), -1, 5), DrawRectangleLines(120, 33, 24, 34, RED)>>,
    Man |-> DrawRectangleRec(Man(88, 33), BLUE),
    Meadow |-> Small(Meadow),
    Night |-> Small(Night),
    Room |-> Small(Room),
    Field |-> Small(Field),
    Space |-> Small(Space),
    DrawSolids |-> DrawSolids({Rectangle(0, 70, 200, 30), Rectangle(120, 35, 50, 12)}),
    DrawBar |-> DrawBar(20, 42, 160, 16, 60, 100, RED),
    DrawHearts |-> DrawHearts(40, 40, 3, 4),
    Say |-> Small(<<Meadow, Say("jump over the bomb")>>) ]
=============================================================================
