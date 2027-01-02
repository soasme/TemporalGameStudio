------------------------------ MODULE Circuit -------------------------------
(* Race two rivals round an oval. Up drives, down brakes, left and right change lane. *)
EXTENDS Studio, Kit

CONSTANTS Loop,      \* length of one lap
          Laps, Lanes,
          Top,       \* the best speed, in length a tick
          Body        \* the length of a car: two in one lane stay this far apart
VARIABLE cars        \* you are car 1, and the rivals 2 and 3: each d (distance so far), v (speed), lane
vars == cars

Boost   == 1                 \* extra speed in the slipstream of a car ahead
Reach   == 3 * Body           \* close enough behind it to be in its slipstream
Goal    == Loop * Laps
Pace(i) == Top + 1 - i                            \* the speed a rival holds: rival 2 is the quicker
Window  == [title |-> "Circuit", width |-> 480, height |-> 340, tps |-> 20]

Start == <<[d |-> 0, v |-> 0, lane |-> 1], [d |-> 2 * Body, v |-> 0, lane |-> 1], [d |-> Body, v |-> 0, lane |-> 2]>>
Init == cars = Start
Over == \E i \in DOMAIN cars : cars[i].d >= Goal
Won  == Over /\ \A i \in DOMAIN cars : cars[i].d <= cars[1].d

\* One want for each car: a pedal and a lane change, -1, 0 or 1. A lane is taken if it is free by a car's length,
\* and no lower-numbered car takes it as well. Otherwise the car stays where it is.
Lane(want, i) ==
    LET to     == cars[i].lane + want[i][2]
        blocks == {j \in DOMAIN cars \ {i} : Abs(cars[j].d - cars[i].d) < Body /\
                     (cars[j].lane = to \/ (j < i /\ want[j][2] # 0 /\ cars[j].lane + want[j][2] = to))}
    IN  IF want[i][2] # 0 /\ to \in 1..Lanes /\ blocks = {} THEN to ELSE cars[i].lane
Draft(i)   == \E j \in DOMAIN cars : cars[j].lane = cars[i].lane /\ cars[j].d > cars[i].d /\ cars[j].d - cars[i].d <= Reach
Speed(c, pedal, cap) ==
    IF pedal = "gas" THEN IF c.v > cap THEN c.v - 1 ELSE Min(c.v + 1, cap)
    ELSE IF pedal = "brake" THEN Max(0, c.v - 2) ELSE IF pedal = "hold" THEN c.v ELSE Max(0, c.v - 1)

\* A car cannot pass one in its lane, or get closer to it than Body.
Drive(want, i) ==
    LET c     == cars[i]
        lane  == Lane(want, i)
        ahead == {cars[j].d - Body : j \in {j \in DOMAIN cars \ {i} : cars[j].d > c.d /\ Lane(want, j) = lane}}
        room  == IF ahead = {} THEN c.d + Top + Boost ELSE CHOOSE m \in ahead : \A n \in ahead : m <= n
        d     == Min(c.d + Speed(c, want[i][1], Top + IF Draft(i) THEN Boost ELSE 0), room)
    IN  [d |-> d, v |-> d - c.d, lane |-> lane]

Cruise(i) == IF cars[i].v < Pace(i) THEN "gas" ELSE "hold"
Next ==
    \E keys \in KeysDown({"up", "down"}), taps \in KeysPressed({"left", "right", "space"}), s2, s3 \in -1..1 :
        LET want == <<<<IF "up" \in keys THEN "gas" ELSE IF "down" \in keys THEN "brake" ELSE "coast",
                        (IF "left" \in taps THEN 1 ELSE 0) - (IF "right" \in taps THEN 1 ELSE 0)>>,
                      <<Cruise(2), s2>>, <<Cruise(3), s3>>>>
        IN  IF Over THEN "space" \in taps /\ cars' = Start
            ELSE cars' = [i \in DOMAIN cars |-> Drive(want, i)]

Spot(c) == LET a == 90 + (360 * (c.d % Loop)) \div Loop
                     rx == 129 - 26 * (Lanes - 3) + 26 * c.lane - 9
                     ry == 64 - 26 * (Lanes - 3) + 26 * c.lane - 9
                 IN  <<240 + (Cos(a) * rx) \div 1000, 170 + (Sin(a) * ry) \div 1000, a + 90>>
Liveries == <<RED, BLUE, ORANGE>>
Place == 1 + Cardinality({j \in DOMAIN cars : cars[j].d > cars[1].d})
Draw == <<
    ClearBackground(DARKGREEN),
    DrawEllipse(240, 170, 215, 150, DARKGRAY),
    DrawEllipse(240, 170, 207 - 26 * Lanes, 142 - 26 * Lanes, DARKGREEN),
    DrawLine(240, 312 - 26 * Lanes, 240, 320, WHITE),
    {Smooth(<<"car", i>>, 80, LET p == Spot(cars[i]) IN
        DrawRectanglePro(Rectangle(p[1], p[2], 22, 12), <<11, 6>>, p[3], Liveries[i])) : i \in DOMAIN cars},
    DrawText(<<"lap", Min(Laps, cars[1].d \div Loop + 1), "of", Laps>>, 10, 8, 20, WHITE),
    DrawText(<<"place", Place>>, 10, 32, 20, GOLD),
    IF cars[1].v > Top THEN DrawText("slipstream", 10, 60, 10, SKYBLUE) ELSE <<>>,
    IF Over THEN DrawTextCentered(IF Won THEN "you win, space to race again" ELSE "space to race again", 240, 160, 20, WHITE) ELSE <<>>
  >>
Sound   == IF cars'[1].v > Top /\ cars[1].v <= Top THEN PlayToneEx("triangle", 300, 700, 150, 50)
           ELSE IF cars'[1].v < cars[1].v - 1 THEN PlayToneEx("noise", 200, 100, 80, 40) ELSE <<>>
Effects == IF cars'[1].d \div Loop > cars[1].d \div Loop THEN Flash(<<255, 255, 255, 60>>, 150) ELSE <<>>

Apart   == \A i, j \in DOMAIN cars : i = j \/ cars[i].lane # cars[j].lane \/ Abs(cars[i].d - cars[j].d) >= Body
OnTrack == \A i \in DOMAIN cars : cars[i].lane \in 1..Lanes /\ cars[i].v \in 0..Top + Boost
=============================================================================
