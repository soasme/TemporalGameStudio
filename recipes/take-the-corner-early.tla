---- MODULE TakeTheCornerEarly ----
EXTENDS Kit

With == 1
Window == [title |-> "Take the corner early", width |-> 640, height |-> 360, tps |-> 8]
Map == <<"################", "#......#.......#", "#.####.#.#####.#", "#.#..........#.#", "#.#.##.##.##.#.#", "#...#......#...#", "#.#.#.####.#.#.#", "#.#............#", "################">>
Open == CellsWith(Map, {"."})
Go(c, k) == <<c[1] + Toward[k][1], c[2] + Toward[k][2]>>
VARIABLES at, way, wish
Init == at = <<2, 2>> /\ way = "right" /\ wish = "right"
Next == \E taps \in KeysPressed(DOMAIN Toward) :
    LET ask  == IF taps # {} THEN CHOOSE k \in taps : TRUE ELSE IF With = 1 THEN wish ELSE way
        turn == Go(at, ask) \in Open
        now  == IF turn THEN ask ELSE way
    IN  /\ wish' = ask /\ way' = now /\ at' = IF Go(at, now) \in Open THEN Go(at, now) ELSE at
Draw == <<ClearBackground(<<28, 30, 52>>), {DrawRectangle(c[1] * 40 - 40, c[2] * 40 - 40, 38, 38, <<60, 64, 104>>) : c \in Open},
          Smooth("me", 125, DrawHero(at[1] * 40 - 21, at[2] * 40 - 4, 1, "stand")), DrawText(IF wish # way THEN "wants to go " \o wish ELSE "", 12, 334, 20, GOLD)>>
AlwaysInside == at \in Open
====
