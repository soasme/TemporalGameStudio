# Prototyping

A prototype is a question: *is this fun?*, *is it too hard?*, *does this rule make sense with that one?* The sooner it
answers, the better it is. Here is how to get from an idea to an answer, with an example.

## The loop

1. **Say the rule in a sentence.** "You can only move onto tiles of your own colour, and stepping changes your colour."
2. **Write only what the sentence needs.** Squares and circles will do. No menu, no sound, no levels.
3. **Play, and turn the numbers while you do.** F8, or the sliders in the playground. Go back with F4 and try the same moment again.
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

That is all of it, between `---- MODULE Colours ----`, `EXTENDS Studio` and `====`. Put it into `Colours.tla`, play it for a minute, and then:

```sh
$ tgstudio explore Colours.tla
looking at every state...
16 states, from 1 start, the furthest 8 ticks away. 1.9 ways on from each. (0.0 s)

Won can be reached in 8 ticks.
And from everywhere there is still a way to it: there are no traps.

Every IF of the rules goes both ways in any play.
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
67 states, from 1 start, the furthest 15 ticks away. 1.0 ways on from each. (0.0 s)

Won can be reached in 8 ticks.
But from 58 states (86%) there is no way to it any more. The soonest of these traps, after 1 ticks:
    right
    /\ me = <<2, 1>>
    /\ colour = 2
    /\ gone = {<<1, 1>>, <<2, 1>>}
...
```

Now it is a puzzle: the shortest win is as long as before, but most of what you can do is wrong, and you do not notice at once.
Two rules tried and judged, in less time than a menu takes elsewhere. Which of them is *fun* is still for you to say, by playing.

The first board that we wrote for this page looked fine, and could not be won at all. We would not have known.

## Find the numbers that feel right

Give a name to each number that you wonder about, on a line of its own, and say what it is:

```tla
Jump   == 6         \* how fast he leaves the ground
Speed  == 1         \* to the sides, in units a tick
Window == [title |-> "Mygame", width |-> 640, height |-> 288, tps |-> 20]
```

Those, `tps`, and the constants of the `.cfg` can be turned while you play. In the [playground](https://temporalgamestudio.julin.ai/new/?template=platformer)
they are sliders under the game. On your computer, F8 takes the next of them, and - and = change it. The game goes on from where
it was. What you turn is the text itself, so a number that feels right is already saved. One that does not work is put back, and you are told why.

Your fingers say which numbers feel right. The checker says which are possible:

```sh
$ tgstudio compare Platformer.tla Jump=4..7 Speed=1,2
 Jump  Speed     states  furthest  win in  traps   ends     breaks
    4      1        896        40   never   100%      0          -
    4      2      2,788        48   never   100%      0          -
    5      1     20,266       112      70     0%      0          -
    5      2     26,038        64      39     0%      0          -
    6      1     24,657       113      70     0%      0          -
    6      2     30,628        63      37     0%      0          -
    7      1     28,300       113      70     0%      0          -
    7      2     34,274        64      38     0%      0          -
```

With a jump of 4 nobody can reach the flag, however well they play, and 7 gives nothing that 6 did not. Each line looked at every play there is.
*Traps* are the states from which it cannot be won any more, *ends* those where nothing can happen, and *breaks* is
the invariant that some player can break. `--show score` adds what the score is, on average, after some random plays.

The playground asks the same under *Check it*: open *Compare numbers*, choose one, and say from what to what. The table fills row by row, a tap on
a value puts it into your game, and *Stop* keeps the rows that are there. It tries one number at a time, at most 20 values, and gives each of them up to three minutes.

## Levels that nobody drew

A level is what `Init` begins with. Leave it open, and there are as many levels as you like:

```
EXTENDS Studio, Grid, Randomization
Init == man = Home /\ rocks \in RandomSetOfSubsets(5000, 13, Cells(9, 7) \ {Home, Fish})
```

That is five thousand boards with some thirteen rocks each. Most of them are bad: many cannot be won, and most of the others are too easy. The checker
plays each to the end, in every way there is, and picks:

```sh
$ tgstudio levels --cfg Glide.search.cfg --within 8..12 --best 3 Glide.tla
5,000 levels, and 2,237 can be won, in 2 to 16 ticks.
252 of them in 8..12.

Levels == <<
    [rocks |-> {<<1, 6>>, <<1, 7>>, ...}],   \* 12 ticks, 22 states, 0% traps
```

What it prints is TLA+, to put into your spec. All six levels of [Glide](https://temporalgamestudio.julin.ai/glide/) ([spec](../examples/Glide.tla)) were found like this,
in half a minute. `--seed 2` looks at five thousand others.

In the playground, *Find dead ends* does this too, where `Won` is defined and `Init` allows more than one start: under its answer are the five starts that
take longest to win, each with a *Play* button that begins there.

## What to ask, and when

| You wonder | Ask |
|---|---|
| Is this level possible? | `tgstudio solve`, with `Won` defined |
| Are all my levels? | `tgstudio solve --each` |
| Where do I get more of them? | `tgstudio levels`, with an `Init` that leaves the level open |
| Which number is right here? | `tgstudio compare Game.tla Jump=4..7`, and `--show` for what a random player gets |
| Is it too easy? | how long the shortest win is, and how many traps there are: `tgstudio explore` |
| Does this rule ever matter? | `explore` lists the `IF`s that only ever go one way |
| Can a player break it? | write what must always hold as an invariant, and `tgstudio check` |
| Can it be lost by bad luck alone? | give the invariant that says so, and look at the dice in what it finds |
| Is there a strategy that is always right? | define what it does as a `Next` of its own, and check that it wins |
| Did my change break something? | `tgstudio test`: a claim that you wrote down once is asked each time |

## Keep it small

A checker sees every state, so what counts is how many there are. That is a good discipline for a prototype, too.

- **Cells before pixels.** A board of 10 by 10 has a hundred places. A window of 640 by 480 has three hundred thousand.
- **Two sizes of world.** A small one to ask questions of, in `Game.cfg`, and a large one to play in, in `Game.play.cfg`.
- **Only what matters is state.** Particles, glides, shakes and animations are not: see [effects](guide.md#seen-but-no-part-of-the-state).

## Show it to someone

In the playground, *Send it to a player* makes a link that opens the game and nothing else, as large as the phone. There is nothing
to install, and nothing is uploaded: the game is in the link. When something odd happens, or something good, the player taps *Send it back*, and you get a
link with the last part of the play in it. Open it, step through what was done, and press *Play on from here* where it became interesting.

*Share it with its rules* is for whoever wants to change them. `tgstudio build --html` makes one file that needs no web site at all, and
`tgstudio run --record` keeps a play on your own computer.

Watch what they try that you did not think of. Then ask the checker who else could.

## When the answer is yes

A spec that has been played and questioned is a good thing to build a big version from. It says what happens
in every case, including those that a description in words leaves out. Give it to whoever writes the
big one, with its tests, and with the recordings (`tgstudio run --record`) of plays that felt right.

Or stay: a small game that is right is a fine thing to finish. [Cavern](../examples/Cavern.tla) and
[Tumble](../examples/Tumble.tla) are about 200 lines each.
