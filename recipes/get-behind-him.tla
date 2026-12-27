---- MODULE GetBehindHim ----
EXTENDS Kit

VARIABLES me, foe, way, hit
Init == me = <<200, 200>> /\ foe = <<360, 200>> /\ way = 180 /\ hit = 0
Next == \E keys \in KeysDown({"left", "right", "up", "down"}), taps \in KeysPressed({"space"}) :
    LET left == Distance(Polar(foe, way - 5, 60), me)  right == Distance(Polar(foe, way + 5, 60), me)
        open == Distance(Polar(foe, way, 60), me) > 105
    IN  /\ me' = <<Clamp(me[1] + 5 * Axis(keys, "left", "right"), 20, 620), Clamp(me[2] + 5 * Axis(keys, "up", "down"), 60, 340)>>
        /\ way' = (way + (IF left < right THEN 359 ELSE IF left > right THEN 1 ELSE 0)) % 360 /\ UNCHANGED foe
        /\ hit' = IF "space" \in taps /\ Distance(me, foe) < 80 THEN (IF open THEN 20 ELSE -20) ELSE hit - Sign(hit)
Draw == <<Field, IF hit > 0 THEN DrawShape("brute", foe[1], foe[2], 5, WHITE) ELSE DrawThing("brute", foe[1], foe[2], 5), DrawRing(foe, 42, 52, way - 50, way + 50, 20, IF hit < 0 THEN WHITE ELSE BLUE), DrawHero(me[1], me[2] + 18, 1, "stand"), Say("space from behind. he turns slowly")>>
Sound == IF hit' = 20 THEN PlayToneEx("noise", 700, 100, 150, 70) ELSE IF hit' = -20 THEN PlayToneEx("sine", 1600, 1500, 120, 50) ELSE <<>>
Window == [title |-> "Get behind him", width |-> 640, height |-> 360, tps |-> 60]
====
