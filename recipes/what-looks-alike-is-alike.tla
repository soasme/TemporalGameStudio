---- MODULE WhatLooksAlikeIsAlike ----
EXTENDS Kit

Things_ == << "crate", "chest", "crate", "skull", "crate", "skull" >>
Breaks == {"crate"}
Hurts  == {"skull"}
VARIABLES x, gone, hurt
Place(i) == 70 + 90 * i
Init == x = 60 /\ gone = {} /\ hurt = 0
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"space"}) :
    LET near == {i \in DOMAIN Things_ \ gone : Abs(Place(i) - x) < 46}
    IN  /\ x' = Clamp(x + 4 * Axis(keys, "left", "right"), 20, 620) /\ gone' = (IF "space" \in taps THEN gone \cup {i \in near : Things_[i] \in Breaks} ELSE gone)
        /\ hurt' = IF \E i \in near : Things_[i] \in Hurts /\ Abs(Place(i) - x) < 24 THEN 20 ELSE Max(0, hurt - 1)
Draw == <<Room, DrawSolids({Rectangle(0, 300, 640, 60)}), {DrawThing(Things_[i], Place(i), 278, 5) : i \in DOMAIN Things_ \ gone}, DrawHero(x, 300, 1, IF hurt > 0 THEN "hurt" ELSE "stand"), Say("space breaks what can be broken")>>
Window == [title |-> "What looks alike is alike", width |-> 640, height |-> 360, tps |-> 60]
====
