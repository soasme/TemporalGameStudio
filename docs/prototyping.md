# Prototyping

A prototype is a question: *is this fun?*, *is it too hard?*, *does this rule make sense with that one?* The sooner it
answers, the better it is. Here is how to get from an idea to an answer, with an example.

## The loop

1. **Say the rule in a sentence.** "You can only move onto tiles of your own colour, and stepping changes your colour."
2. **Write only what the sentence needs.** Squares and circles will do. No menu, no sound, no levels.
3. **Play, with `--watch`.** Change numbers while you play. Go back with F4 and try the same moment again.
4. **Ask.** `explore` says how big the thing is, what the shortest win is, and where it can no longer be won.
5. **Decide.** Keep the rule, bend it, or throw it away. It took ten minutes.

## An example: colour steps

The idea: a board of three colours. You may step onto a tile that has your colour, or the next one round. Stepping
onto the next one makes it yours.

```tla
VARIABLES me, colour
Board  == << <<2, 2, 3, 1>>, <<3, 1, 1, 1>>, <<1, 3, 3, 3>>, <<2, 2, 1, 2>> >>
Paint  == <<RED, GOLD, BLUE>>
Way    == [left |-> <<-1, 0>>, right |-> <<1, 0>>, up |-> <<0, -1>>, down |-> <<0, 1>>]
Tile(c) == Board[c[2]][c[1]]

Init == me = <<1, 1>> /\ colour = Tile(<<1, 1>>)
Next == \E taps \in KeysPressed(DOMAIN Way) : \E k \in taps :
    LET to == <<me[1] + Way[k][1], me[2] + Way[k][2]>>
    IN  /\ to \in (1..4) \X (1..4)
        /\ Tile(to) \in {colour, (colour % 3) + 1}
        /\ me' = to /\ colour' = Tile(to)
Won == me = <<4, 4>>

Draw == <<
    ClearBackground(DARKGRAY),
    {DrawRectangle(c[1] * 80, c[2] * 80 - 40, 76, 76, Paint[Tile(c)]) : c \in (1..4) \X (1..4)},
    Smooth("me", 90, DrawCircle(me[1] * 80 + 38, me[2] * 80 - 2, 20, WHITE))
  >>
```

That is all of it. Play it for a minute, and then:

```sh
$ tstudio explore Colours.tla
looking at every state...
16 states, from 1 start, the furthest 8 ticks away. 1.9 ways on from each.

Won can be reached in 8 ticks.
And from everywhere there is still a way to it: there are no traps.
```

This is a finding. The shortest way is eight steps, which is good, but there are no traps: whatever you do, you can still win, so there is
nothing to think about. The rule is a maze, not a puzzle. What if a tile can be stepped on only once?

```tla
VARIABLES me, colour, gone

Init == me = <<1, 1>> /\ colour = Tile(<<1, 1>>) /\ gone = {<<1, 1>>}
Next == \E taps \in KeysPressed(DOMAIN Way) : \E k \in taps :
    LET to == <<me[1] + Way[k][1], me[2] + Way[k][2]>>
    IN  /\ to \in ((1..4) \X (1..4)) \ gone
        /\ Tile(to) \in {colour, (colour % 3) + 1}
        /\ me' = to /\ colour' = Tile(to) /\ gone' = gone \cup {to}

Draw == <<
    ClearBackground(DARKGRAY),
    {DrawRectangle(c[1] * 80, c[2] * 80 - 40, 76, 76, Paint[Tile(c)]) : c \in ((1..4) \X (1..4)) \ gone},
    Smooth("me", 90, DrawCircle(me[1] * 80 + 38, me[2] * 80 - 2, 20, WHITE))
  >>
```

```
67 states, from 1 start, the furthest 15 ticks away. 1.0 ways on from each.

Won can be reached in 8 ticks.
But from 58 states (86%) there is no way to it any more. The soonest of these traps, after 1 ticks:
    right
```

Now it is a puzzle: the shortest win is as long as before, but most of what you can do is wrong, and you do not notice at once.
Two rules tried and judged, in less time than a menu takes elsewhere. Which of them is *fun* is still for you to say, by playing.

The first board that we wrote for this page looked fine, and could not be won at all. We would not have known.

## What to ask, and when

| You wonder | Ask |
|---|---|
| Is this level possible? | `tstudio solve`, with `Won` defined |
| Are all my levels? | `tstudio solve --each` |
| Is it too easy? | how long the shortest win is, and how many traps there are: `tstudio explore` |
| Does this rule ever matter? | `explore` lists the `IF`s that only ever go one way |
| Can a player break it? | write what must always hold as an invariant, and `tstudio check` |
| Can it be lost by bad luck alone? | give the invariant that says so, and look at the dice in what it finds |
| Is there a strategy that is always right? | define what it does as a `Next` of its own, and check that it wins |
| Did my change break something? | `tstudio test`: a claim that you wrote down once is asked each time |

## Keep it small

A checker sees every state, so what counts is how many there are. That is a good discipline for a prototype, too.

- **Cells before pixels.** A board of 10 by 10 has a hundred places. A window of 640 by 480 has three hundred thousand.
- **Two sizes of world.** A small one to ask questions of, in `Game.cfg`, and a large one to play in, in `Game.play.cfg`.
- **Only what matters is state.** Particles, glides, shakes and animations are not: see [effects](guide.md#seen-but-no-part-of-the-state).

## Show it to someone

`tstudio build --html` makes one file. Send it, or put it on a page: it plays on phones. In the playground, *Share as a link* puts the
game into a link, with its rules, so that whoever gets it can change them.

Watch them play, and write down what they try that you did not think of. Then ask the checker who else could.

## When the answer is yes

A spec that has been played and questioned is a good thing to build a big version from. It says what happens
in every case, including those that a description in words leaves out. Give it to whoever writes the
big one, with its tests, and with the recordings (`tstudio run --record`) of plays that felt right.

Or stay: a small game that is right is a fine thing to finish. [Cavern](../examples/Cavern.tla) and
[Tumble](../examples/Tumble.tla) are about 200 lines each.
