<!-- Made by  make pictures  from src/studio/cli.py and harness.py. Do not edit it here. -->
# Commands

## tgstudio new

```sh
tgstudio new [--template NAME] PATH
```

Start a new game: a small one that works, from a template for each kind of game.

| Option | |
|-|-|
| `--template NAME` | what to begin from: board, cards, defence, maze, platformer, puzzle, runner, shooter, space, stealth or story |

## tgstudio run

```sh
tgstudio run [--watch] [--record FILE] [--seed N] [--tps N] [--cfg FILE] GAME
```

Play a game.

| Option | |
|-|-|
| `--watch` | reload when the spec changes, keeping the state |
| `--record FILE` | save every state as a trace |
| `--seed N` | make the dice repeatable |
| `--tps N` | ticks per second |
| `--cfg FILE` | use this .cfg file |

## tgstudio check

```sh
tgstudio check [--replay] [--tps N] [--workers N] [--cfg FILE] GAME
```

Check every possible play.

| Option | |
|-|-|
| `--replay` | show what is found, as a game |
| `--tps N` | ticks per second |
| `--workers N` | processes that check (one per core) |
| `--cfg FILE` | use this .cfg file |

## tgstudio test

```sh
tgstudio test [--only TEXT] [--update] [--coverage] [--seconds N] [--workers N] GAME
```

Run the tests of a game, or of all in a folder.

| Option | |
|-|-|
| `--only TEXT` | the tests with this in their name |
| `--update` | write the snapshots anew |
| `--coverage` | say which IFs of the spec the tests take only one way |
| `--seconds N` | give up after this long |
| `--workers N` | processes that check (one per core) |

## tgstudio solve

```sh
tgstudio solve [--each] [--replay] [--play] [--seconds N] [--workers N] [--tps N] [--cfg FILE] GAME
```

Find the shortest play that makes the spec's Won true.

| Option | |
|-|-|
| `--each` | from every start by itself, such as each level |
| `--replay` | show what is found, as a game |
| `--play` | use the constants for playing, not checking |
| `--seconds N` | give up after this long |
| `--workers N` | processes that check (one per core) |
| `--tps N` | ticks per second |
| `--cfg FILE` | use this .cfg file |

## tgstudio explore

```sh
tgstudio explore [--goal EXPR] [--seconds N] [--workers N] [--cfg FILE] GAME
```

Say what is in a game: how large it is, where a player can get stuck, and what never happens.

| Option | |
|-|-|
| `--goal EXPR` | what to reach, instead of Won |
| `--seconds N` | give up after this long |
| `--workers N` | processes that check (one per core) |
| `--cfg FILE` | use this .cfg file |

## tgstudio levels

```sh
tgstudio levels [--within A..B] [--best N] [--seed N] [--goal EXPR] [--seconds N] [--workers N] [--cfg FILE] GAME
```

Search all that Init allows for the levels that take longest to win, or as long as you say.

| Option | |
|-|-|
| `--within A..B` | only levels whose shortest win takes this many ticks |
| `--best N` | how many to show (5) |
| `--seed N` | make the dice repeatable |
| `--goal EXPR` | what to reach, instead of Won |
| `--seconds N` | give up after this long |
| `--workers N` | processes that check (one per core) |
| `--cfg FILE` | use this .cfg file |

## tgstudio compare

```sh
tgstudio compare [--show EXPR] [--runs N] [--ticks N] [--seed N] [--seconds N] [--workers N] [--cfg FILE] GAME CHANGES...
```

Try a game with other numbers, such as  Jump=1..4 Gap=2,3  and say what each would be like.

| Option | |
|-|-|
| `--show EXPR` | also this expression, on average at the end of random plays |
| `--runs N` | runs (10) |
| `--ticks N` | ticks in a run (1000) |
| `--seed N` | make the dice repeatable |
| `--seconds N` | give up after this long |
| `--workers N` | processes that check (one per core) |
| `--cfg FILE` | use this .cfg file |

## tgstudio guide

```sh
tgstudio guide 
```

Print all that is to be known to write a game, for an assistant to read.

## tgstudio build

```sh
tgstudio build [--html] [-o FILE] GAME
```

Make a program, or with --html one web page, that is the game.

| Option | |
|-|-|
| `--html` | one HTML5 page, not a program |
| `-o FILE` | the file to write |

## tgstudio replay

```sh
tgstudio replay [--tps N] [--cfg FILE] GAME TRACE
```

Watch a trace that check or run --record saved.

| Option | |
|-|-|
| `--tps N` | ticks per second |
| `--cfg FILE` | use this .cfg file |

## tgstudio sim

```sh
tgstudio sim [--ticks N] [--runs N] [--seed N] [--cfg FILE] GAME
```

Play randomly without a window, checking the invariants.

| Option | |
|-|-|
| `--ticks N` | ticks in a run (1000) |
| `--runs N` | runs (10) |
| `--seed N` | make the dice repeatable |
| `--cfg FILE` | use this .cfg file |

## The words of a test

See [Testing](testing.md) for how they are used.

| Step | |
|-|-|
| `config` | FILE.cfg: use these constants, from the beginning. Without it, the ones for playing |
| `seed` | N: these dice, from the beginning. Without it, 1 |
| `start` | EXPR: the initial state that is like this |
| `given` | VARIABLE = EXPR: change the state, as if the game had come to it |
| `hold` | KEYS [N], KEYS until EXPR: hold them, as in `right+space`, for N ticks, or until it is true. With `where EXPR` after it, the dice fall that way |
| `press` | KEYS...: tap them, a tick for each; `up+space` is both at once. It can have `where EXPR` too |
| `wait` | [N], until EXPR: hold nothing |
| `point` | X Y, or an expression for a position: put the mouse there |
| `click` | The same, and press the left button |
| `play` | [N]: N ticks (1000) of a random player, who draws every frame, too |
| `replay` | FILE: what `tgstudio run --record` saved can still be played |
| `expect` | EXPR: it is true now. `draws COMMAND`, `plays COMMAND`: it is in this frame, or in the sounds and effects of the last tick, or the music; the name of a command alone will do. `not draws`, `not plays` |
| `snapshot` | [NAME]: the frame is what it was when `tgstudio test --update` wrote it down |
| `can` | EXPR [in N]: from here a player can, with luck, make it true; in N ticks, and in no fewer |
| `never` | EXPR: from here no player and no dice can make it true |
| `always` | can EXPR: wherever a player can get to from here, it can still be made true: there are no traps |
| `check` | [INVARIANT...]: every play keeps the invariants, those of the .cfg if none are named |
