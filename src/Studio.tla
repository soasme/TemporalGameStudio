------------------------------- MODULE Studio -------------------------------
(***************************************************************************)
(* The standard library of Temporal Game Studio. EXTENDS Studio is all a game   *)
(* needs.                                                                  *)
(*                                                                         *)
(* This is ordinary TLA+ that TLC can read. The runtime replaces only the  *)
(* three input operators; see "Input" below.                               *)
(***************************************************************************)
EXTENDS Integers, Sequences, FiniteSets, TLC

-----------------------------------------------------------------------------
(* Input.

   The player is an existential quantifier:

       Next == \E keys \in Held({"left", "right"}) : Tick(keys)

   To TLC that means "any player": it explores every combination of keys on
   every tick. When you play, the runtime makes each of these sets a singleton
   holding what the player is actually doing.                              *)

Held(Keys)   == SUBSET Keys              \* the keys that are down
Tapped(Keys) == SUBSET Keys              \* the keys pressed since the last tick
Mouse(w, h)  == (0..w-1) \X (0..h-1)     \* the pointer, as <<x, y>>

-----------------------------------------------------------------------------
(* Drawing.

   A frame is one of
     - a command: a tuple that starts with the name of a raylib function
     - a sequence of frames, drawn in order
     - a set of frames, drawn in no particular order

   Colours are names ("gold") or tuples <<r, g, b>> and <<r, g, b, a>>.
   The operators below are shorthand. Any command in rules.py can also be
   written out: <<"DrawEllipse", 100, 100, 40, 20, "red">>.                 *)

Clear(color)                 == <<"ClearBackground", color>>
Rect(x, y, w, h, color)      == <<"DrawRectangle", x, y, w, h, color>>
Box(x, y, w, h, color)       == <<"DrawRectangleLines", x, y, w, h, color>>
Pill(x, y, w, h, r, color)   == <<"DrawRectangleRounded", x, y, w, h, r, color>>  \* r in percent
Circle(x, y, r, color)       == <<"DrawCircle", x, y, r, color>>
Ring(x, y, r1, r2, color)    == <<"DrawRing", x, y, r1, r2, color>>
Line(x1, y1, x2, y2, color)  == <<"DrawLine", x1, y1, x2, y2, color>>
Triangle(p, q, r, color)     == <<"DrawTriangle", p, q, r, color>>    \* p, q, r are <<x, y>>
Text(s, x, y, size, color)   == <<"DrawText", s, x, y, size, color>>  \* s may be any value
Label(s, x, y, size, color)  == <<"DrawTextCentered", s, x, y, size, color>>
Sprite(file, x, y, scale)    == <<"DrawTexture", file, x, y, scale>>  \* scale in percent

\* Draw a frame with (x, y) at the top left corner, zoomed by a percentage.
Camera(x, y, zoom, frame)    == <<<<"BeginMode2D", x, y, zoom>>, frame, <<"EndMode2D">>>>

-----------------------------------------------------------------------------
(* Sound. Define Sound == ... in your game: a frame of these commands. It is
   an action, so it can compare x with x'.                                 *)

Beep(hz, ms)                 == <<"PlayTone", hz, ms>>
Play(file)                   == <<"PlaySound", file>>

-----------------------------------------------------------------------------
(* Arithmetic and collections that games keep needing.                     *)

Min(a, b)          == IF a < b THEN a ELSE b
Max(a, b)          == IF a > b THEN a ELSE b
Abs(a)             == IF a < 0 THEN -a ELSE a
Sign(a)            == IF a < 0 THEN -1 ELSE IF a > 0 THEN 1 ELSE 0
Clamp(a, lo, hi)   == IF a < lo THEN lo ELSE IF a > hi THEN hi ELSE a
Range(f)           == {f[i] : i \in DOMAIN f}

\* Do two rectangles overlap?
Overlap(x1, y1, w1, h1, x2, y2, w2, h2) ==
    /\ x1 < x2 + w2 /\ x2 < x1 + w1
    /\ y1 < y2 + h2 /\ y2 < y1 + h1
=============================================================================
