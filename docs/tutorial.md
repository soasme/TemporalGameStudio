# From nothing to a checked game

In a quarter of an hour you write a small game, find a bug in it that you would not have
found by playing, and make a web page of it. You need no TLA⁺ to begin with.
[Download `tgstudio`](https://github.com/soasme/TemporalGameStudio#download) first. To try the ideas
before you install anything, the [playground](https://temporalgamestudio.julin.ai/new/) runs in your browser.

The game: stars fall, and you catch them in a basket.

## 1. A picture

Make a file `Catch.tla`:

```tla
---- MODULE Catch ----
EXTENDS Studio

VARIABLES x

Window == [title |-> "Catch", width |-> 320, height |-> 480, tps |-> 12]

Init == x = 4

Next == UNCHANGED x

Draw == <<
    ClearBackground(DARKBLUE),
    DrawRectangle(x * 32, 448, 64, 16, GOLD)
  >>
====
```

and play it:

```sh
tgstudio run --watch Catch.tla
```

A gold basket, that does nothing yet. The whole of a game is here:

- `VARIABLES` names what can change. It is all the state there is.
- `Init` says how it begins.
- `Next` says how one tick leads to the next. `UNCHANGED x` is what it says.
- `Draw` is the picture, as a value: a sequence of commands, between `<<` and `>>`. The names are
  [raylib's](reference.md).

`x` counts columns of 32 pixels, not pixels. A coarse world is easier to think about, and we shall
see that it is easier to check.

Leave the window open. With `--watch`, the game goes on with the new rules each time you save.

## 2. A player

Replace `Next` with these two:

```tla
Steer(keys) ==
    x' = Clamp(x + (IF "right" \in keys THEN 1 ELSE 0)
                 - (IF "left" \in keys THEN 1 ELSE 0), 0, 9)

Next ==
    \E keys \in KeysDown({"left", "right"}) : Steer(keys)
```

From here on it is the same each time: what has a name you know takes the place of the old, and what is
new goes in where it stands in the piece, as TLA⁺ wants a thing defined before it is used.

Save, and steer with the arrows.

`x'`, with a prime, is what `x` is after the tick. `\E keys \in ...` says *there are some keys*: there
is a player, who holds some of these keys. When you play, they are the ones you hold. Later, they
will be any at all.

## 3. A star

A star is a column and a row. Add it to the state, with a score and some lives:

```tla
VARIABLES x, star, score, lives

NewStar == (0..9) \X {0}

Init ==
    /\ x = 4
    /\ star \in NewStar
    /\ score = 0
    /\ lives = 3
```

`/\` is *and*. `star \in NewStar` says that the star is one of a set, and not which: any column, in
row 0. What a spec leaves open, the dice decide when you play.

Save now, and the studio complains, and shows where: *Next does not say what becomes of* the new variables.
A step has to say what happens to everything.

So let it fall, until it is in the last row, where it is caught or lost:

```tla
Caught == star[1] \in x' .. x'+1

Fall ==
    IF star[2] < 14
    THEN /\ star' = <<star[1], star[2] + 1>>
         /\ UNCHANGED <<score, lives>>
    ELSE /\ star' \in NewStar
         /\ score' = IF Caught THEN score + 1 ELSE score
         /\ lives' = IF Caught THEN lives ELSE lives - 1

Next ==
    \E keys \in KeysDown({"left", "right"}) : Steer(keys) /\ Fall

Draw == <<
    ClearBackground(DARKBLUE),
    DrawCircle(star[1] * 32 + 16, star[2] * 32 + 16, 12, YELLOW),
    DrawRectangle(x * 32, 448, 64, 16, GOLD),
    DrawText(score, 10, 10, 20, WHITE),
    DrawText(lives, 290, 10, 20, RED)
  >>
```

`Caught` looks at `x'`, so a basket that arrives in the last moment counts.

## 4. An end

It should stop when the lives are gone, or at ten stars, and begin again with space:

```tla
Won  == score = 10
Over == Won \/ lives = 0

Restart ==
    /\ x' = 4
    /\ star' \in NewStar
    /\ score' = 0
    /\ lives' = 3

Next ==
    IF Over
    THEN \E taps \in KeysPressed({"space"}) : "space" \in taps /\ Restart
    ELSE \E keys \in KeysDown({"left", "right"}) : Steer(keys) /\ Fall

Draw == <<
    ClearBackground(DARKBLUE),
    DrawCircle(star[1] * 32 + 16, star[2] * 32 + 16, 12, YELLOW),
    DrawRectangle(x * 32, 448, 64, 16, GOLD),
    DrawText(score, 10, 10, 20, WHITE),
    DrawText(lives, 290, 10, 20, RED),
    IF Over THEN DrawTextCentered(IF Won THEN "you win!" ELSE "space to try again", 160, 200, 20, WHITE)
    ELSE <<>>
  >>
```

`KeysDown` is what is held, and `KeysPressed` what was just pressed. An empty sequence,
`<<>>`, draws nothing.

## 5. Some life

The star jumps from row to row. Let it glide, and make some noise:

```tla
Star == DrawCircle(star[1] * 32 + 16, star[2] * 32 + 16, 12, YELLOW)

Draw == <<
    ClearBackground(DARKBLUE),
    IF star[2] = 0 THEN Star ELSE Smooth("star", 83, Star),
    Smooth("basket", 83, DrawRectangle(x * 32, 448, 64, 16, GOLD)),
    DrawText(score, 10, 10, 20, WHITE),
    DrawText(lives, 290, 10, 20, RED),
    IF Over THEN DrawTextCentered(IF Won THEN "you win!" ELSE "space to try again", 160, 200, 20, WHITE)
    ELSE <<>>
  >>

Sound ==
    IF score' > score THEN PlayTone(880, 80)
    ELSE IF lives' < lives THEN PlayTone(110, 300)
    ELSE <<>>

Effects ==
    IF score' > score THEN Burst(<<star[1] * 32 + 16, 448>>, 20, YELLOW, 180, 400)
    ELSE IF lives' < lives THEN Shake(8, 300)
    ELSE <<>>
```

`Smooth` draws its frame on the way from where it was to where it is, over 83 milliseconds, a
tick. `Sound` and `Effects` look at a tick, so they can compare `score'` with `score`. None of this is part
of the state: the game has as many states as before.

## 6. Every possible player

Nobody has caught ten stars yet, and already there is a bug. Say what should always hold:

```tla
InTheWindow == x >= 0 /\ x + 1 <= 9
```

The basket is two columns wide, `x` and `x + 1`, and there are ten, from 0 to 9. Now a file
`Catch.cfg`, to say what to check:

```cfg
INVARIANT InTheWindow
```

```sh
tgstudio check Catch.tla
```

```
Error: Invariant InTheWindow is violated.
```

In a moment the checker has played as every player there can be, against all dice, and
found that one can go too far. It saved the shortest play that does; watch it with
`tgstudio replay Catch.tla Catch.trace`. The mistake is in step 2: `Clamp(..., 0, 9)` stops the left
end of the basket, not the right. Fix it:

```tla
Steer(keys) ==
    x' = Clamp(x + (IF "right" \in keys THEN 1 ELSE 0)
                 - (IF "left" \in keys THEN 1 ELSE 0), 0, 8)
```

and check again. *No error has been found*, in any play, by anyone. It is not a
sample: there are no others.

## 7. Can it be won?

A checker can be asked for good things, too. We have said what `Won` is, so

```sh
tgstudio solve Catch.tla
```

finds the shortest way to win: the keys to press on each of 150 ticks. While you play, F6 gives
the next of them as a hint. If you make the game harder until it cannot be won, `solve` will say so.

## 8. Tests

What you know about the game now should stay true. Write it down, in `Catch.test`:

```test
test a star in the basket is a point
    given star = <<4, 14>>
    wait
    expect score = 1 /\ lives = 3
    expect plays Burst

test a basket that arrives in the last moment counts
    given star = <<6, 14>>
    hold right
    expect score = 1

test a star beside it costs a life
    given star = <<9, 14>>
    wait
    expect score = 0 /\ lives = 2

test ten stars win, and space starts again
    given score = 9
    given star = <<5, 14>>
    wait
    expect Won
    expect draws DrawTextCentered
    press space
    expect score = 0

test it can be won, and in no less than ten falls
    can Won in 150
```

```sh
tgstudio test Catch.tla
```

[Testing a game](testing.md) has the rest of the language.

## 9. Give it away

```sh
tgstudio build --html Catch.tla     # Catch.html: one page, for any web site or a disk
tgstudio build Catch.tla            # catch: a program
```

The page plays on phones, with a button for each key.

## Where to go from here

- [Writing a game](guide.md): cells and levels, moving among walls, cameras, sprite sheets, two sizes of world.
- [Reference](reference.md): every command, with a picture.
- The [examples](../examples), from Pong to a platformer. Take one and change it.
