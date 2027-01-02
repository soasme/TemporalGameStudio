# Templates

There is a template for each kind of game: a small one that works. Every one is a file of forty to a hundred lines, with a small world to check and
tests that pass. Take the nearest, and change it into yours.

```sh
tgstudio new --template platformer mygame
tgstudio run --watch mygame/Mygame.tla
```

In the [playground](https://temporalgamestudio.julin.ai/new/), choose one under *Template*.

The changes below are to be put in place of what has the same name, one kind at a time. They run: the tests of the studio make each of
them, and play.

## Platformer

![Platformer](img/templates/platformer.png)

`tgstudio new --template platformer` ([spec](../templates/Platformer.tla), [tests](../templates/Platformer.test), [play](https://temporalgamestudio.julin.ai/new/?template=platformer))

**How it works.** The hero is a rectangle in units of a quarter of a cell. `Move` of the [Physics](reference.md#moving-among-solids) module takes him as far as he can go. `v` is how fast he falls, in halves, so that a jump has a curve.

**What to ask.** The level is text: draw a longer one, and `tgstudio solve` says whether it can be done. `always can Won`, in the tests, fails if you make a pit that nobody can climb out of.

**A higher jump, that cannot be cut short:**

```tla
Tick(keys) ==
    LET floor == v >= 0 /\ OnFloor(man, Near)
        fall  == IF floor THEN IF "up" \in keys THEN -8 ELSE 0 ELSE Min(6, 1 + v)
        dx    == (IF "right" \in keys THEN 1 ELSE 0) - (IF "left" \in keys THEN 1 ELSE 0)
        to    == Move(man, <<dx, fall \div 2>>, Near)
        under == CellsUnder(to, Cell)
    IN  IF under \cap Spikes # {}
        THEN man' = Begin /\ v' = 0 /\ coins' = CellsWith(Level, {"o"}) /\ UNCHANGED done
        ELSE /\ man' = to
             /\ v' = IF to.y = man.y + (fall \div 2) THEN fall ELSE 0
             /\ coins' = coins \ under
             /\ done' = (coins' = {} /\ under \cap Flag # {})
```

**Then try:**

- Ice: keep a speed across, and let it change slowly ([recipe](recipes.md#speed-up-and-slow-down)).
- Jump just after an edge ([recipe](recipes.md#jumps-that-forgive)).
- A lift: a solid whose place is a function of a clock.

## Shooter

![Shooter](img/templates/shooter.png)

`tgstudio new --template shooter` ([spec](../templates/Shooter.tla), [tests](../templates/Shooter.test), [play](https://temporalgamestudio.julin.ai/new/?template=shooter))

**How it works.** Shots and rocks are sets of cells. A tick moves each, and what is hit is left out of the new set. Whether a rock comes, and where, is left open, so the dice decide.

**What to ask.** Check a world of 3 by 4 with one rock: a mistake with shots that pass through rocks shows there as well as in a large one.

**Rocks that also drift:**

```tla
Fly(keys, taps) ==
    LET rise  == {<<s[1], s[2] - 1>> : s \in {s \in shots : s[2] > 0}}
                 \cup (IF "space" \in taps THEN {<<ship, Rows - 2>>} ELSE {})
        hit   == {r \in rocks : r \in rise \/ r \in shots}
        fall  == {<<(r[1] + (r[2] % 2)) % Cols, r[2] + 1>> : r \in rocks \ hit}
        down  == {r \in fall : r[2] = Rows - 1}
    IN  /\ ship' = Clamp(ship + (IF "right" \in keys THEN 1 ELSE 0) - (IF "left" \in keys THEN 1 ELSE 0), 0, Cols - 1)
        /\ shots' = {s \in rise : <<s[1], s[2]>> \notin rocks}
        /\ score' = score + Cardinality(hit)
        /\ lives' = Max(0, lives - Cardinality(down))
        /\ \E new \in IF Cardinality(rocks) < Most THEN {{}} \cup {{<<c, 0>>} : c \in 0..Cols-1} ELSE {{}} :
               rocks' = (fall \ down) \cup new
```

**Then try:**

- Rocks that take two shots: make each `<<column, row, hits>>`.
- A pause between shots ([recipe](recipes.md#a-cooldown)).
- A boss: one rock of many cells.

## Endless runner

![Endless runner](img/templates/runner.png)

`tgstudio new --template runner` ([spec](../templates/Runner.tla), [tests](../templates/Runner.test), [play](https://temporalgamestudio.julin.ai/new/?template=runner))

**How it works.** The road is a sequence of the columns ahead: each tick takes the first away and puts a new one at the end. Only what is on the screen is state.

**What to ask.** `Room` says when a cactus may come. Loosen it, and ask `never` whether there is a road that nobody can survive.

**Two cacti in a row, sometimes:**

```tla
Room   == \A i \in Ahead-3..Ahead-1 : road[i] = 0
```

**Then try:**

- Go faster with time: let the road move two columns when `run` is large.
- Coins above the cacti.
- Birds, that you have to run under.

## Puzzle

![Puzzle](img/templates/puzzle.png)

`tgstudio new --template puzzle` ([spec](../templates/Puzzle.tla), [tests](../templates/Puzzle.test), [play](https://temporalgamestudio.julin.ai/new/?template=puzzle))

**How it works.** A set of the lights that are on. A click takes the light and those beside it out of the set, or puts them in: `(s \ near) \cup (near \ s)`.

**What to ask.** Each board begins from none lit and three clicks, so it can be solved. `always can Won` shows that no click ever spoils it.

**Corners as well:**

```tla
Turn(s, c)   == LET near == {c} \cup (Around(c) \cap Board) IN (s \ near) \cup (near \ s)
```

**Then try:**

- Three colours instead of on and off: a function from cells to `0..2`.
- Say what the fewest clicks are: `solve` with the board as it is.
- Push crates instead: [Sokoban](../examples/Sokoban.tla).

## Board game

![Board game](img/templates/board.png)

`tgstudio new --template board` ([spec](../templates/Board.tla), [tests](../templates/Board.test), [play](https://temporalgamestudio.julin.ai/new/?template=board))

**How it works.** The board is a function from cells to stones. Your move and the answer are one step, so there are no half states.

**What to ask.** The other player puts a stone anywhere. `can Lost` is true, so that is enough to lose to, but not much of an opponent.

**An opponent who sees when you are about to win, or when he can:**

```tla
Answer(s) ==
    LET wins(who) == {c \in Free(s) : Has([s EXCEPT ![c] = who], who)}
        best      == IF wins("O") # {} THEN wins("O") ELSE IF wins("X") # {} THEN wins("X") ELSE Free(s)
    IN  IF Has(s, "X") \/ Free(s) = {} THEN {s} ELSE {[s EXCEPT ![c] = "O"] : c \in best}
```

**Then try:**

- Play it by two people: leave the answer out, and take turns.
- Four in a row, where stones fall down.
- Ask whether your opponent can be beaten at all: `can Won`.

## Card game

![Card game](img/templates/cards.png)

`tgstudio new --template cards` ([spec](../templates/Cards.tla), [tests](../templates/Cards.test), [play](https://temporalgamestudio.julin.ai/new/?template=cards))

**How it works.** The deck is a set, and drawing takes one out. There is no shuffling: which card comes is open, and open means dice.

**What to ask.** With four ranks, the checker goes through every order that the cards can come in.

**An ace counts high:**

```tla
Guess(up) ==
    \E c \in deck :
        LET worth(x) == IF x[1] = 1 THEN Ranks + 1 ELSE x[1]
            right == IF up THEN worth(c) >= worth(Last) ELSE worth(c) <= worth(Last)
        IN  /\ shown' = Append(shown, c)
            /\ deck' = deck \ {c}
            /\ state' = IF ~right THEN "lost" ELSE IF Len(shown) + 1 = Need THEN "won" ELSE "guess"
```

**Then try:**

- Bets: a purse, and a stake chosen with up and down.
- Twenty-one: add up what is shown, and choose to stop.
- A hand to choose from: a sequence, and an index into it.

## Story

![Story](img/templates/story.png)

`tgstudio new --template story` ([spec](../templates/Story.tla), [tests](../templates/Story.test), [play](https://temporalgamestudio.julin.ai/new/?template=story))

**How it works.** `Pages` is the whole story, as data. What you carry is a set of names, and a way can need one or give one.

**What to ask.** `always can Ended` finds the page from which there is no way out, however you came there and whatever you have.

**Begin somewhere else:**

```tla
Init   == page = "well" /\ bag = {} /\ choice = 1
```

**Then try:**

- Numbers as well as things: courage, time, coins.
- Remember where the reader has been, and say so in the text.
- Pictures: name a file for each page, and draw it first.

## Tower defence

![Tower defence](img/templates/defence.png)

`tgstudio new --template defence` ([spec](../templates/Defence.tla), [tests](../templates/Defence.test), [play](https://temporalgamestudio.julin.ai/new/?template=defence))

**How it works.** The road is written on the map with 1 to 9 and a to g, in order. A walker is how far along it he is, and his health.

**What to ask.** The small map is one straight road. `can Won` and `can lives = 1` say that it can be held, and need not be.

**Towers that reach further:**

```tla
Hit(w)  == Cardinality({t \in towers : Steps(Road[w[1]], t) <= 3})
```

**Then try:**

- Two kinds of towers: make each `<<cell, kind>>`.
- Walkers that are tougher as time goes on.
- Sell a tower for a coin.

## Stealth

![Stealth](img/templates/stealth.png)

`tgstudio new --template stealth` ([spec](../templates/Stealth.tla), [tests](../templates/Stealth.test), [play](https://temporalgamestudio.julin.ai/new/?template=stealth))

**How it works.** Nothing moves until you do. The guards are not in the state: `At(g, t)` says where one is at a turn, so `turn` is all there is to keep, and it goes round.
What they will see after your next step is dotted, so that being seen is your own fault.

**What to ask.** `tgstudio solve --each` finds the shortest way through each level. `tgstudio compare Stealth.tla Sight=1..4` says how far the guards may see:
with 3 cells, one of the two levels cannot be won any more.

**Dogs, that notice you on every side, but not far:**

```tla
Seen(g, t)  == {At(g, t)} \cup Beside(At(g, t))
```

**Then try:**

- A third level: a map, and the guards' cells beside it. `GuardsWalk` fails if one walks into a wall, or if `Round` does not suit his way.
- Walls that hide you, for guards that see further.
- A key and a door, or floor that gives way behind you. Then ask for traps.

## A ball in 3D

![A ball in 3D](img/templates/space.png)

`tgstudio new --template space` ([spec](../templates/Space.tla), [tests](../templates/Space.test), [play](https://temporalgamestudio.julin.ai/new/?template=space))

**How it works.** The state is flat: a cell, and the stars that are left. Only `Draw` knows of three dimensions, and `SmoothMode3D` lets the camera follow.

**What to ask.** What is true of the flat game is true of the one you see. So a 3D game is no harder to check than a board.

**See it from above, without perspective:**

```tla
Camera   == Camera3D(Vector3Add(At(ball, 0), <<0, 1000, 1>>), At(ball, 0), <<0, 1, 0>>, 900, CAMERA_ORTHOGRAPHIC)
```

**Then try:**

- Height: a second map of digits, and steps that can be climbed one at a time.
- Something that hunts the ball ([recipe](recipes.md#enemies-that-find-their-way)).
- A shadow, if anything leaves the ground ([recipe](recipes.md#a-fall-in-3d-with-a-shadow)).

## A maze in 3D, from your own eyes

![A maze in 3D, from your own eyes](img/templates/maze.png)

`tgstudio new --template maze` ([spec](../templates/Maze.tla), [tests](../templates/Maze.test), [play](https://temporalgamestudio.julin.ai/new/?template=maze))

**How it works.** Where you are, and which of four ways you face. The camera stands a little behind the middle of the cell and looks along `Way[facing]`.

**What to ask.** 304 states in all: `always can Won` is answered at once, so walls can be moved without fear.

**Brick by brick, in another colour:**

```tla
Paint(c) == IF (c[1] + c[2]) % 2 = 0 THEN <<90, 120, 150>> ELSE <<105, 135, 165>>
```

**Then try:**

- A map in the corner: draw the level small, after the 3D.
- Somebody else in the maze, as a `DrawBillboard`.
- Doors that close behind you. Then ask for traps.

## Connection game

![Connection game](img/templates/causeway.png)

`tgstudio new --template causeway` ([spec](../templates/Causeway.tla), [tests](../templates/Causeway.test), [play](https://temporalgamestudio.julin.ai/new/?template=causeway))

**How it works.** The board is a function from cells to stones. You join the left bank to the right with stones side by side. They join top to bottom, and may touch at a corner. `Grow` finds all that a chain reaches. Your click and their answer are one step.

**What to ask.** With that rule a full board always has a winner, so `never Tied` holds. `Causeway.bug.cfg` gives their stones your rule, side by side only, and `can Tied` is true: a board can fill up with neither across.

**An opponent who stops you when you are one stone from the bank:**

```tla
Answer(s) ==
    LET threat == {c \in Free(s) : Across([s EXCEPT ![c] = "X"])}
    IN  IF Across(s) \/ Free(s) = {} THEN {s}
        ELSE {[s EXCEPT ![c] = "O"] : c \in IF threat # {} THEN threat ELSE Free(s)}
```

**Then try:**

- A bigger board: `N = 7` in `Causeway.play.cfg`.
- Let them touch at a corner with a knight's step, and ask `never Tied` again.
- A stone that each player may take from the other once.

## Something else

Most ideas are two of these at once: a tower defence with cards, a story in a maze. Put the variables of both side by side, and give `Next` a part
for each. If it is none of these, `tgstudio new mygame` begins from almost nothing, and the [recipes](recipes.md) have pieces.
