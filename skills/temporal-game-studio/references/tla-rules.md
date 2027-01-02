# TLA+ rules and `tgstudio` quick reference

Use `tgstudio guide` for the complete operator list from `src/Studio.tla`, `src/Grid.tla`, `src/Physics.tla`, and `src/Kit.tla`. Keep these rules in mind while writing and checking specs.

## Core game idioms

- **Player input.** Real-time games use `\E keys \in KeysDown({"left", "right"}) : ...` so the world still ticks when `keys = {}`. Turn-based games use `\E taps \in KeysPressed(K) : \E k \in taps : Step(k)`.
- **Input is always a set.** Test `"left" \in keys`, never `keys = "left"`.
- **Dice.** Nondeterminism (`food' \in FreeCells`, `d \in 1..6`) rolls randomly during play and explores every branch during checking. Unintended overlapping `\/` branches act like dice; exclude them explicitly (`(~over /\ Play) \/ (over /\ Again)`).
- **Drawing.** `Draw` is a pure function of the current state (no `x'`). Later items draw on top. Begin with `ClearBackground(...)` or a `Kit` backdrop (`Meadow`, `Night`, `Room`, `Field`, `Space`).
- **Audio and particles.** `Sound` and `Effects` describe the transition and may read both `x` and `x'`. Return `<<>>` for nothing, never `FALSE`.
- **Tunable constants.** Define numbers on lines of their own (`Jump == 6`). They appear as live sliders (F8 / playground) and work with `tgstudio compare`.
- **Window and persistence.** `Window == [title |-> "Name", width |-> 640, height |-> 360, tps |-> 60]`. `Kept == {"best"}` preserves variables across restarts.

## Common TLA+ mistakes to avoid

- **Precedence conflicts.** Always parenthesize `1 + (5 % 2)`, `(5 * 8) \div 10`, `(UNION {{1}}) \ {1}`, `({1} \cup {2}) \ {1}`, and `(a /\ b) \/ (c /\ d)`. Never mix `/\` and `\/` on one line without parentheses.
- **Integers only.** `\div` floors below zero: `(0 - 7) \div 2 = -4`, while `-7 \div 2 = -3`. Keep scale/zoom/volume in percent and angles in degrees.
- **1-based indexing.** Sequences and `Grid` cells start at `1` (`<<1, 1>>` is the top-left corner).
- **Strings cannot be indexed.** Represent tile maps as sequences of row strings and use `CellsWith(Level, {"#"})` from `Grid`.
- **Identical set items collapse.** Give entities unique IDs (`<<id, x, y>>`) so two at the same coordinates do not merge in a set.
- **Unbounded counters break checking.** Wrap repeating clocks with `%`, cap counters, or add `VIEW` / `CONSTRAINT Small` in the `.cfg` file.
- **`KeysPressed` and `KeysDown` belong in `Next` only.** Never call them inside `Draw`, `Sound`, or `Effects`.

## Commands

| Command | Purpose |
|---|---|
| `tgstudio new --template <kind> <dir>` | Start from `platformer`, `shooter`, `maze`, `space`, `runner`, `puzzle`, `board`, `cards`, `story`, `defence`, or `stealth` |
| `tgstudio run --watch Game.tla` | Play with live reload (F1 state, F2 pause, F3 step, F4 rewind, F5 restart, F6 hint, F7 mute, F8 sliders) |
| `tgstudio check Game.tla` | Check invariants and deadlocks across every possible play (`--replay` shows counterexample) |
| `tgstudio solve Game.tla` | Find the shortest play to `Won` (`--replay` plays it, `--each` checks every level) |
| `tgstudio explore Game.tla` | Count states, find traps (softlocks) where `Won` is unreachable, and list one-sided `IF` branches |
| `tgstudio compare Game.tla Jump=4..7` | Compare solvability, shortest win, and trap count across parameter values |
| `tgstudio levels Game.tla` | Search `Init` for solvable levels (`--within 8..12`) |
| `tgstudio test Game.tla` | Run `.test` assertions (`start ...`, `press ...`, `expect ...`, `never ...`, `always can Won`) |
| `tgstudio sim Game.tla` | Headless random play smoke check for CI |
| `tgstudio build --html Game.tla` | Bundle into one self-contained HTML5 page |
| `tgstudio guide` | Print the full language, operator, and error reference |

## Writing `.test` files

- A test starts from one initial state. If `Init` chooses a level, write `start level = 2`.
- When a game allows restarting after losing, `always can Won` can pass by restarting; check traps from a specific state with `never` and `can` to catch softlocks inside a single attempt.
- Use `VIEW` in the `.cfg` file (for example, omitting a step counter) when solving puzzles with `tgstudio solve` or F6 hints so equivalent board states collapse.
