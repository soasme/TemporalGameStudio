<!-- Made by  make pictures  from src/*.tla and docs/api/. Do not edit it here. -->
# Reference

Everything a spec can use, besides what TLA+ has. The names are
[raylib's](https://www.raylib.com/cheatsheet/cheatsheet.html), with its arguments in its order. TLA+ has integers
only, so where raylib has a float, lengths are whole pixels, angles are whole
degrees, and scale, zoom, roundness and amount are in percent.

The pictures are drawn by the code beside them, and what is after `\*` is checked, each time
the tests run.

- [Input](#input): [KeysDown](#keysdown), [KeysPressed](#keyspressed), [OneAtATime](#oneatatime), [MousePosition](#mouseposition)
- [Structures and colours](#structures-and-colours): [Vector2](#vector2), [Rectangle](#rectangle), [Camera2D](#camera2d)
- [Drawing](#drawing): [ClearBackground](#clearbackground), [DrawPixel](#drawpixel), [DrawLine](#drawline), [DrawLineEx](#drawlineex), [DrawLineBezier](#drawlinebezier), [DrawCircle](#drawcircle), [DrawCircleV](#drawcirclev), [DrawCircleSector](#drawcirclesector), [DrawCircleGradient](#drawcirclegradient), [DrawCircleLines](#drawcirclelines), [DrawEllipse](#drawellipse), [DrawEllipseLines](#drawellipselines), [DrawRing](#drawring), [DrawRingLines](#drawringlines), [DrawRectangle](#drawrectangle), [DrawRectangleV](#drawrectanglev), [DrawRectangleRec](#drawrectanglerec), [DrawRectanglePro](#drawrectanglepro), [DrawRectangleGradientV](#drawrectanglegradientv), [DrawRectangleGradientH](#drawrectanglegradienth), [DrawRectangleLines](#drawrectanglelines), [DrawRectangleLinesEx](#drawrectanglelinesex), [DrawRectangleRounded](#drawrectanglerounded), [DrawRectangleRoundedLines](#drawrectangleroundedlines), [DrawTriangle](#drawtriangle), [DrawTriangleLines](#drawtrianglelines), [DrawPoly](#drawpoly), [DrawPolyLines](#drawpolylines), [DrawPolyLinesEx](#drawpolylinesex), [DrawText](#drawtext), [DrawFPS](#drawfps), [DrawTextCentered](#drawtextcentered), [DrawTexture](#drawtexture), [DrawTextureV](#drawtexturev), [DrawTextureEx](#drawtextureex), [DrawTextureRec](#drawtexturerec), [DrawTexturePro](#drawtexturepro), [DrawPixels](#drawpixels), [Mode2D](#mode2d), [ScissorMode](#scissormode)
- [Drawing in space](#drawing-in-space): [Vector3](#vector3), [Vector3Add](#vector3add), [CAMERA_PERSPECTIVE](#camera_perspective), [CAMERA_ORTHOGRAPHIC](#camera_orthographic), [Camera3D](#camera3d), [Mode3D](#mode3d), [SmoothMode3D](#smoothmode3d), [Turn3D](#turn3d), [DrawLine3D](#drawline3d), [DrawTriangle3D](#drawtriangle3d), [DrawPlane](#drawplane), [DrawCube](#drawcube), [DrawCubeV](#drawcubev), [DrawCubeWires](#drawcubewires), [DrawCubeWiresV](#drawcubewiresv), [DrawSphere](#drawsphere), [DrawCylinder](#drawcylinder), [DrawGrid](#drawgrid), [DrawBillboard](#drawbillboard), [DrawModel](#drawmodel), [DrawModelEx](#drawmodelex)
- [Sound](#sound): [PlaySound](#playsound), [PlayTone](#playtone), [SetSoundVolume](#setsoundvolume), [SetSoundPitch](#setsoundpitch), [SetSoundPan](#setsoundpan), [PlayToneEx](#playtoneex)
- [Music](#music): [PlayMusicStream](#playmusicstream), [SetMusicVolume](#setmusicvolume), [PlayTune](#playtune), [MidiNote](#midinote)
- [Effects and animation](#effects-and-animation): [Smooth](#smooth), [Animation](#animation), [SheetRec](#sheetrec), [Burst](#burst), [Shake](#shake), [Flash](#flash)
- [Numbers and vectors](#numbers-and-vectors): [Min](#min), [Max](#max), [Abs](#abs), [Sign](#sign), [Clamp](#clamp), [Wrap](#wrap), [Lerp](#lerp), [Range](#range), [Vector2Add](#vector2add), [Vector2Subtract](#vector2subtract), [Vector2Scale](#vector2scale)
- [Collisions](#collisions): [CheckCollisionRecs](#checkcollisionrecs), [CheckCollisionPointRec](#checkcollisionpointrec), [CheckCollisionPointCircle](#checkcollisionpointcircle), [CheckCollisionCircles](#checkcollisioncircles), [CheckCollisionCircleRec](#checkcollisioncirclerec), [GetCollisionRec](#getcollisionrec)
- [Cells and levels](#cells-and-levels) (Grid): [Cells](#cells), [CellsWith](#cellswith), [Toward](#toward), [Beside](#beside), [Around](#around), [Steps](#steps), [Reachable](#reachable)
- [Between cells and pixels](#between-cells-and-pixels) (Grid): [CellRec](#cellrec), [CellAt](#cellat), [CellsUnder](#cellsunder), [DrawTiles](#drawtiles)
- [Moving among solids](#moving-among-solids) (Physics): [MoveX](#movex), [MoveY](#movey), [Move](#move), [Overlaps](#overlaps), [OnFloor](#onfloor)
- [Feel in whole numbers](#feel-in-whole-numbers) (Kit): [Axis](#axis), [One](#one), [Approach](#approach), [Sin](#sin), [Cos](#cos), [Polar](#polar), [Sqrt](#sqrt), [Distance](#distance), [StepTo](#stepto), [EaseOut](#easeout), [EaseIn](#easein), [EaseBoth](#easeboth), [EaseBack](#easeback), [Scatter](#scatter)
- [Pictures to begin with](#pictures-to-begin-with) (Kit): [Paint](#paint), [Things](#things), [DrawThing](#drawthing), [DrawShape](#drawshape), [DrawHero](#drawhero), [DrawHeroShape](#drawheroshape), [Man](#man), [DrawMan](#drawman)
- [Scenery and gauges](#scenery-and-gauges) (Kit): [Meadow](#meadow), [Night](#night), [Room](#room), [Field](#field), [Space](#space), [DrawSolids](#drawsolids), [DrawBar](#drawbar), [DrawHearts](#drawhearts), [Say](#say)

## Input

raylib asks "is this key down?"; a spec asks which player it has:

```tla
Next == \E down \in KeysDown({"left", "right"}) : Tick(down)
```

To a model checker that means "any player": it tries every combination of
keys on every tick. When you play, the runtime makes each of these sets a
singleton holding what the player is actually doing.

### KeysDown

```tla
KeysDown(keys)
```

IsKeyDown: which of these keys are held now.

```tla
KeysDown({"up", "down"})   \* {{}, {"up"}, {"down"}, {"up", "down"}}
```

### KeysPressed

```tla
KeysPressed(keys)
```

IsKeyPressed: which of them went down since the last tick.

```tla
KeysPressed({"space"})   \* {{}, {"space"}}
```

### OneAtATime

```tla
OneAtATime(keys)
```

A player who never presses two at once; quicker for a checker to search.

```tla
OneAtATime({"up", "down"})   \* {{}, {"up"}, {"down"}}
```

### MousePosition

```tla
MousePosition(width, height)
```

GetMousePosition: where the mouse is in a window of this size, as &lt;&lt;x, y>>.

```tla
<<639, 479>> \in MousePosition(640, 480)
```

## Structures and colours

raylib's structures and colours. A colour may also be &lt;&lt;r, g, b>> or
&lt;&lt;r, g, b, a>>, each from 0 to 255.

| | | | | |
|-|-|-|-|-|
| `LIGHTGRAY` #C8C8C8 | `GRAY` #828282 | `DARKGRAY` #505050 | `YELLOW` #FDF900 | `GOLD` #FFCB00 |
| `ORANGE` #FFA100 | `PINK` #FF6DC2 | `RED` #E62937 | `MAROON` #BE2137 | `GREEN` #00E430 |
| `LIME` #009E2F | `DARKGREEN` #00752C | `SKYBLUE` #66BFFF | `BLUE` #0079F1 | `DARKBLUE` #0052AC |
| `PURPLE` #C87AFF | `VIOLET` #873CBE | `DARKPURPLE` #701F7E | `BEIGE` #D3B083 | `BROWN` #7F6A4F |
| `DARKBROWN` #4C3F2F | `WHITE` #FFFFFF | `BLACK` #000000 | `BLANK` (clear) | `MAGENTA` #FF00FF |
| `RAYWHITE` #F5F5F5 |  |  |  |  |

### Vector2

```tla
Vector2(x, y)
```

A point, or a distance.

```tla
Vector2(3, 4)   \* <<3, 4>>
```

### Rectangle

```tla
Rectangle(x, y, width, height)
```

By its top left corner and its size.

```tla
Rectangle(1, 2, 30, 40)   \* [x |-> 1, y |-> 2, width |-> 30, height |-> 40]
```

### Camera2D

```tla
Camera2D(offset, target, rotation, zoom)
```

For Mode2D: the point `target` of the world is shown at the point `offset` of the window.

## Drawing

Define Draw as a frame, which is one of
- a command, as below
- a sequence of frames, drawn in order
- a set of frames, drawn in no particular order
A texture is the name of a picture's file, beside the spec. The text of
DrawText may be any value: DrawText(&lt;&lt;"score", n>>, ...) is score 7. What raylib puts between a Begin and an End
is here a frame within a frame.

### ClearBackground

```tla
ClearBackground(color)
```

Fill the window. Every frame begins with this.

```tla
ClearBackground(SKYBLUE)
```

![ClearBackground](api/ClearBackground.png)

### DrawPixel

```tla
DrawPixel(posX, posY, color)
```

One pixel.

```tla
{DrawPixel(10 + x * 6, 10 + y * 6, DARKBLUE) : x \in 0..30, y \in 0..13}
```

![DrawPixel](api/DrawPixel.png)

### DrawLine

```tla
DrawLine(startPosX, startPosY, endPosX, endPosY, color)
```

A line, one pixel thick.

```tla
{DrawLine(20, 50, 180, 10 + 20 * i, DARKBLUE) : i \in 0..4}
```

![DrawLine](api/DrawLine.png)

### DrawLineEx

```tla
DrawLineEx(startPos, endPos, thick, color)
```

A line, `thick` pixels thick.

```tla
DrawLineEx(<<20, 80>>, <<180, 20>>, 9, BLUE)
```

![DrawLineEx](api/DrawLineEx.png)

### DrawLineBezier

```tla
DrawLineBezier(startPos, endPos, thick, color)
```

A line that eases out of one point and into the other.

```tla
DrawLineBezier(<<20, 80>>, <<180, 20>>, 5, BLUE)
```

![DrawLineBezier](api/DrawLineBezier.png)

### DrawCircle

```tla
DrawCircle(centerX, centerY, radius, color)
```

A filled circle.

```tla
DrawCircle(100, 50, 38, RED)
```

![DrawCircle](api/DrawCircle.png)

### DrawCircleV

```tla
DrawCircleV(center, radius, color)
```

The same, with the centre as a point.

```tla
DrawCircleV(<<100, 50>>, 38, MAROON)
```

![DrawCircleV](api/DrawCircleV.png)

### DrawCircleSector

```tla
DrawCircleSector(center, radius, startAngle, endAngle, segments, color)
```

A slice of a circle. Angles go clockwise from three o'clock.

```tla
DrawCircleSector(<<100, 50>>, 42, 30, 330, 24, GOLD)
```

![DrawCircleSector](api/DrawCircleSector.png)

### DrawCircleGradient

```tla
DrawCircleGradient(centerX, centerY, radius, inner, outer)
```

A circle that goes from one colour at its centre to another at its edge.

```tla
DrawCircleGradient(100, 50, 42, YELLOW, ORANGE)
```

![DrawCircleGradient](api/DrawCircleGradient.png)

### DrawCircleLines

```tla
DrawCircleLines(centerX, centerY, radius, color)
```

The outline of a circle.

```tla
DrawCircleLines(100, 50, 38, RED)
```

![DrawCircleLines](api/DrawCircleLines.png)

### DrawEllipse

```tla
DrawEllipse(centerX, centerY, radiusH, radiusV, color)
```

A filled ellipse, by its half width and half height.

```tla
DrawEllipse(100, 50, 70, 32, VIOLET)
```

![DrawEllipse](api/DrawEllipse.png)

### DrawEllipseLines

```tla
DrawEllipseLines(centerX, centerY, radiusH, radiusV, color)
```

The outline of an ellipse.

```tla
DrawEllipseLines(100, 50, 70, 32, DARKPURPLE)
```

![DrawEllipseLines](api/DrawEllipseLines.png)

### DrawRing

```tla
DrawRing(center, innerRadius, outerRadius, startAngle, endAngle, segments, color)
```

A ring, or a part of one: good for a gauge.

```tla
DrawRing(<<100, 50>>, 26, 40, -90, 150, 32, LIME)
```

![DrawRing](api/DrawRing.png)

### DrawRingLines

```tla
DrawRingLines(center, innerRadius, outerRadius, startAngle, endAngle, segments, color)
```

The outline of a ring.

```tla
DrawRingLines(<<100, 50>>, 26, 40, -90, 150, 32, DARKGREEN)
```

![DrawRingLines](api/DrawRingLines.png)

### DrawRectangle

```tla
DrawRectangle(posX, posY, width, height, color)
```

A filled rectangle.

```tla
DrawRectangle(40, 20, 120, 60, MAROON)
```

![DrawRectangle](api/DrawRectangle.png)

### DrawRectangleV

```tla
DrawRectangleV(position, size, color)
```

The same, with the position and the size as points.

```tla
DrawRectangleV(<<40, 20>>, <<120, 60>>, BROWN)
```

![DrawRectangleV](api/DrawRectangleV.png)

### DrawRectangleRec

```tla
DrawRectangleRec(rec, color)
```

The same, from a Rectangle.

```tla
DrawRectangleRec(Rectangle(40, 20, 120, 60), BEIGE)
```

![DrawRectangleRec](api/DrawRectangleRec.png)

### DrawRectanglePro

```tla
DrawRectanglePro(rec, origin, rotation, color)
```

A rectangle turned about `origin`, a point within it, which is put at the place of rec.

```tla
DrawRectanglePro(Rectangle(100, 50, 110, 40), <<55, 20>>, 20, ORANGE)
```

![DrawRectanglePro](api/DrawRectanglePro.png)

### DrawRectangleGradientV

```tla
DrawRectangleGradientV(posX, posY, width, height, top, bottom)
```

From one colour at the top to another at the bottom.

```tla
DrawRectangleGradientV(40, 15, 120, 70, SKYBLUE, DARKBLUE)
```

![DrawRectangleGradientV](api/DrawRectangleGradientV.png)

### DrawRectangleGradientH

```tla
DrawRectangleGradientH(posX, posY, width, height, left, right)
```

From one colour at the left to another at the right.

```tla
DrawRectangleGradientH(40, 15, 120, 70, GOLD, RED)
```

![DrawRectangleGradientH](api/DrawRectangleGradientH.png)

### DrawRectangleLines

```tla
DrawRectangleLines(posX, posY, width, height, color)
```

The outline of a rectangle.

```tla
DrawRectangleLines(40, 20, 120, 60, MAROON)
```

![DrawRectangleLines](api/DrawRectangleLines.png)

### DrawRectangleLinesEx

```tla
DrawRectangleLinesEx(rec, lineThick, color)
```

An outline `lineThick` pixels thick, inside the rectangle.

```tla
DrawRectangleLinesEx(Rectangle(40, 20, 120, 60), 8, MAROON)
```

![DrawRectangleLinesEx](api/DrawRectangleLinesEx.png)

### DrawRectangleRounded

```tla
DrawRectangleRounded(rec, roundness, segments, color)
```

With round corners: roundness 100 makes a pill. 8 segments are plenty.

```tla
DrawRectangleRounded(Rectangle(40, 20, 120, 60), 50, 8, GOLD)
```

![DrawRectangleRounded](api/DrawRectangleRounded.png)

### DrawRectangleRoundedLines

```tla
DrawRectangleRoundedLines(rec, roundness, segments, color)
```

The outline of the same.

```tla
DrawRectangleRoundedLines(Rectangle(40, 20, 120, 60), 50, 8, BROWN)
```

![DrawRectangleRoundedLines](api/DrawRectangleRoundedLines.png)

### DrawTriangle

```tla
DrawTriangle(v1, v2, v3, color)
```

A filled triangle. Here its corners may be in any order.

```tla
DrawTriangle(<<100, 12>>, <<50, 88>>, <<150, 88>>, GREEN)
```

![DrawTriangle](api/DrawTriangle.png)

### DrawTriangleLines

```tla
DrawTriangleLines(v1, v2, v3, color)
```

The outline of a triangle.

```tla
DrawTriangleLines(<<100, 12>>, <<50, 88>>, <<150, 88>>, DARKGREEN)
```

![DrawTriangleLines](api/DrawTriangleLines.png)

### DrawPoly

```tla
DrawPoly(center, sides, radius, rotation, color)
```

A regular polygon, such as a hexagon.

```tla
DrawPoly(<<100, 50>>, 6, 42, 0, PURPLE)
```

![DrawPoly](api/DrawPoly.png)

### DrawPolyLines

```tla
DrawPolyLines(center, sides, radius, rotation, color)
```

The outline of a regular polygon.

```tla
DrawPolyLines(<<100, 50>>, 6, 42, 0, DARKPURPLE)
```

![DrawPolyLines](api/DrawPolyLines.png)

### DrawPolyLinesEx

```tla
DrawPolyLinesEx(center, sides, radius, rotation, lineThick, color)
```

The same, `lineThick` pixels thick.

```tla
DrawPolyLinesEx(<<100, 50>>, 6, 42, 0, 6, DARKPURPLE)
```

![DrawPolyLinesEx](api/DrawPolyLinesEx.png)

### DrawText

```tla
DrawText(text, posX, posY, fontSize, color)
```

Text, by its top left corner. raylib's font is at its best in sizes of 10, 20, 30...

```tla
DrawText("score 120", 45, 40, 20, DARKGRAY)
```

![DrawText](api/DrawText.png)

### DrawFPS

```tla
DrawFPS(posX, posY)
```

How many frames a second are being drawn.

### DrawTextCentered

```tla
DrawTextCentered(text, centerX, posY, fontSize, color)
```

Text with its middle at centerX. Not of raylib: a spec cannot measure text.

```tla
<< DrawLine(100, 0, 100, 100, PINK), DrawTextCentered("game over", 100, 40, 20, DARKGRAY) >>
```

![DrawTextCentered](api/DrawTextCentered.png)

### DrawTexture

```tla
DrawTexture(texture, posX, posY, tint)
```

A picture, by its top left corner. A tint of WHITE leaves it as it is.

```tla
DrawTexture("slime.png", 68, 42, WHITE)
```

![DrawTexture](api/DrawTexture.png)

### DrawTextureV

```tla
DrawTextureV(texture, position, tint)
```

The same, with the position as a point.

```tla
DrawTextureV("slime.png", <<68, 42>>, SKYBLUE)
```

![DrawTextureV](api/DrawTextureV.png)

### DrawTextureEx

```tla
DrawTextureEx(texture, position, rotation, scale, tint)
```

A picture turned about its corner, and larger or smaller.

```tla
DrawTextureEx("slime.png", <<30, 20>>, 8, 220, WHITE)
```

![DrawTextureEx](api/DrawTextureEx.png)

### DrawTextureRec

```tla
DrawTextureRec(texture, source, position, tint)
```

The part `source` of a picture: see SheetRec. A negative width shows it mirrored.

```tla
<< DrawTextureRec("slime.png", SheetRec(1, 4, 16, 16), <<70, 42>>, WHITE),
   DrawTextureRec("slime.png", Rectangle(16, 0, -16, 16), <<110, 42>>, WHITE) >>
```

![DrawTextureRec](api/DrawTextureRec.png)

### DrawTexturePro

```tla
DrawTexturePro(texture, source, dest, origin, rotation, tint)
```

The part `source` of a picture, made to fill `dest`, and turned about `origin`.

```tla
DrawTexturePro("slime.png", SheetRec(3, 4, 16, 16), Rectangle(100, 50, 80, 80), <<40, 40>>, -15, WHITE)
```

![DrawTexturePro](api/DrawTexturePro.png)

### DrawPixels

```tla
DrawPixels(rows, posX, posY, scale, colors)
```

A picture that is written in the spec, a string for each row. `colors` says the colour of each letter, and what has none is see-through. Each dot is `scale` pixels wide; with a scale below 0 it is mirrored. Not of raylib.

```tla
LET Bug == << "..k...k..", "...kkk...", "..ggggg..", ".gwkgwkg.", ".ggggggg.", "..ggggg..", ".k.k.k.k." >>
    Hue == [g |-> LIME, k |-> DARKGREEN, w |-> WHITE]
IN  << DrawPixels(Bug, 20, 22, 8, Hue), DrawPixels(Bug, 120, 36, -4, [Hue EXCEPT !.g = ORANGE]) >>
```

![DrawPixels](api/DrawPixels.png)

### Mode2D

```tla
Mode2D(camera, frame)
```

BeginMode2D: a frame seen by a camera.

```tla
Mode2D(Camera2D(<<100, 50>>, <<20, 10>>, 15, 300),
       << DrawRectangle(0, 0, 40, 20, LIME), DrawText("near", 9, 6, 10, WHITE) >>)
```

![Mode2D](api/Mode2D.png)

### ScissorMode

```tla
ScissorMode(x, y, width, height, frame)
```

BeginScissorMode: only what is inside this rectangle of a frame.

```tla
ScissorMode(30, 25, 140, 50, DrawCircle(100, 50, 60, RED))
```

![ScissorMode](api/ScissorMode.png)

## Drawing in space

In space. x goes right, y goes up, and z comes towards you. TLA+ has whole
numbers only, so here lengths are in hundredths: 100 is raylib's 1.

Solids are shaded, with the light from above and a little to the right,
so that their sides can be told apart.

### Vector3

```tla
Vector3(x, y, z)
```

A point in space, or a size.

```tla
Vector3(1, 2, 3)   \* <<1, 2, 3>>
```

### Vector3Add

```tla
Vector3Add(v1, v2)
```

The first plus the second.

```tla
Vector3Add(<<1, 2, 3>>, <<10, 20, 30>>)   \* <<11, 22, 33>>
```

### CAMERA_PERSPECTIVE

```tla
CAMERA_PERSPECTIVE
```

Things look smaller as they are further away.

```tla
CAMERA_PERSPECTIVE   \* 0
```

### CAMERA_ORTHOGRAPHIC

```tla
CAMERA_ORTHOGRAPHIC
```

Things look as large wherever they are; fovy is then the height of what is seen.

```tla
CAMERA_ORTHOGRAPHIC   \* 1
```

### Camera3D

```tla
Camera3D(position, target, up, fovy, projection)
```

An eye at `position` that looks at `target`. fovy is how much it sees from top to bottom, in degrees: 45 is usual.

### Mode3D

```tla
Mode3D(camera, frame)
```

BeginMode3D: a frame in space, seen by a camera.

```tla
Mode3D(Camera3D(<<300, 260, 400>>, <<0, 40, 0>>, <<0, 1, 0>>, 40, CAMERA_PERSPECTIVE),
       << DrawGrid(6, 100), DrawCube(<<-80, 50, 0>>, 100, 100, 100, RED), DrawSphere(<<80, 50, 0>>, 50, GOLD) >>)
```

![Mode3D](api/Mode3D.png)

### SmoothMode3D

```tla
SmoothMode3D(id, milliseconds, camera, frame)
```

The same, with a camera that glides to where it is to be. Only the camera glides, not the frame.

```tla
SmoothMode3D("eye", 200, Camera3D(<<0, 500, 1>>, <<0, 0, 0>>, <<0, 1, 0>>, 400, CAMERA_ORTHOGRAPHIC),
             << DrawGrid(6, 100), DrawCube(<<0, 50, 0>>, 100, 100, 100, RED) >>)
```

![SmoothMode3D](api/SmoothMode3D.png)

### Turn3D

```tla
Turn3D(origin, axis, degrees, frame)
```

A frame turned about a line through `origin` that goes along `axis`. In a Smooth it rolls. Not of raylib.

```tla
InSpace(Turn3D(<<0, 0, 0>>, <<0, 0, 1>>, 30, DrawCube(<<0, 60, 0>>, 80, 120, 80, ORANGE)))
```

![Turn3D](api/Turn3D.png)

### DrawLine3D

```tla
DrawLine3D(startPos, endPos, color)
```

A line.

```tla
InSpace(DrawLine3D(<<-200, 0, 0>>, <<150, 150, 0>>, RED))
```

![DrawLine3D](api/DrawLine3D.png)

### DrawTriangle3D

```tla
DrawTriangle3D(v1, v2, v3, color)
```

A triangle, which can be seen from both sides.

```tla
InSpace(DrawTriangle3D(<<-100, 0, 0>>, <<100, 0, 0>>, <<0, 150, -50>>, VIOLET))
```

![DrawTriangle3D](api/DrawTriangle3D.png)

### DrawPlane

```tla
DrawPlane(centerPos, size, color)
```

A piece of ground, by its middle. It can be seen from above.

```tla
InSpace(DrawPlane(<<0, 0, 0>>, <<300, 200>>, LIME))
```

![DrawPlane](api/DrawPlane.png)

### DrawCube

```tla
DrawCube(position, width, height, length, color)
```

A box, by its middle: width goes along x, height along y, and length along z.

```tla
InSpace(DrawCube(<<0, 50, 0>>, 150, 100, 100, RED))
```

![DrawCube](api/DrawCube.png)

### DrawCubeV

```tla
DrawCubeV(position, size, color)
```

The same, with the size as a point.

```tla
InSpace(DrawCubeV(<<0, 50, 0>>, <<100, 100, 150>>, BLUE))
```

![DrawCubeV](api/DrawCubeV.png)

### DrawCubeWires

```tla
DrawCubeWires(position, width, height, length, color)
```

The edges of a box.

```tla
InSpace(DrawCubeWires(<<0, 50, 0>>, 150, 100, 100, MAROON))
```

![DrawCubeWires](api/DrawCubeWires.png)

### DrawCubeWiresV

```tla
DrawCubeWiresV(position, size, color)
```

The same, with the size as a point.

```tla
InSpace(DrawCubeWiresV(<<0, 50, 0>>, <<100, 100, 150>>, DARKBLUE))
```

![DrawCubeWiresV](api/DrawCubeWiresV.png)

### DrawSphere

```tla
DrawSphere(centerPos, radius, color)
```

A ball.

```tla
InSpace(DrawSphere(<<0, 70, 0>>, 70, GOLD))
```

![DrawSphere](api/DrawSphere.png)

### DrawCylinder

```tla
DrawCylinder(position, radiusTop, radiusBottom, height, slices, color)
```

A cylinder that stands on `position`. With a radiusTop of 0 it is a cone, and with 4 slices a pyramid.

```tla
InSpace(<< DrawCylinder(<<-90, 0, 0>>, 40, 40, 100, 16, SKYBLUE), DrawCylinder(<<80, 0, 0>>, 0, 60, 120, 16, PURPLE) >>)
```

![DrawCylinder](api/DrawCylinder.png)

### DrawGrid

```tla
DrawGrid(slices, spacing)
```

Lines on the ground, about the middle, to see where things are.

```tla
Mode3D(Eye, DrawGrid(6, 100))
```

![DrawGrid](api/DrawGrid.png)

### DrawBillboard

```tla
DrawBillboard(camera, texture, position, scale, tint)
```

A picture that stands in space, and always faces the camera.

```tla
InSpace(DrawBillboard(Eye, "slime.png", <<0, 60, 0>>, 80, WHITE))
```

![DrawBillboard](api/DrawBillboard.png)

### DrawModel

```tla
DrawModel(model, position, scale, tint)
```

The name of a model's file, beside the spec: .glb, .gltf, .obj, .iqm, .vox or .m3d. Models are not shaded.

```tla
InSpace(DrawModel("tree.obj", <<0, 0, 0>>, 100, GREEN))
```

![DrawModel](api/DrawModel.png)

### DrawModelEx

```tla
DrawModelEx(model, position, rotationAxis, rotationAngle, scale, tint)
```

A model turned about an axis, and larger or smaller along each.

```tla
InSpace(DrawModelEx("tree.obj", <<0, 0, 0>>, <<0, 1, 0>>, 45, <<100, 60, 100>>, LIME))
```

![DrawModelEx](api/DrawModelEx.png)

## Sound

Define Sound as a frame of these. It is an action, so it can
compare x with x'.

### PlaySound

```tla
PlaySound(sound)
```

The name of a sound's file, beside the spec: .wav, .ogg or .mp3.

### PlayTone

```tla
PlayTone(frequency, milliseconds)
```

A beep. Not of raylib.

### SetSoundVolume

```tla
SetSoundVolume(sound, volume)
```

The volume of a sound from now on, in percent.

### SetSoundPitch

```tla
SetSoundPitch(sound, pitch)
```

How high it sounds, and how fast it goes: 200 is an octave up, and half as long.

### SetSoundPan

```tla
SetSoundPan(sound, pan)
```

Where it comes from: 0 is one side, 50 the middle, 100 the other.

### PlayToneEx

```tla
PlayToneEx(wave, frequency, endFrequency, milliseconds, volume)
```

A sound that slides from one frequency to another. The wave is "square", "sine", "triangle" or "noise". Not of raylib.

## Music

Define Music as a frame of these, from the state: what is to be
heard now. It goes on from tick to tick, round and round, and fades when
it is no longer there.

### PlayMusicStream

```tla
PlayMusicStream(music)
```

The name of a file, beside the spec: .ogg, .mp3 or .wav.

### SetMusicVolume

```tla
SetMusicVolume(music, volume)
```

Its volume, in percent.

### PlayTune

```tla
PlayTune(notes, milliseconds, wave, volume)
```

A tune that needs no file: a sequence of frequencies, each so long; 0 is a rest. Not of raylib.

### MidiNote

```tla
MidiNote(n)
```

The frequency of a note, as MIDI counts them: 60 is the middle C, 69 the A of 440, and 12 more are an octave.

```tla
MidiNote(69)   \* 440
MidiNote(60)   \* 261
```

## Effects and animation

What is seen, but is no part of the state, so that the checker never has
to think of it. None of this is of raylib.

Two more kinds of frame for Draw. Smooth glides from where the frame with
the same id was drawn last to where it is now. Animation shows its frames
one after another, for ever.

Define Effects as a frame of these. Like Sound, it is an action.

### Smooth

```tla
Smooth(id, milliseconds, frame)
```

The frame, gliding from where one with this id was drawn last.

### Animation

```tla
Animation(milliseconds, frames)
```

One frame after another, each for so long, for ever.

### SheetRec

```tla
SheetRec(index, columns, width, height)
```

The picture at an index, from 0, of a sheet of so many columns, for DrawTextureRec.

```tla
SheetRec(5, 4, 16, 16)   \* Rectangle(16, 16, 16, 16)
```

### Burst

```tla
Burst(position, count, color, speed, milliseconds)
```

Particles that fly out of a point, at up to `speed` pixels a second, and fade.

### Shake

```tla
Shake(pixels, milliseconds)
```

Shake the whole picture, by up to so many pixels, less and less.

### Flash

```tla
Flash(color, milliseconds)
```

Fill the window with a colour that fades.

## Numbers and vectors

raymath, and what TLA+ leaves out.

### Min

```tla
Min(a, b)
```

The smaller of two.

```tla
Min(3, 5)   \* 3
```

### Max

```tla
Max(a, b)
```

The larger of two.

```tla
Max(3, 5)   \* 5
```

### Abs

```tla
Abs(a)
```

Without its sign.

```tla
Abs(-4)   \* 4
```

### Sign

```tla
Sign(a)
```

-1, 0 or 1.

```tla
Sign(-4)   \* -1
```

### Clamp

```tla
Clamp(value, min, max)
```

The nearest to value that is from min to max.

```tla
Clamp(12, 0, 10)   \* 10
```

### Wrap

```tla
Wrap(value, min, max)
```

value, going round from max to min: for a world whose edges meet.

```tla
Wrap(12, 0, 10)   \* 2
Wrap(-1, 0, 10)   \* 9
```

### Lerp

```tla
Lerp(start, end, amount)
```

Between start and end, by an amount in percent.

```tla
Lerp(100, 200, 25)   \* 125
```

### Range

```tla
Range(f)
```

The values of a function: what is in a sequence.

```tla
Range(<<5, 7, 5>>)   \* {5, 7}
```

### Vector2Add

```tla
Vector2Add(v1, v2)
```

Two vectors, added.

```tla
Vector2Add(<<1, 2>>, <<10, 20>>)   \* <<11, 22>>
```

### Vector2Subtract

```tla
Vector2Subtract(v1, v2)
```

The way from v2 to v1.

```tla
Vector2Subtract(<<11, 22>>, <<1, 2>>)   \* <<10, 20>>
```

### Vector2Scale

```tla
Vector2Scale(v, scale)
```

A vector so many times as long.

```tla
Vector2Scale(<<1, 2>>, 5)   \* <<5, 10>>
```

## Collisions

Collisions.

### CheckCollisionRecs

```tla
CheckCollisionRecs(rec1, rec2)
```

Do two rectangles overlap? Not if they only touch.

```tla
CheckCollisionRecs(Rectangle(0, 0, 10, 10), Rectangle(9, 9, 10, 10))   \* TRUE
CheckCollisionRecs(Rectangle(0, 0, 10, 10), Rectangle(10, 0, 10, 10))   \* FALSE
```

### CheckCollisionPointRec

```tla
CheckCollisionPointRec(point, rec)
```

Is a point in a rectangle?

```tla
CheckCollisionPointRec(<<9, 9>>, Rectangle(0, 0, 10, 10))   \* TRUE
CheckCollisionPointRec(<<10, 9>>, Rectangle(0, 0, 10, 10))   \* FALSE
```

### CheckCollisionPointCircle

```tla
CheckCollisionPointCircle(point, center, radius)
```

Is a point in a circle, or on its edge?

```tla
CheckCollisionPointCircle(<<3, 4>>, <<0, 0>>, 5)   \* TRUE
```

### CheckCollisionCircles

```tla
CheckCollisionCircles(center1, radius1, center2, radius2)
```

Do two circles touch?

```tla
CheckCollisionCircles(<<0, 0>>, 5, <<10, 0>>, 5)   \* TRUE
```

### CheckCollisionCircleRec

```tla
CheckCollisionCircleRec(center, radius, rec)
```

Does a circle touch a rectangle?

```tla
CheckCollisionCircleRec(<<0, 0>>, 5, Rectangle(4, 4, 9, 9))   \* FALSE
```

### GetCollisionRec

```tla
GetCollisionRec(rec1, rec2)
```

What two rectangles have in common; of no size if nothing.

```tla
GetCollisionRec(Rectangle(0, 0, 10, 10), Rectangle(6, 7, 10, 10))   \* Rectangle(6, 7, 4, 3)
```

## Cells and levels

`EXTENDS Studio, Grid`

Cells, and levels.

### Cells

```tla
Cells(cols, rows)
```

All the cells of a board.

```tla
Cells(2, 2)   \* {<<1, 1>>, <<1, 2>>, <<2, 1>>, <<2, 2>>}
```

### CellsWith

```tla
CellsWith(level, chars)
```

Where a level has one of these characters. A level is a sequence of strings, one for a row, each as long as the first.

```tla
CellsWith(<<"#.#", "@.*">>, {".", "@"})   \* {<<2, 1>>, <<1, 2>>, <<2, 2>>}
```

### Toward

```tla
Toward
```

What to add to a cell, or a position, to go that way. Its DOMAIN is the four keys.

```tla
Toward["left"]   \* <<-1, 0>>
```

### Beside

```tla
Beside(cell)
```

The four cells that share a side with this one.

```tla
Beside(<<5, 5>>)   \* {<<4, 5>>, <<6, 5>>, <<5, 4>>, <<5, 6>>}
```

### Around

```tla
Around(cell)
```

The eight that touch it.

```tla
Cardinality(Around(<<5, 5>>))   \* 8
```

### Steps

```tla
Steps(from, to)
```

How many steps from one cell to another, with nothing in the way.

```tla
Steps(<<1, 1>>, <<3, 4>>)   \* 5
```

### Reachable

```tla
Reachable(from, open)
```

The cells that can be walked to from some cells without leaving `open`.

```tla
Reachable({<<1, 1>>}, CellsWith(<<"..#.">>, {"."}))   \* {<<1, 1>>, <<2, 1>>}
```

## Between cells and pixels

`EXTENDS Studio, Grid`

Between cells and pixels.

### CellRec

```tla
CellRec(cell, size)
```

The square that a cell is, on a board of squares of a size.

```tla
CellRec(<<3, 1>>, 16)   \* Rectangle(32, 0, 16, 16)
```

### CellAt

```tla
CellAt(position, size)
```

The cell at a position.

```tla
CellAt(<<33, 5>>, 16)   \* <<3, 1>>
```

### CellsUnder

```tla
CellsUnder(rec, size)
```

The cells that a rectangle covers some of.

```tla
CellsUnder(Rectangle(10, 0, 10, 10), 16)   \* {<<1, 1>>, <<2, 1>>}
```

### DrawTiles

```tla
DrawTiles(texture, columns, size, level, tiles)
```

Draw a level from a sprite sheet: tiles gives the index in the sheet for a character.

```tla
DrawTiles("slime.png", 4, 16, <<"a b c d a b", " d c b a d ", "a b c d a b">>,
          [a |-> 0, b |-> 1, c |-> 2, d |-> 3])
```

![DrawTiles](api/DrawTiles.png)

## Moving among solids

`EXTENDS Studio, Physics`

Moving, and stopping.

### MoveX

```tla
MoveX(rec, dx, solids)
```

A rectangle, moved sideways by dx, or as far as the first solid in the way.

```tla
MoveX(Rectangle(0, 0, 10, 10), 50, {Rectangle(30, 0, 5, 10)})   \* Rectangle(20, 0, 10, 10)
```

### MoveY

```tla
MoveY(rec, dy, solids)
```

The same, up or down.

```tla
MoveY(Rectangle(0, 0, 10, 10), 50, {})   \* Rectangle(0, 50, 10, 10)
```

### Move

```tla
Move(rec, velocity, solids)
```

Both: sideways, then up or down, so that it slides along walls and floors.

```tla
Move(Rectangle(0, 0, 10, 10), <<5, 9>>, {Rectangle(0, 12, 99, 9)})   \* Rectangle(5, 2, 10, 10)
```

### Overlaps

```tla
Overlaps(rec, solids)
```

Is it in one of them?

```tla
Overlaps(Rectangle(0, 0, 10, 10), {Rectangle(5, 5, 9, 9)})   \* TRUE
```

### OnFloor

```tla
OnFloor(rec, solids)
```

Does it stand on one of them?

```tla
OnFloor(Rectangle(0, 0, 10, 10), {Rectangle(0, 10, 99, 9)})   \* TRUE
```

## Feel in whole numbers

`EXTENDS Studio, Kit`

Sums that games need, in whole numbers.

### Axis

```tla
Axis(keys, less, more)
```

-1, 0 or 1: which of two keys is held.

```tla
Axis({"left"}, "left", "right")   \* -1
```

### One

```tla
One(condition)
```

1 if a condition holds, and 0 if not: to count with, or to multiply by.

```tla
One(3 > 2)   \* 1
```

### Approach

```tla
Approach(value, goal, by)
```

From value towards a goal, by no more than `by`.

```tla
Approach(10, 0, 3)   \* 7
Approach(1, 0, 3)   \* 0
```

### Sin

```tla
Sin(degrees)
```

The sine of an angle in degrees, in thousandths.

```tla
Sin(30)   \* 500
```

### Cos

```tla
Cos(degrees)
```

The cosine, in thousandths.

```tla
Cos(180)   \* -1000
```

### Polar

```tla
Polar(from, degrees, far)
```

The point that is `far` from another, in a direction in degrees: 0 is to the right, and 90 down.

```tla
Polar(<<100, 100>>, 90, 50)   \* <<100, 150>>
```

### Sqrt

```tla
Sqrt(n)
```

The square root of a whole number, rounded down.

```tla
Sqrt(17)   \* 4
```

### Distance

```tla
Distance(a, b)
```

How far one point is from another.

```tla
Distance(<<0, 0>>, <<3, 4>>)   \* 5
```

### StepTo

```tla
StepTo(from, to, length)
```

A step of a length from one point towards another, and no further than there.

```tla
StepTo(<<0, 0>>, <<30, 40>>, 10)   \* <<6, 8>>
StepTo(<<0, 0>>, <<3, 4>>, 10)   \* <<3, 4>>
```

### EaseOut

```tla
EaseOut(a, b, t, n)
```

The way from a to b at time t of n, quick at first: for what arrives.

```tla
EaseOut(0, 100, 1, 4)   \* 43
EaseOut(0, 100, 2, 4)   \* 75
EaseOut(0, 100, 3, 4)   \* 93
EaseOut(0, 100, 4, 4)   \* 100
```

### EaseIn

```tla
EaseIn(a, b, t, n)
```

The same, slow at first: for what leaves.

```tla
EaseIn(0, 100, 1, 4)   \* 6
EaseIn(0, 100, 2, 4)   \* 25
EaseIn(0, 100, 3, 4)   \* 56
EaseIn(0, 100, 4, 4)   \* 100
```

### EaseBoth

```tla
EaseBoth(a, b, t, n)
```

The same, slow at both ends: for a camera, and all that goes from place to place.

```tla
EaseBoth(0, 100, 1, 4)   \* 12
EaseBoth(0, 100, 2, 4)   \* 50
EaseBoth(0, 100, 3, 4)   \* 87
EaseBoth(0, 100, 4, 4)   \* 100
```

### EaseBack

```tla
EaseBack(a, b, t, n)
```

The same, a little too far and back: for what celebrates.

```tla
EaseBack(0, 100, 4, 4)   \* 100
```

### Scatter

```tla
Scatter(n)
```

A number from 0 to 99 that looks like chance, and is always the same for the same n: for scenery.

```tla
Scatter(1)   \* 9
Scatter(2)   \* 27
Scatter(3)   \* 67
```

## Pictures to begin with

`EXTENDS Studio, Kit`

Pictures, written as rows. Each letter is a colour of Paint.

### Paint

```tla
Paint
```

The colours of the pictures, by letter.

```tla
Paint["w"]   \* WHITE
```

### Things

```tla
Things
```

Pictures of things, by name.

```tla
[i \in 1..28 |-> DrawThing(<<"coin", "gem", "heart", "hollow", "star", "key", "potion", "bomb", "chest", "opened", "crate", "skull", "flag", "tree", "bush", "torch", "slime", "bat", "brute", "ghost", "turret", "sword", "shield", "arrow", "door", "ship", "car", "fish">>[i], 14 + 28 * ((i - 1) % 7), 14 + 24 * ((i - 1) \div 7), 2)]
```

![Things](api/Things.png)

### DrawThing

```tla
DrawThing(name, x, y, scale)
```

One of the Things, with its middle at x, y, and each dot `scale` pixels wide; below 0 it looks to the left.

```tla
<<DrawThing("bat", 60, 50, 6), DrawThing("car", 145, 50, -5)>>
```

![DrawThing](api/DrawThing.png)

### DrawShape

```tla
DrawShape(name, x, y, scale, color)
```

The same all in one colour: a shadow, a flash, or a thing not yet found.

```tla
<<DrawShape("brute", 60, 50, 6, DARKBLUE), DrawShape("key", 145, 50, 5, ORANGE)>>
```

![DrawShape](api/DrawShape.png)

### DrawHero

```tla
DrawHero(x, y, side, pose)
```

The hero of the recipes, 36 pixels high, with the feet at x, y. The side is 1 or -1, and the pose "stand", "run1", "run2", "jump" or "hurt".

```tla
[i \in 1..5 |-> DrawHero(37 * i - 10, 68, IF i = 5 THEN -1 ELSE 1, <<"stand", "run1", "run2", "jump", "hurt">>[i])]
```

![DrawHero](api/DrawHero.png)

### DrawHeroShape

```tla
DrawHeroShape(x, y, side, pose, color)
```

The hero all in one colour.

```tla
<<DrawHeroShape(90, 68, 1, "run1", LIGHTGRAY), DrawHero(110, 68, 1, "run1")>>
```

![DrawHeroShape](api/DrawHeroShape.png)

### Man

```tla
Man(x, y)
```

The rectangle that a hero is, for Move and the like, by its top left corner.

```tla
DrawRectangleRec(Man(88, 33), BLUE)
```

![Man](api/Man.png)

### DrawMan

```tla
DrawMan(man, side, v)
```

The hero in such a rectangle, in the pose that goes with falling at a speed of v, or with walking.

```tla
<<DrawMan(Man(50, 33), 1, 0), DrawMan(Man(120, 33), -1, 5), DrawRectangleLines(120, 33, 24, 34, RED)>>
```

![DrawMan](api/DrawMan.png)

## Scenery and gauges

`EXTENDS Studio, Kit`

Scenery, for a window of 640 by 360, and what is on the screen.

### Meadow

```tla
Meadow
```

A day in the hills.

```tla
Small(Meadow)
```

![Meadow](api/Meadow.png)

### Night

```tla
Night
```

The same place at night.

```tla
Small(Night)
```

![Night](api/Night.png)

### Room

```tla
Room
```

The inside of somewhere.

```tla
Small(Room)
```

![Room](api/Room.png)

### Field

```tla
Field
```

A floor seen from above.

```tla
Small(Field)
```

![Field](api/Field.png)

### Space

```tla
Space
```

Outer space.

```tla
Small(Space)
```

![Space](api/Space.png)

### DrawSolids

```tla
DrawSolids(solids)
```

Ground to stand on, for each of some rectangles.

```tla
DrawSolids({Rectangle(0, 70, 200, 30), Rectangle(120, 35, 50, 12)})
```

![DrawSolids](api/DrawSolids.png)

### DrawBar

```tla
DrawBar(x, y, width, height, value, most, color)
```

A gauge that is value out of most full.

```tla
DrawBar(20, 42, 160, 16, 60, 100, RED)
```

![DrawBar](api/DrawBar.png)

### DrawHearts

```tla
DrawHearts(x, y, value, most)
```

So many hearts, out of so many.

```tla
DrawHearts(40, 40, 3, 4)
```

![DrawHearts](api/DrawHearts.png)

### Say

```tla
Say(text)
```

A line of text at the top, that can be read on any ground.

```tla
Small(<<Meadow, Say("jump over the bomb")>>)
```

![Say](api/Say.png)
