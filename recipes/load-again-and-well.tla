---- MODULE LoadAgainAndWell ----
EXTENDS Kit

VARIABLES shots, t, said      \* t: ticks of loading, 0 is none
Init == shots = 6 /\ t = 0 /\ said = ""
Next == \E taps \in KeysPressed({"space", "r"}) :
    LET r == "r" \in taps
    IN  IF t = 0 THEN /\ shots' = Max(0, shots - One("space" \in taps)) /\ t' = One(r \/ shots = 0) /\ UNCHANGED said
        ELSE IF r /\ t \in 40..52 THEN shots' = 6 /\ t' = 0 /\ said' = "quick!"
        ELSE IF t >= 100 THEN shots' = 6 /\ t' = 0 /\ said' = "" ELSE t' = t + 1 /\ said' = (IF r THEN "too soon" ELSE said) /\ UNCHANGED shots
Draw == <<Room, DrawThing("turret", 320, 170, 9), {DrawRectangle(230 + 28 * i, 250, 16, 34, IF i <= shots THEN GOLD ELSE DARKGRAY) : i \in 1..6}, IF t > 0 THEN <<DrawBar(220, 310, 200, 12, t, 100, WHITE), DrawRectangle(300, 308, 24, 16, <<100, 230, 130, 170>>)>> ELSE <<>>, DrawTextCentered(said, 320, 80, 30, LIME), Say("space shoots, r loads: and r again in the green")>>
Window == [title |-> "Load again, and well", width |-> 640, height |-> 360, tps |-> 60]
====
