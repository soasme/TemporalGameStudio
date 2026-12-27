------------------------------- MODULE Studio -------------------------------
(***************************************************************************)
(* The standard library of Temporal Game Studio. EXTENDS Studio is all a   *)
(* game needs.                                                             *)
(*                                                                         *)
(* The names are raylib's (https://www.raylib.com/cheatsheet), with its    *)
(* arguments in its order, so what you know of one you know of the other.  *)
(* TLA+ has integers only, so where raylib has a float:                    *)
(*   - lengths and positions are whole pixels, and angles whole degrees    *)
(*   - scale, zoom, roundness and amount are in percent: 150 is 1.5        *)
(*                                                                         *)
(* This is ordinary TLA+ that TLC can read. The runtime replaces only the  *)
(* three input operators.                                                  *)
(***************************************************************************)
EXTENDS Integers, Sequences, FiniteSets, TLC

-----------------------------------------------------------------------------
(* Input. raylib asks "is this key down?"; a spec asks which player it has:

       Next == \E down \in KeysDown({"left", "right"}) : Tick(down)

   To a model checker that means "any player": it tries every combination of
   keys on every tick. When you play, the runtime makes each of these sets a
   singleton holding what the player is actually doing.                    *)

KeysDown(keys)               == SUBSET keys   \* IsKeyDown: held now
KeysPressed(keys)            == SUBSET keys   \* IsKeyPressed: pressed since the last tick
OneAtATime(keys)             == {{}} \cup {{k} : k \in keys}   \* a player who never presses two; for hints
MousePosition(width, height) == (0..width-1) \X (0..height-1)    \* GetMousePosition, as <<x, y>>

-----------------------------------------------------------------------------
(* raylib's structures and colours. A colour may also be <<r, g, b>> or
   <<r, g, b, a>>, each from 0 to 255.                                     *)

Vector2(x, y)                            == <<x, y>>
Rectangle(x, y, width, height)           == [x |-> x, y |-> y, width |-> width, height |-> height]
Camera2D(offset, target, rotation, zoom) ==
    [offset |-> offset, target |-> target, rotation |-> rotation, zoom |-> zoom]

LIGHTGRAY  == "lightgray"   GRAY       == "gray"        DARKGRAY   == "darkgray"
YELLOW     == "yellow"      GOLD       == "gold"        ORANGE     == "orange"
PINK       == "pink"        RED        == "red"         MAROON     == "maroon"
GREEN      == "green"       LIME       == "lime"        DARKGREEN  == "darkgreen"
SKYBLUE    == "skyblue"     BLUE       == "blue"        DARKBLUE   == "darkblue"
PURPLE     == "purple"      VIOLET     == "violet"      DARKPURPLE == "darkpurple"
BEIGE      == "beige"       BROWN      == "brown"       DARKBROWN  == "darkbrown"
WHITE      == "white"       BLACK      == "black"       BLANK      == "blank"
MAGENTA    == "magenta"     RAYWHITE   == "raywhite"

-----------------------------------------------------------------------------
(* Drawing. Define Draw as a frame, which is one of
     - a command, as below
     - a sequence of frames, drawn in order
     - a set of frames, drawn in no particular order
   A texture is the name of a picture's file, beside the spec. The text of
   DrawText may be any value.                                              *)

ClearBackground(color) == <<"ClearBackground", color>>

DrawPixel(posX, posY, color) == <<"DrawPixel", posX, posY, color>>
DrawLine(startPosX, startPosY, endPosX, endPosY, color) ==
    <<"DrawLine", startPosX, startPosY, endPosX, endPosY, color>>
DrawLineEx(startPos, endPos, thick, color) ==
    <<"DrawLineEx", startPos, endPos, thick, color>>
DrawLineBezier(startPos, endPos, thick, color) ==
    <<"DrawLineBezier", startPos, endPos, thick, color>>

DrawCircle(centerX, centerY, radius, color) ==
    <<"DrawCircle", centerX, centerY, radius, color>>
DrawCircleV(center, radius, color) == <<"DrawCircleV", center, radius, color>>
DrawCircleSector(center, radius, startAngle, endAngle, segments, color) ==
    <<"DrawCircleSector", center, radius,
      startAngle, endAngle, segments, color>>
DrawCircleGradient(centerX, centerY, radius, inner, outer) ==
    <<"DrawCircleGradient", centerX, centerY, radius, inner, outer>>
DrawCircleLines(centerX, centerY, radius, color) ==
    <<"DrawCircleLines", centerX, centerY, radius, color>>
DrawEllipse(centerX, centerY, radiusH, radiusV, color) ==
    <<"DrawEllipse", centerX, centerY, radiusH, radiusV, color>>
DrawEllipseLines(centerX, centerY, radiusH, radiusV, color) ==
    <<"DrawEllipseLines", centerX, centerY, radiusH, radiusV, color>>
DrawRing(center, innerRadius, outerRadius, startAngle, endAngle, segments, color) ==
    <<"DrawRing", center, innerRadius, outerRadius,
      startAngle, endAngle, segments, color>>
DrawRingLines(center, innerRadius, outerRadius, startAngle, endAngle, segments, color) ==
    <<"DrawRingLines", center, innerRadius, outerRadius,
      startAngle, endAngle, segments, color>>

DrawRectangle(posX, posY, width, height, color) ==
    <<"DrawRectangle", posX, posY, width, height, color>>
DrawRectangleV(position, size, color) ==
    <<"DrawRectangleV", position, size, color>>
DrawRectangleRec(rec, color) == <<"DrawRectangleRec", rec, color>>
DrawRectanglePro(rec, origin, rotation, color) ==
    <<"DrawRectanglePro", rec, origin, rotation, color>>
DrawRectangleGradientV(posX, posY, width, height, top, bottom) ==
    <<"DrawRectangleGradientV", posX, posY, width, height, top, bottom>>
DrawRectangleGradientH(posX, posY, width, height, left, right) ==
    <<"DrawRectangleGradientH", posX, posY, width, height, left, right>>
DrawRectangleLines(posX, posY, width, height, color) ==
    <<"DrawRectangleLines", posX, posY, width, height, color>>
DrawRectangleLinesEx(rec, lineThick, color) ==
    <<"DrawRectangleLinesEx", rec, lineThick, color>>
DrawRectangleRounded(rec, roundness, segments, color) ==
    <<"DrawRectangleRounded", rec, roundness, segments, color>>
DrawRectangleRoundedLines(rec, roundness, segments, color) ==
    <<"DrawRectangleRoundedLines", rec, roundness, segments, color>>

DrawTriangle(v1, v2, v3, color) == <<"DrawTriangle", v1, v2, v3, color>>
DrawTriangleLines(v1, v2, v3, color) ==
    <<"DrawTriangleLines", v1, v2, v3, color>>
DrawPoly(center, sides, radius, rotation, color) ==
    <<"DrawPoly", center, sides, radius, rotation, color>>
DrawPolyLines(center, sides, radius, rotation, color) ==
    <<"DrawPolyLines", center, sides, radius, rotation, color>>
DrawPolyLinesEx(center, sides, radius, rotation, lineThick, color) ==
    <<"DrawPolyLinesEx", center, sides, radius, rotation, lineThick, color>>

DrawText(text, posX, posY, fontSize, color) ==
    <<"DrawText", text, posX, posY, fontSize, color>>
DrawFPS(posX, posY) == <<"DrawFPS", posX, posY>>

\* Not of raylib: a spec cannot measure text, so this centres it on centerX.
DrawTextCentered(text, centerX, posY, fontSize, color) ==
    <<"DrawTextCentered", text, centerX, posY, fontSize, color>>

DrawTexture(texture, posX, posY, tint) ==
    <<"DrawTexture", texture, posX, posY, tint>>
DrawTextureV(texture, position, tint) ==
    <<"DrawTextureV", texture, position, tint>>
DrawTextureEx(texture, position, rotation, scale, tint) ==
    <<"DrawTextureEx", texture, position, rotation, scale, tint>>
DrawTextureRec(texture, source, position, tint) ==
    <<"DrawTextureRec", texture, source, position, tint>>
DrawTexturePro(texture, source, dest, origin, rotation, tint) ==
    <<"DrawTexturePro", texture, source, dest, origin, rotation, tint>>

\* What raylib has between a Begin and an End is here a frame within a frame.
Mode2D(camera, frame) == <<<<"BeginMode2D", camera>>, frame, <<"EndMode2D">>>>
ScissorMode(x, y, width, height, frame) ==
    <<<<"BeginScissorMode", x, y, width, height>>, frame, <<"EndScissorMode">>>>

-----------------------------------------------------------------------------
(* Sound. Define Sound as a frame of these. It is an action, so it can
   compare x with x'.                                                      *)

PlaySound(sound) == <<"PlaySound", sound>>          \* the name of a file
PlayTone(frequency, milliseconds) == <<"PlayTone", frequency, milliseconds>>    \* not of raylib

-----------------------------------------------------------------------------
(* What is seen, but is no part of the state, so that the checker never has
   to think of it. None of this is of raylib.

   Two more kinds of frame for Draw. Smooth glides from where the frame with
   the same id was drawn last to where it is now. Animation shows its frames
   one after another, for ever.                                            *)

Smooth(id, milliseconds, frame) == <<"Smooth", id, milliseconds, frame>>
Animation(milliseconds, frames) == <<"Animation", milliseconds, frames>>   \* each for so long
SheetRec(index, columns, width, height) ==      \* a picture in a sprite sheet, for DrawTextureRec
    Rectangle((index % columns) * width, (index \div columns) * height, width, height)

(* Define Effects as a frame of these. Like Sound, it is an action.        *)

Burst(position, count, color, speed, milliseconds) ==       \* speed in pixels a second
    <<"Burst", position, count, color, speed, milliseconds>>
Shake(pixels, milliseconds) == <<"Shake", pixels, milliseconds>>
Flash(color, milliseconds)  == <<"Flash", color, milliseconds>>

-----------------------------------------------------------------------------
(* raymath, and what TLA+ leaves out.                                      *)

Min(a, b)              == IF a < b THEN a ELSE b
Max(a, b)              == IF a > b THEN a ELSE b
Abs(a)                 == IF a < 0 THEN -a ELSE a
Sign(a)                == IF a < 0 THEN -1 ELSE IF a > 0 THEN 1 ELSE 0
Clamp(value, min, max) == IF value < min THEN min ELSE IF value > max THEN max ELSE value
Wrap(value, min, max)  == min + ((value - min) % (max - min))
Lerp(start, end, amount) == start + (((end - start) * amount) \div 100)
Range(f)               == {f[i] : i \in DOMAIN f}

Vector2Add(v1, v2)      == <<v1[1] + v2[1], v1[2] + v2[2]>>
Vector2Subtract(v1, v2) == <<v1[1] - v2[1], v1[2] - v2[2]>>
Vector2Scale(v, scale)  == <<v[1] * scale, v[2] * scale>>      \* scale is a whole number here

-----------------------------------------------------------------------------
(* Collisions.                                                             *)

CheckCollisionRecs(rec1, rec2) ==
    /\ rec1.x < rec2.x + rec2.width  /\ rec2.x < rec1.x + rec1.width
    /\ rec1.y < rec2.y + rec2.height /\ rec2.y < rec1.y + rec1.height
CheckCollisionPointRec(point, rec) ==
    /\ point[1] >= rec.x /\ point[1] < rec.x + rec.width
    /\ point[2] >= rec.y /\ point[2] < rec.y + rec.height
CheckCollisionPointCircle(point, center, radius) ==
    LET dx == point[1] - center[1]
        dy == point[2] - center[2]
    IN  dx * dx + dy * dy <= radius * radius
CheckCollisionCircles(center1, radius1, center2, radius2) ==
    CheckCollisionPointCircle(center1, center2, radius1 + radius2)
CheckCollisionCircleRec(center, radius, rec) ==
    CheckCollisionPointCircle(<<Clamp(center[1], rec.x, rec.x + rec.width),
                                Clamp(center[2], rec.y, rec.y + rec.height)>>, center, radius)
GetCollisionRec(rec1, rec2) ==
    LET left   == Max(rec1.x, rec2.x)
        top    == Max(rec1.y, rec2.y)
        right  == Min(rec1.x + rec1.width, rec2.x + rec2.width)
        bottom == Min(rec1.y + rec1.height, rec2.y + rec2.height)
    IN  IF left < right /\ top < bottom THEN Rectangle(left, top, right - left, bottom - top)
        ELSE Rectangle(0, 0, 0, 0)
=============================================================================
