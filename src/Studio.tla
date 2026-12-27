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

\* IsKeyDown: which of these keys are held now.
KeysDown(keys)               == SUBSET keys
\* IsKeyPressed: which of them went down since the last tick.
KeysPressed(keys)            == SUBSET keys
\* A player who never presses two at once; quicker for a checker to search.
OneAtATime(keys)             == {{}} \cup {{k} : k \in keys}
\* GetMousePosition: where the mouse is in a window of this size, as <<x, y>>.
MousePosition(width, height) == (0..width-1) \X (0..height-1)

-----------------------------------------------------------------------------
(* raylib's structures and colours. A colour may also be <<r, g, b>> or
   <<r, g, b, a>>, each from 0 to 255.                                     *)

\* A point, or a distance.
Vector2(x, y)                            == <<x, y>>
\* By its top left corner and its size.
Rectangle(x, y, width, height)           == [x |-> x, y |-> y, width |-> width, height |-> height]
\* For Mode2D: the point `target` of the world is shown at the point `offset` of the window.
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
   DrawText may be any value: DrawText(<<"score", n>>, ...) is score 7. What raylib puts between a Begin and an End
   is here a frame within a frame.                                         *)

\* Fill the window. Every frame begins with this.
ClearBackground(color) == <<"ClearBackground", color>>

\* One pixel.
DrawPixel(posX, posY, color) == <<"DrawPixel", posX, posY, color>>
\* A line, one pixel thick.
DrawLine(startPosX, startPosY, endPosX, endPosY, color) ==
    <<"DrawLine", startPosX, startPosY, endPosX, endPosY, color>>
\* A line, `thick` pixels thick.
DrawLineEx(startPos, endPos, thick, color) ==
    <<"DrawLineEx", startPos, endPos, thick, color>>
\* A line that eases out of one point and into the other.
DrawLineBezier(startPos, endPos, thick, color) ==
    <<"DrawLineBezier", startPos, endPos, thick, color>>

\* A filled circle.
DrawCircle(centerX, centerY, radius, color) ==
    <<"DrawCircle", centerX, centerY, radius, color>>
\* The same, with the centre as a point.
DrawCircleV(center, radius, color) == <<"DrawCircleV", center, radius, color>>
\* A slice of a circle. Angles go clockwise from three o'clock.
DrawCircleSector(center, radius, startAngle, endAngle, segments, color) ==
    <<"DrawCircleSector", center, radius,
      startAngle, endAngle, segments, color>>
\* A circle that goes from one colour at its centre to another at its edge.
DrawCircleGradient(centerX, centerY, radius, inner, outer) ==
    <<"DrawCircleGradient", centerX, centerY, radius, inner, outer>>
\* The outline of a circle.
DrawCircleLines(centerX, centerY, radius, color) ==
    <<"DrawCircleLines", centerX, centerY, radius, color>>
\* A filled ellipse, by its half width and half height.
DrawEllipse(centerX, centerY, radiusH, radiusV, color) ==
    <<"DrawEllipse", centerX, centerY, radiusH, radiusV, color>>
\* The outline of an ellipse.
DrawEllipseLines(centerX, centerY, radiusH, radiusV, color) ==
    <<"DrawEllipseLines", centerX, centerY, radiusH, radiusV, color>>
\* A ring, or a part of one: good for a gauge.
DrawRing(center, innerRadius, outerRadius, startAngle, endAngle, segments, color) ==
    <<"DrawRing", center, innerRadius, outerRadius,
      startAngle, endAngle, segments, color>>
\* The outline of a ring.
DrawRingLines(center, innerRadius, outerRadius, startAngle, endAngle, segments, color) ==
    <<"DrawRingLines", center, innerRadius, outerRadius,
      startAngle, endAngle, segments, color>>

\* A filled rectangle.
DrawRectangle(posX, posY, width, height, color) ==
    <<"DrawRectangle", posX, posY, width, height, color>>
\* The same, with the position and the size as points.
DrawRectangleV(position, size, color) ==
    <<"DrawRectangleV", position, size, color>>
\* The same, from a Rectangle.
DrawRectangleRec(rec, color) == <<"DrawRectangleRec", rec, color>>
\* A rectangle turned about `origin`, a point within it, which is put at the place of rec.
DrawRectanglePro(rec, origin, rotation, color) ==
    <<"DrawRectanglePro", rec, origin, rotation, color>>
\* From one colour at the top to another at the bottom.
DrawRectangleGradientV(posX, posY, width, height, top, bottom) ==
    <<"DrawRectangleGradientV", posX, posY, width, height, top, bottom>>
\* From one colour at the left to another at the right.
DrawRectangleGradientH(posX, posY, width, height, left, right) ==
    <<"DrawRectangleGradientH", posX, posY, width, height, left, right>>
\* The outline of a rectangle.
DrawRectangleLines(posX, posY, width, height, color) ==
    <<"DrawRectangleLines", posX, posY, width, height, color>>
\* An outline `lineThick` pixels thick, inside the rectangle.
DrawRectangleLinesEx(rec, lineThick, color) ==
    <<"DrawRectangleLinesEx", rec, lineThick, color>>
\* With round corners: roundness 100 makes a pill. 8 segments are plenty.
DrawRectangleRounded(rec, roundness, segments, color) ==
    <<"DrawRectangleRounded", rec, roundness, segments, color>>
\* The outline of the same.
DrawRectangleRoundedLines(rec, roundness, segments, color) ==
    <<"DrawRectangleRoundedLines", rec, roundness, segments, color>>

\* A filled triangle. Here its corners may be in any order.
DrawTriangle(v1, v2, v3, color) == <<"DrawTriangle", v1, v2, v3, color>>
\* The outline of a triangle.
DrawTriangleLines(v1, v2, v3, color) ==
    <<"DrawTriangleLines", v1, v2, v3, color>>
\* A regular polygon, such as a hexagon.
DrawPoly(center, sides, radius, rotation, color) ==
    <<"DrawPoly", center, sides, radius, rotation, color>>
\* The outline of a regular polygon.
DrawPolyLines(center, sides, radius, rotation, color) ==
    <<"DrawPolyLines", center, sides, radius, rotation, color>>
\* The same, `lineThick` pixels thick.
DrawPolyLinesEx(center, sides, radius, rotation, lineThick, color) ==
    <<"DrawPolyLinesEx", center, sides, radius, rotation, lineThick, color>>

\* Text, by its top left corner. raylib's font is at its best in sizes of 10, 20, 30...
DrawText(text, posX, posY, fontSize, color) ==
    <<"DrawText", text, posX, posY, fontSize, color>>
\* How many frames a second are being drawn.
DrawFPS(posX, posY) == <<"DrawFPS", posX, posY>>

\* Text with its middle at centerX. Not of raylib: a spec cannot measure text.
DrawTextCentered(text, centerX, posY, fontSize, color) ==
    <<"DrawTextCentered", text, centerX, posY, fontSize, color>>

\* A picture, by its top left corner. A tint of WHITE leaves it as it is.
DrawTexture(texture, posX, posY, tint) ==
    <<"DrawTexture", texture, posX, posY, tint>>
\* The same, with the position as a point.
DrawTextureV(texture, position, tint) ==
    <<"DrawTextureV", texture, position, tint>>
\* A picture turned about its corner, and larger or smaller.
DrawTextureEx(texture, position, rotation, scale, tint) ==
    <<"DrawTextureEx", texture, position, rotation, scale, tint>>
\* The part `source` of a picture: see SheetRec. A negative width shows it mirrored.
DrawTextureRec(texture, source, position, tint) ==
    <<"DrawTextureRec", texture, source, position, tint>>
\* The part `source` of a picture, made to fill `dest`, and turned about `origin`.
DrawTexturePro(texture, source, dest, origin, rotation, tint) ==
    <<"DrawTexturePro", texture, source, dest, origin, rotation, tint>>

\* A picture that is written in the spec, a string for each row. `colors` says the colour of each letter, and
\* what has none is see-through. Each dot is `scale` pixels wide; with a scale below 0 it is mirrored. Not of raylib.
DrawPixels(rows, posX, posY, scale, colors) ==
    <<"DrawPixels", rows, posX, posY, scale, colors>>

\* BeginMode2D: a frame seen by a camera.
Mode2D(camera, frame) == <<<<"BeginMode2D", camera>>, frame, <<"EndMode2D">>>>
\* BeginScissorMode: only what is inside this rectangle of a frame.
ScissorMode(x, y, width, height, frame) ==
    <<<<"BeginScissorMode", x, y, width, height>>, frame, <<"EndScissorMode">>>>

-----------------------------------------------------------------------------
(* In space. x goes right, y goes up, and z comes towards you. TLA+ has whole
   numbers only, so here lengths are in hundredths: 100 is raylib's 1.

   Solids are shaded, with the light from above and a little to the right,
   so that their sides can be told apart.                                  *)

\* A point in space, or a size.
Vector3(x, y, z) == <<x, y, z>>
\* The first plus the second.
Vector3Add(v1, v2) == <<v1[1] + v2[1], v1[2] + v2[2], v1[3] + v2[3]>>
\* Things look smaller as they are further away.
CAMERA_PERSPECTIVE  == 0
\* Things look as large wherever they are; fovy is then the height of what is seen.
CAMERA_ORTHOGRAPHIC == 1
\* An eye at `position` that looks at `target`. fovy is how much it sees from top to bottom, in degrees: 45 is usual.
Camera3D(position, target, up, fovy, projection) ==
    [position |-> position, target |-> target, up |-> up, fovy |-> fovy, projection |-> projection]
\* BeginMode3D: a frame in space, seen by a camera.
Mode3D(camera, frame) == <<<<"BeginMode3D", camera>>, frame, <<"EndMode3D">>>>
\* The same, with a camera that glides to where it is to be. Only the camera glides, not the frame.
SmoothMode3D(id, milliseconds, camera, frame) ==
    <<<<"Smooth", id, milliseconds, <<"BeginMode3D", camera>>>>, frame, <<"EndMode3D">>>>
\* A frame turned about a line through `origin` that goes along `axis`. In a Smooth it rolls. Not of raylib.
Turn3D(origin, axis, degrees, frame) == <<<<"BeginTurn3D", origin, axis, degrees>>, frame, <<"EndTurn3D">>>>

\* A line.
DrawLine3D(startPos, endPos, color) == <<"DrawLine3D", startPos, endPos, color>>
\* A triangle, which can be seen from both sides.
DrawTriangle3D(v1, v2, v3, color) == <<"DrawTriangle3D", v1, v2, v3, color>>
\* A piece of ground, by its middle. It can be seen from above.
DrawPlane(centerPos, size, color) == <<"DrawPlane", centerPos, size, color>>
\* A box, by its middle: width goes along x, height along y, and length along z.
DrawCube(position, width, height, length, color) == <<"DrawCube", position, width, height, length, color>>
\* The same, with the size as a point.
DrawCubeV(position, size, color) == <<"DrawCubeV", position, size, color>>
\* The edges of a box.
DrawCubeWires(position, width, height, length, color) ==
    <<"DrawCubeWires", position, width, height, length, color>>
\* The same, with the size as a point.
DrawCubeWiresV(position, size, color) == <<"DrawCubeWiresV", position, size, color>>
\* A ball.
DrawSphere(centerPos, radius, color) == <<"DrawSphere", centerPos, radius, color>>
\* A cylinder that stands on `position`. With a radiusTop of 0 it is a cone, and with 4 slices a pyramid.
DrawCylinder(position, radiusTop, radiusBottom, height, slices, color) ==
    <<"DrawCylinder", position, radiusTop, radiusBottom, height, slices, color>>
\* Lines on the ground, about the middle, to see where things are.
DrawGrid(slices, spacing) == <<"DrawGrid", slices, spacing>>
\* A picture that stands in space, and always faces the camera.
DrawBillboard(camera, texture, position, scale, tint) ==
    <<"DrawBillboard", camera, texture, position, scale, tint>>
\* The name of a model's file, beside the spec: .glb, .gltf, .obj, .iqm, .vox or .m3d. Models are not shaded.
DrawModel(model, position, scale, tint) == <<"DrawModel", model, position, scale, tint>>
\* A model turned about an axis, and larger or smaller along each.
DrawModelEx(model, position, rotationAxis, rotationAngle, scale, tint) ==
    <<"DrawModelEx", model, position, rotationAxis, rotationAngle, scale, tint>>

-----------------------------------------------------------------------------
(* Sound. Define Sound as a frame of these. It is an action, so it can
   compare x with x'.                                                      *)

\* The name of a sound's file, beside the spec: .wav, .ogg or .mp3.
PlaySound(sound) == <<"PlaySound", sound>>
\* A beep. Not of raylib.
PlayTone(frequency, milliseconds) == <<"PlayTone", frequency, milliseconds>>

\* The volume of a sound from now on, in percent.
SetSoundVolume(sound, volume) == <<"SetSoundVolume", sound, volume>>
\* How high it sounds, and how fast it goes: 200 is an octave up, and half as long.
SetSoundPitch(sound, pitch) == <<"SetSoundPitch", sound, pitch>>
\* Where it comes from: 0 is one side, 50 the middle, 100 the other.
SetSoundPan(sound, pan) == <<"SetSoundPan", sound, pan>>
\* A sound that slides from one frequency to another. The wave is "square", "sine", "triangle" or "noise". Not of raylib.
PlayToneEx(wave, frequency, endFrequency, milliseconds, volume) ==
    <<"PlayToneEx", wave, frequency, endFrequency, milliseconds, volume>>

-----------------------------------------------------------------------------
(* Music. Define Music as a frame of these, from the state: what is to be
   heard now. It goes on from tick to tick, round and round, and fades when
   it is no longer there.                                                  *)

\* The name of a file, beside the spec: .ogg, .mp3 or .wav.
PlayMusicStream(music) == <<"PlayMusicStream", music>>
\* Its volume, in percent.
SetMusicVolume(music, volume) == <<"SetMusicVolume", music, volume>>
\* A tune that needs no file: a sequence of frequencies, each so long; 0 is a rest. Not of raylib.
PlayTune(notes, milliseconds, wave, volume) == <<"PlayTune", notes, milliseconds, wave, volume>>
\* The frequency of a note, as MIDI counts them: 60 is the middle C, 69 the A of 440, and 12 more are an octave.
MidiNote(n) ==
    <<8372, 8870, 9397, 9956, 10548, 11175, 11840, 12544, 13290, 14080, 14917, 15804>>[(n % 12) + 1]
        \div 2 ^ (10 - n \div 12)

-----------------------------------------------------------------------------
(* What is seen, but is no part of the state, so that the checker never has
   to think of it. None of this is of raylib.

   Two more kinds of frame for Draw. Smooth glides from where the frame with
   the same id was drawn last to where it is now. Animation shows its frames
   one after another, for ever.                                            *)

\* The frame, gliding from where one with this id was drawn last.
Smooth(id, milliseconds, frame) == <<"Smooth", id, milliseconds, frame>>
\* One frame after another, each for so long, for ever.
Animation(milliseconds, frames) == <<"Animation", milliseconds, frames>>
\* The picture at an index, from 0, of a sheet of so many columns, for DrawTextureRec.
SheetRec(index, columns, width, height) ==
    Rectangle((index % columns) * width, (index \div columns) * height, width, height)

(* Define Effects as a frame of these. Like Sound, it is an action.        *)

\* Particles that fly out of a point, at up to `speed` pixels a second, and fade.
Burst(position, count, color, speed, milliseconds) ==
    <<"Burst", position, count, color, speed, milliseconds>>
\* Shake the whole picture, by up to so many pixels, less and less.
Shake(pixels, milliseconds) == <<"Shake", pixels, milliseconds>>
\* Fill the window with a colour that fades.
Flash(color, milliseconds)  == <<"Flash", color, milliseconds>>

-----------------------------------------------------------------------------
(* raymath, and what TLA+ leaves out.                                      *)

\* The smaller of two.
Min(a, b)              == IF a < b THEN a ELSE b
\* The larger of two.
Max(a, b)              == IF a > b THEN a ELSE b
\* Without its sign.
Abs(a)                 == IF a < 0 THEN -a ELSE a
\* -1, 0 or 1.
Sign(a)                == IF a < 0 THEN -1 ELSE IF a > 0 THEN 1 ELSE 0
\* The nearest to value that is from min to max.
Clamp(value, min, max) == IF value < min THEN min ELSE IF value > max THEN max ELSE value
\* value, going round from max to min: for a world whose edges meet.
Wrap(value, min, max)  == min + ((value - min) % (max - min))
\* Between start and end, by an amount in percent.
Lerp(start, end, amount) == start + (((end - start) * amount) \div 100)
\* The values of a function: what is in a sequence.
Range(f)               == {f[i] : i \in DOMAIN f}

\* Two vectors, added.
Vector2Add(v1, v2)      == <<v1[1] + v2[1], v1[2] + v2[2]>>
\* The way from v2 to v1.
Vector2Subtract(v1, v2) == <<v1[1] - v2[1], v1[2] - v2[2]>>
\* A vector so many times as long.
Vector2Scale(v, scale)  == <<v[1] * scale, v[2] * scale>>

-----------------------------------------------------------------------------
(* Collisions.                                                             *)

\* Do two rectangles overlap? Not if they only touch.
CheckCollisionRecs(rec1, rec2) ==
    /\ rec1.x < rec2.x + rec2.width  /\ rec2.x < rec1.x + rec1.width
    /\ rec1.y < rec2.y + rec2.height /\ rec2.y < rec1.y + rec1.height
\* Is a point in a rectangle?
CheckCollisionPointRec(point, rec) ==
    /\ point[1] >= rec.x /\ point[1] < rec.x + rec.width
    /\ point[2] >= rec.y /\ point[2] < rec.y + rec.height
\* Is a point in a circle, or on its edge?
CheckCollisionPointCircle(point, center, radius) ==
    LET dx == point[1] - center[1]
        dy == point[2] - center[2]
    IN  dx * dx + dy * dy <= radius * radius
\* Do two circles touch?
CheckCollisionCircles(center1, radius1, center2, radius2) ==
    CheckCollisionPointCircle(center1, center2, radius1 + radius2)
\* Does a circle touch a rectangle?
CheckCollisionCircleRec(center, radius, rec) ==
    CheckCollisionPointCircle(<<Clamp(center[1], rec.x, rec.x + rec.width),
                                Clamp(center[2], rec.y, rec.y + rec.height)>>, center, radius)
\* What two rectangles have in common; of no size if nothing.
GetCollisionRec(rec1, rec2) ==
    LET left   == Max(rec1.x, rec2.x)
        top    == Max(rec1.y, rec2.y)
        right  == Min(rec1.x + rec1.width, rec2.x + rec2.width)
        bottom == Min(rec1.y + rec1.height, rec2.y + rec2.height)
    IN  IF left < right /\ top < bottom THEN Rectangle(left, top, right - left, bottom - top)
        ELSE Rectangle(0, 0, 0, 0)
=============================================================================
