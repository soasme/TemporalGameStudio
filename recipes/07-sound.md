# Sound

Half of the feeling, and most games get it in their last week. Here it is one line.

## A sound for every verb
What you hear yourself do, you believe.

Leap, land, take, strike, no: a short sound for each, beginning in the same tick. `PlayToneEx` slides from one height to another, and up is good news.

Also: sound effects, audio feedback, jump sound.

```tla
VARIABLES y, v, coins, x
Init == y = 0 /\ v = 0 /\ x = 100 /\ coins = {200, 300, 400, 500}
Next == \E keys \in KeysDown({"left", "right"}), taps \in KeysPressed({"space"}) :
    LET up == IF y = 0 THEN (IF "space" \in taps THEN 14 ELSE 0) ELSE v - 1
    IN  /\ x' = Clamp(x + 5 * Axis(keys, "left", "right"), 20, 620) /\ y' = Max(0, y + up) /\ v' = (IF y + up <= 0 THEN 0 ELSE up)
        /\ coins' = IF coins = {} THEN {200, 300, 400, 500} ELSE {c \in coins : Abs(c - x) > 24 \/ y \notin 40..110}
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), {DrawThing("coin", c, 210, 4) : c \in coins}, DrawHero(x, 300 - y, 1, IF y > 0 THEN "jump" ELSE "stand"), Say("jump for the coins, with the sound on")>>
Sound == << IF y = 0 /\ y' > 0 THEN PlayToneEx("square", 260, 520, 120, 30) ELSE <<>>,
            IF y > 0 /\ y' = 0 THEN PlayToneEx("noise", 300, 100, 60, 40) ELSE <<>>,
            IF Cardinality(coins') < Cardinality(coins) THEN <<PlayToneEx("sine", 988, 988, 70, 50), PlayToneEx("sine", 1319, 1319, 220, 40)>> ELSE <<>> >>
```

## Never twice the same
The hundredth step does not sound like a machine.

Change the height a little each time, by five or ten percent, and never play the same one twice running. Leave the great sounds as they are: those are to be known again.

Also: pitch variation, random pitch, footsteps.

```tla
With == 1
VARIABLES x, last
Init == x = 100 /\ last = 1
Next == \E keys \in KeysDown({"left", "right"}), n \in 1..4 :
    LET to == Wrap(x + 4 * Axis(keys, "left", "right"), 0, 640)
    IN  x' = to /\ IF to \div 40 # x \div 40 THEN (n # last /\ last' = n) ELSE last' = last
Draw == <<Night, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(x, 300, 1, IF (x \div 20) % 2 = 0 THEN "run1" ELSE "run2"), Say("walk, and listen to the steps")>>
Sound == IF x' \div 40 # x \div 40 THEN PlayToneEx("noise", 400 + With * 45 * last', 120, 50 + With * 5 * last', 45) ELSE <<>>
```

## Each one higher than the last
A row of coins is a scale, and nobody stops in the middle of one.

Go up a step of the scale for each that follows soon after another, and begin again after a pause. Stop after an octave and a half.

Also: rising pitch, combo sound, coin streak.

```tla
With == 1
Scale == <<60, 62, 64, 67, 69, 72, 74, 76, 79>>
VARIABLES x, n, wait
Init == x = 40 /\ n = 0 /\ wait = 0
Next == \E keys \in KeysDown({"left", "right"}) :
    LET to  == Wrap(x + 5 * Axis(keys, "left", "right"), 0, 640)
        got == to \div 60 > x \div 60
    IN  x' = to /\ n' = (IF got THEN Min(n + 1, Len(Scale)) ELSE IF wait = 0 THEN 0 ELSE n) /\ wait' = IF got THEN 45 ELSE Max(0, wait - 1)
Draw == <<Meadow, DrawSolids({Rectangle(0, 300, 640, 60)}), {DrawThing("coin", 60 * i, 260, 4) : i \in ((x \div 60) + 1)..10}, DrawHero(x, 300, 1, IF (x \div 14) % 2 = 0 THEN "run1" ELSE "run2"), Say("run to the right without stopping")>>
Sound == IF x' \div 60 > x \div 60 THEN PlayTone(MidiNote(Scale[IF With = 1 THEN Max(1, n') ELSE 1]), 90) ELSE <<>>
```

## Music that knows
The nearer the danger, the more instruments.

`Music` is a value of the state, like the picture. Here a bass always plays, a tune joins in when he is near, and both hurry when he is very near.

Also: adaptive music, dynamic layers, tension.

```tla
VARIABLES x
Init == x = 60
Far == Abs(500 - x)
Next == \E keys \in KeysDown({"left", "right"}) : x' = Clamp(x + 4 * Axis(keys, "left", "right"), 20, 440)
Low  == <<MidiNote(40), 0, MidiNote(40), MidiNote(43), 0, MidiNote(40), MidiNote(38), 0>>
High == <<MidiNote(64), MidiNote(67), MidiNote(71), MidiNote(67), MidiNote(63), MidiNote(67), MidiNote(71), MidiNote(74)>>
Music == IF Far > 330 THEN PlayTune(Low, 260, "triangle", 40) ELSE IF Far > 160 THEN PlayTune(High, 200, "triangle", 35) ELSE PlayTune(High, 110, "square", 25)
Draw == <<Night, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawThing("brute", 520, 264, -6), DrawHero(x, 300, 1, IF (x \div 12) % 2 = 0 THEN "run1" ELSE "run2"), {DrawCircleLines(520, 264, r, <<220, 73, 73, 120>>) : r \in {180, 350}}, Say("walk up to him")>>
```

## Make room for what matters
The music steps back when somebody speaks.

Turn it down to a third within a tick, and bring it back slowly. `SetMusicVolume` is a part of the same value.

Also: ducking, sidechain, dialogue mix.

```tla
With == 1
VARIABLES say, level
Init == say = 0 /\ level = 60
Next == \E taps \in KeysPressed({"space"}) :
    say' = (IF "space" \in taps THEN 90 ELSE Max(0, say - 1)) /\ level' = IF say > 0 /\ With = 1 THEN 15 ELSE Min(60, level + 1)
Tune == <<MidiNote(60), MidiNote(64), MidiNote(67), MidiNote(72), MidiNote(67), MidiNote(64), MidiNote(62), MidiNote(65)>>
Music == PlayTune(Tune, 180, "triangle", level)
Draw == <<Room, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(200, 300, 1, "stand"), DrawHero(420, 300, -1, IF (say \div 6) % 2 = 1 THEN "jump" ELSE "stand"), IF say > 0 THEN <<DrawRectangleRounded(Rectangle(300, 170, 240, 60), 40, 6, WHITE), DrawTextCentered("listen to me!", 420, 190, 20, BLACK)>> ELSE <<>>, DrawBar(20, 330, 150, 8, level, 60, SKYBLUE), Say("space: she speaks")>>
Sound == IF say' > 0 /\ say' % 9 = 0 THEN PlayToneEx("square", 380 + 2 * Scatter(say), 330, 60, 60) ELSE <<>>
```

## You hear it before you see it
Every danger has a sound that comes first, by half a second at least.

A different one for each, so that ears can tell them apart. And always something to see as well, for those who play without sound.

Also: off-screen warning, audio cue, stereo.

```tla
With == 1
Warn == 35
VARIABLES t, side, x
Init == t = 0 /\ side = 1 /\ x = 320
Next == \E keys \in KeysDown({"left", "right"}), s \in {-1, 1} :
    t' = (t + 1) % 120 /\ side' = (IF t = 119 THEN s ELSE side) /\ x' = Clamp(x + 6 * Axis(keys, "left", "right"), 40, 600)
Danger == IF side = 1 THEN Rectangle(320, 40, 320, 260) ELSE Rectangle(0, 40, 320, 260)
Draw == <<Night, IF t >= 60 + Warn /\ t < 75 + Warn THEN DrawRectangleRec(Danger, <<255, 120, 90, 180>>) ELSE IF t \in 60..(60 + Warn) /\ With = 1 THEN DrawText("!", 320 + side * 280, 150, 60, RED) ELSE <<>>,
          DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(x, 300, 1, IF t \in (60 + Warn)..(75 + Warn) /\ (x > 320) = (side = 1) THEN "hurt" ELSE "stand"), Say("high is right, low is left: go to the other side")>>
Sound == IF With = 1 /\ t' = 60 THEN PlayToneEx("sine", IF side = 1 THEN 1100 ELSE 260, IF side = 1 THEN 1400 ELSE 200, 300, 70) ELSE IF t' = 60 + Warn THEN PlayToneEx("noise", 600, 60, 300, 80) ELSE <<>>
```

## Silence is louder
Stop everything, and then let it come.

A second without music before the great thing makes it half as great again. Follow it with something, unless the joke is that there is nothing.

Also: silence, mute, contrast, suspense.

```tla
VARIABLE t
Init == t = 0
Next == \E taps \in KeysPressed({"space"}) : t' = IF t = 0 THEN One("space" \in taps) ELSE (t + 1) % 200
Music == IF t = 0 THEN PlayTune(<<MidiNote(57), MidiNote(60), MidiNote(64), MidiNote(60)>>, 200, "triangle", 45) ELSE IF t < 80 THEN <<>> ELSE PlayTune(<<MidiNote(33), MidiNote(33), MidiNote(34), MidiNote(33)>>, 140, "square", 40)
Draw == <<Night, DrawSolids({Rectangle(0, 300, 640, 60)}), DrawHero(200, 300, 1, "stand"), IF t > 80 THEN DrawThing("brute", 440, 300 - Min(160, 14 * (t - 80)) \div 2 - 20, -14) ELSE DrawThing("door", 440, 252, 9), Say("space opens the door")>>
Effects == IF t' = 81 THEN <<Shake(16, 500), Flash(<<255, 90, 60, 90>>, 300)>> ELSE <<>>
Sound == IF t' = 81 THEN PlayToneEx("noise", 500, 30, 900, 95) ELSE IF t' = 1 THEN PlayToneEx("square", 90, 60, 400, 30) ELSE <<>>
```

## In tune with the song
Whatever you pick up is a note of the music.

Take the sounds from the chord that is playing now, and nothing can be out of tune. In a game of rhythm, let the sound wait for the next small beat, but never the deed.

Also: quantised, scale, musical feedback.

```tla
With == 1
Window == [title |-> "In tune with the song", width |-> 640, height |-> 360, tps |-> 40]
Chords == << <<48, 55, 60, 64>>, <<45, 52, 57, 60>>, <<41, 48, 53, 57>>, <<43, 50, 55, 59>> >>
VARIABLES t, hits
Bar == 1 + (t \div 64)
Init == t = 0 /\ hits = 0
Next == \E taps \in KeysPressed({"space"}) : t' = (t + 1) % 256 /\ hits' = IF "space" \in taps THEN (hits + 1) % 100 ELSE hits
Music == PlayTune([i \in 1..16 |-> MidiNote(Chords[1 + ((i - 1) \div 4)][1 + ((i - 1) % 4)])], 400, "triangle", 35)
Draw == <<Room, [i \in 1..4 |-> DrawRectangle(20 + 150 * (i - 1), 200, 140, 40, IF i = Bar THEN GOLD ELSE <<70, 74, 120>>)], DrawTextCentered(<<"C", "A minor", "F", "G">>[Bar], 320, 110, 50, WHITE), Say("press space as you like: it fits")>>
Sound == IF hits' # hits THEN PlayTone(MidiNote(IF With = 1 THEN Chords[Bar][1 + (hits % 4)] + 24 ELSE 61 + Scatter(hits) \div 7), 220) ELSE <<>>
```

## Where it comes from
Left is left, and far is quiet.

`SetSoundPan` and `SetSoundVolume` place the sound of a file. For a tone, the volume is a number in the call.

Also: spatial audio, panning, distance.

```tla
VARIABLES bee, t
Init == bee = 0 /\ t = 0
Next == \E m \in MousePosition(640, 360) : bee' = Distance(m, <<320, 200>>) /\ t' = (t + 1) % 12
Draw == <<Meadow, DrawHero(320, 220, 1, "stand"), {DrawCircleLines(320, 200, 60 * i, <<255, 255, 255, 120>>) : i \in 1..3}, DrawBar(20, 330, 200, 10, Max(0, 300 - bee), 300, GOLD), Say("bring the mouse near his ears")>>
Sound == IF t' = 0 THEN PlayToneEx("square", 210, 230, 190, Clamp(60 - bee \div 5, 0, 60)) ELSE <<>>
```

## A heart that beats
With little life left, you hear it.

Two low knocks, and quicker the worse it is. It needs no corner of the screen, and nobody has ever missed it.

Also: low health, heartbeat, tension.

```tla
VARIABLES life, t
Init == life = 100 /\ t = 0
Every == IF life > 40 THEN 0 ELSE 22 + life
Next == \E keys \in KeysDown({"left", "right"}) : life' = Clamp(life + Axis(keys, "left", "right"), 1, 100) /\ t' = IF Every = 0 \/ t >= Every THEN 0 ELSE t + 1
Draw == <<Room, DrawThing("heart", 320, 180, 14 + One(Every > 0 /\ t < 8) * 3), DrawBar(170, 290, 300, 14, life, 100, IF life > 40 THEN LIME ELSE RED), Say("left takes life, right gives it")>>
Sound == IF Every > 0 /\ (t' = 1 \/ t' = 10) THEN PlayToneEx("sine", 70, 45, 110, 90) ELSE <<>>
```

## An engine
Its sound is the speed.

A short tone in every few ticks, higher the faster it goes. A change of gear is a step down while the speed goes on up, and it feels like power.

Also: engine sound, revs, gears.

```tla
VARIABLES v, t
Init == v = 0 /\ t = 0
Gear == 1 + (v \div 50)
Turns == 50 + 3 * (v % 50) + 12 * Gear
Next == \E keys \in KeysDown({"space"}) : v' = Clamp(v + (IF "space" \in keys THEN 1 ELSE -2), 0, 199) /\ t' = (t + 1) % 4
Draw == <<ClearBackground(<<50, 54, 70>>), DrawRing(<<320, 210>>, 90, 104, 150, 390, 40, GRAY), DrawRing(<<320, 210>>, 90, 104, 150, 150 + (240 * v) \div 200, 40, ORANGE), DrawTextCentered(v, 320, 180, 50, WHITE), DrawTextCentered("gear " \o ToString(Gear), 320, 240, 20, GOLD), Say("hold space")>>
Sound == IF t' = 0 THEN PlayToneEx("square", Turns, Turns + 4, 75, 30) ELSE <<>>
```

## Hit it on the beat
A game that is a song.

Count time in ticks, and say how far from the beat the press was. Be generous: a tenth of a second is a hit, and a thirtieth is a perfect one.

Also: rhythm game, timing, judgement.

```tla
Beat == 30     \* ticks
VARIABLES t, last, n
Init == t = 0 /\ last = "" /\ n = 0
Next == \E taps \in KeysPressed({"space"}) :
    LET off == Min(t, Beat - t)  hit == "space" \in taps
    IN  /\ t' = (t + 1) % Beat /\ last' = (IF hit THEN (IF off <= 2 THEN "perfect" ELSE IF off <= 6 THEN "good" ELSE "missed") ELSE last) /\ n' = IF hit THEN (IF off <= 6 THEN n + 1 ELSE 0) ELSE n
Draw == <<Night, DrawRing(<<320, 190>>, 40, 46, 0, 360, 40, WHITE), DrawRing(<<320, 190>>, 40 + 3 * (Beat - t), 43 + 3 * (Beat - t), 0, 360, 40, GOLD), DrawTextCentered(last, 320, 290, 30, IF last = "perfect" THEN GOLD ELSE IF last = "good" THEN LIME ELSE GRAY), DrawTextCentered(n, 320, 170, 40, WHITE), Say("space when the rings meet")>>
Sound == << IF t' = 0 THEN PlayToneEx("noise", 900, 200, 50, 50) ELSE <<>>, IF n' > n THEN PlayTone(MidiNote(60 + (<<0, 3, 5, 7, 10>>[1 + (n % 5)])), 150) ELSE <<>> >>
```

## Songs that nobody wrote
Dice and a scale of five notes, and it is never wrong.

From one note go to a near one, on a scale that has no bad neighbours. A rule is a composer with little to say and all the time in the world.

Also: procedural music, generated melody.

```tla
Window == [title |-> "Songs that nobody wrote", width |-> 640, height |-> 360, tps |-> 5]
Scale == <<57, 60, 62, 64, 67, 69, 72, 74, 76, 79>>
VARIABLES at, past
Init == at = 5 /\ past = <<>>
Next == \E by \in {-2, -1, 0, 1, 1, 2} : at + by \in DOMAIN Scale /\ at' = at + by /\ past' = Append(IF Len(past) > 24 THEN Tail(past) ELSE past, at)
Draw == <<Night, [i \in DOMAIN past |-> DrawCircle(24 * i, 320 - 26 * past[i], 8, <<120 + 5 * i, 200, 255>>)], DrawCircle(24 * Len(past) + 24, 320 - 26 * at, 12, GOLD), Say("listen")>>
Sound == PlayToneEx("triangle", MidiNote(Scale[at']), MidiNote(Scale[at']), 260, 45)
```
