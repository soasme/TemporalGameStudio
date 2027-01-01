# When it goes wrong

## Messages

| It says | It means |
|---|---|
| `Next does not say what becomes of lives` | In some way through `Next`, there is no `lives' = ...`. Add it, or `UNCHANGED lives` |
| `there is no operator called NewStar` | A misspelling, or it is defined further down than where it is used |
| `it is to use itself, write RECURSIVE Sum(_)` | An operator is not known inside its own definition, unless it is announced |
| `KeysDown and KeysPressed give a set of keys` | Write `"up" \in keys`, not `keys = "up"` |
| `Game.cfg:1: unexpected '<'` | A `.cfg` has only numbers, strings, names and sets. Define a sequence in the spec, and write `Level <- Small` |
| `precedence conflict between ops + and %` | TLA⁺ will not guess. Write `1 + (i % 2)` |
| `there is no key called "upp"` | The names are in the [guide](guide.md#input) |
| `not a frame: 5` | `Draw` gives something that is neither a command nor a sequence or set of them. Often it is an `IF` whose `ELSE` should be `<<>>` |
| `takes 5 arguments, given 4` | Look the command up in the [reference](reference.md) |
| `"blurple" is not a colour` | Use one of [these](reference.md#structures-and-colours), or `<<r, g, b>>` |
| `cannot apply Head to the empty sequence` | Ask for `s # <<>>` first |
| `Init has no solution` | Two parts of `Init` contradict each other, or a set that it chooses from is empty |
| `does not say what winning is` | `solve`, `explore` and hints want `Won == ...` |

While you play with `--watch`, a mistake stops the game and shows the line, and mending it goes on from where you were.

## It plays, but not as I meant

- **Nothing moves.** If no step is possible, the game stands still. Press F1 to see the state, and look for a part of `Next` that is never true:
  `x' = x + 1 /\ x' = 5` can only be when `x` is 4.
- **It moves by itself, at random.** Two parts of a `\/` are possible at once, and the dice decide. Give them guards that exclude each other.
- **A key works once and then not.** `KeysPressed` is only the moment that a key goes down. For as long as it is held, use `KeysDown`.
- **Everything is too fast.** `Window == [..., tps |-> 20]` sets the ticks in a second. Without it there are 60.
- **It jerks.** Put what moves into a `Smooth`, with the milliseconds of a tick: 50 at 20 ticks a second.
- **It glides across the whole window when it starts again.** Give the `Smooth` another name for each life or level: `Smooth(<<"hero", level>>, 50, ...)`.
- **A picture is not there.** The file has to be beside the spec, and named in it as text: `"cat.png"`.

## The checker never ends

There are too many states. `tgstudio check` prints how many it has found; if the number still grows after a minute, make the world smaller.

- Is there a number that only grows, such as a score, or a clock? Stop it at a goal, or leave it out with `VIEW` in the `.cfg`.
  If a clock only says where things are on their rounds, let it go round: `turn' = (turn + 1) % 40`.
- Smaller constants in `Game.cfg`: 4 by 4 finds nearly every mistake that 40 by 40 has.
- Larger steps. A thing that moves by 1 of 20 cells has a tenth of the states of one that moves by 1 of 200 pixels, and the same rules.
- One key at a time: `CONSTANT KeysPressed <- OneAtATime`.
- Let each level be checked by itself, as [Tumble](../examples/Tumble.tla) does.

## It is slow to play

`make bench` shows what a tick and a frame of the examples take. If yours take much longer, see
[When it is slow](guide.md#when-it-is-slow).

## Questions

**Do I have to know mathematics?** No more than sets and *and*, *or*, *not*. [TLA⁺ for game makers](tla.md) fits on a page or two.

**Is it a real engine?** It is small. raylib does the drawing, the sound and the window. What is unusual is that the game is a description that
can be asked questions. For a large game with much art, use a large engine, and prototype here.

**Can I use my own TLA⁺ tools?** Yes. The files are ordinary modules, and TLC reads them with the studio's `src/` as a library.

**What runs in the browser?** The same rules on the same checker, compiled to WebAssembly, and raylib likewise. Nothing is sent anywhere: a
shared link holds the game itself.

**Which systems?** The browser for anyone. The command line on Linux and macOS, x86-64 and arm64. A program that `tgstudio build` makes runs on the kind of
system it was made on; the page that `--html` makes runs everywhere.

**What did it find in your own games?** Levels that could not be finished, a ball that went through a paddle, and rules that never
applied. They are in the history of this repository.
