# Testing a game

A game that is a pure description of states and steps is easy to test: put it
in a state, press keys, look at the state. It can also be *asked* things that no
other engine can answer, such as whether a level can be finished at all.

The tests of `Snake.tla` are in `Snake.test`, beside it:

```
test eats and grows
    given food = <<3, 1>>
    hold right where food = <<9, 9>>
    expect Len(snake) = 3
    expect plays Burst

test dies on the wall
    hold up until phase = "dead"
    press space
    expect phase = "play"
```

```sh
tgstudio test Snake.tla            # or a folder, for all the games in it
tgstudio test --only wall Snake.tla
```

```
Snake.test
  ok    eats and grows
  FAIL  dies on the wall
        Snake.test, line 11, after 2 ticks:
          expect phase = "play"
        phase is "dead", not "play"
        The state:
          /\ snake = <<<<2, 1>>, <<1, 1>>>>
          ...
```

No window opens, so tests run as well on a server. The command fails if a test does.

## The language

A line that begins with `test` begins a test, and the rest of it is its name. Each
line after that is a step: a word, and what it is about. A line that is further in
goes on with the step before it. `\*` begins a comment. Steps before the first test
are done at the start of every test.

What is expected, and every value, is TLA+, evaluated in the game's own module:
all of its operators and constants are there to be used.

### Beginning

Every test starts in an initial state, with the constants you play with
(`Snake.play.cfg` if there is one), and the same dice each time.

    given food = <<3, 1>>          change a variable, as if the game had come to it
    start piece.kind = "I"         the initial state that is like this
    config Snake.cfg               other constants, such as a smaller world
    seed 7                         other dice

### Playing

    press space                    tap a key, for one tick
    press left left up             one after another
    press up+space                 two at once
    hold right 10                  hold a key for ten ticks
    hold right until x = 100       until something is true (after one tick at least)
    wait 5                         press nothing; `wait until` too
    click 40 30                    the left button, at a place
    point 40 30                    only the mouse
    play 500                       500 ticks of a player who presses anything

Dice fall as the seed says. Where a test needs them to fall one way, say what the next
state is to be like: `press space where ball.dx > 0`. The invariants of the `.cfg` are watched
after every tick, and a test in which one breaks has failed.

### Looking

    expect lives = 2
    expect draws DrawText("length 3", 6, 3, 20, LIGHTGRAY)
    expect not draws DrawCircle
    expect plays PlayTone
    snapshot

`draws` looks in the frame, and `plays` in the sounds and effects of the last tick. Give them
a whole command, or its name.

`snapshot` holds the whole frame to what it was. `tgstudio test --update` writes the frames
into `Snake.snapshots/`, as text with a command on each line, so that a change to a picture
can be read in a diff. Keep them with the spec.

### Asking the checker

These look at *every* way to go on from where the test is: every player, and every dice.

    can Won                        there is a way
    can Won in 23                  and the shortest takes 23 ticks
    never lives < 0                there is no way
    always can Won                 wherever one can get to from here, there is still a way: no traps
    check                          every play from the beginning keeps the invariants

This is how to hold on to a level's design. From [Cavern](../examples/Cavern.test):

```
test level 3
    config Cavern.cfg
    start level = 3
    can Won in Best[level]
```

If a change to the jump makes the level impossible, or opens a way round, this
fails and shows the keys. The checker needs a small world to answer soon, so such tests often begin
with `config`. It gives up after 60 seconds; `--seconds` changes that.

Mind that `never` means no player at all. If the game can be restarted, a player who restarts it counts.

### Recordings

    replay bug.trace               what was recorded can still be played, step for step

Record one with `tgstudio run --record bug.trace Snake.tla`. A trace that `tgstudio check` saved
will do too, though once the bug is fixed the test should then fail.

## What the tests miss

    tgstudio test --coverage Snake.tla

```
  24 of the 26 ways that the IFs of the spec can go (92%)
    Snake.tla, line 45: IF free = {}   was never TRUE
    Snake.tla, line 75: IF phase = "won"   was never TRUE
```

Each `IF` can go two ways. This says which way the tests never went, by playing or drawing: here, that no
test fills the board. `tgstudio explore` asks the same of *every* play, so what it finds can
never happen at all:

```
What never happens in any play:
    Pong.tla, line 59: IF Touches(0, left', x, y)   is never TRUE
```

That was a mistake of ours. In the small Pong that we checked, the ball went two units at a time, and
stepped over the paddle. Every invariant held.

## What to test

- Small steps that you would explain to someone: *a ball past the paddle is a point for the other side*.
- Claims about all plays, as invariants in the `.cfg`: *nothing is ever inside a wall*. `check` covers those.
- That good things are possible: `can Won`, `can score[1] = Goal`. An invariant holds easily in a world
  where nothing happens.
- The screens that matter, with `snapshot`.

Each game in [examples](../examples) has a file of tests to start from. All the words are in the
[list of commands](commands.md#the-words-of-a-test).
