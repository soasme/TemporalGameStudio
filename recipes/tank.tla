---- MODULE Tank ----
EXTENDS Kit

VARIABLES at, way
Init == at = <<320, 180>> /\ way = 0
Next == \E keys \in KeysDown({"left", "right", "up", "down"}) :
    LET to == Polar(at, way, -3 * Axis(keys, "up", "down"))
    IN  way' = (way + 3 * Axis(keys, "left", "right")) % 360 /\ at' = <<Clamp(to[1], 30, 610), Clamp(to[2], 60, 330)>>
Draw == <<Field, DrawRectanglePro(Rectangle(at[1], at[2], 44, 36), <<22, 18>>, way, DARKGREEN), DrawLineEx(at, Polar(at, way, 34), 8, BLACK), DrawCircleV(at, 11, LIME), Say("up and down drive, left and right turn")>>
Window == [title |-> "Tank", width |-> 640, height |-> 360, tps |-> 60]
====
