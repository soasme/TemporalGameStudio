---
name: temporal-game-studio
description: Prototypes, designs, tunes, and model-checks games in TLA+ with Temporal Game Studio (`tgstudio`). Uses the 20 game design mechanics and 280 playable recipes to make prototypes more engaging, writes concise specs that run and verify under one evaluator, and proves reachability, softlocks, and invariants. Use when the user asks to prototype a game in TLA+, make a game more fun or engaging, check for traps or softlocks, verify levels or mechanics with `tgstudio`, or tune game feel and difficulty.
license: MIT
compatibility: Needs tgstudio (Temporal Game Studio CLI, Linux or macOS) or the browser playground at https://temporalgamestudio.julin.ai/new/.
---

# Prototype and check games with Temporal Game Studio

You prototype games as TLA+ rules and check them with `tgstudio`. Every claim about whether a game can be won, broken, or softlocked must come from the checker's output, not from reading the spec alone.

## 1. Set up

Check whether `tgstudio` is installed:

```sh
tgstudio --help
```

If it is missing on Linux or macOS, install the latest release binary from `https://github.com/soasme/TemporalGameStudio/releases/latest` (or run `make && make install` from a clone). On macOS, clear quarantine after a browser download with `xattr -d com.apple.quarantine tgstudio`.

When you have a shell with `tgstudio`, run `tgstudio guide` once and read it before writing a spec. When you do not have a shell (or are on Windows), fetch `https://temporalgamestudio.julin.ai/llms.txt` if possible, and emit `.tla` and `.cfg` files ready for the [playground](https://temporalgamestudio.julin.ai/new/).

## 2. Read first or start small

- For an existing game, read its `.tla`, `.cfg`, and `.test` files first. Name which mechanics from [references/mechanics.md](references/mechanics.md) it already uses and where players can stall, lose unfairly, or find one dominant move.
- For a new idea, state the core rule in one sentence before writing code. Start from the closest template (`tgstudio new --template <kind> <dir>`, where `<kind>` is `platformer`, `shooter`, `maze`, `space`, `runner`, `puzzle`, `board`, `cards`, `story`, `defence`, or `stealth`), or write a 50-line module extending `Kit` (which brings `Studio`, `Grid`, `Physics`, helpers, and pixel sprites).

## 3. Choose mechanics and check their pitfalls

When the user asks how to make a game more fun, fix a flat reward or defeat screen, or expand a mechanic:

1. Read [references/mechanics.md](references/mechanics.md).
2. Pick one to three mechanics that fit the question. Do not list all twenty.
3. Check each proposal against its common mistake and against what the user already decided.
4. State whether each proposal changes difficulty, name its playable recipe in `recipes/` (or `https://temporalgamestudio.julin.ai/recipes/<slug>/`), and propose the TLA+ invariant or `Won` check that verifies it.
5. Build only what the user accepts.

## 4. Write the spec cleanly

Read [references/tla-rules.md](references/tla-rules.md) before writing or editing rules.

- Model player input as `\E keys \in KeysDown({...}) : ...` or `\E taps \in KeysPressed({...}) : ...`. Make sure real-time games still advance when `keys = {}`.
- Leave randomness as nondeterminism (`food' \in FreeCells`, `luck \in 1..8`). When playing, `tgstudio` rolls the dice; when checking, it tries every outcome.
- Keep `Draw` pure (no primed variables `x'`). Put `Sound` and `Effects` on transitions (they may read `x` and `x'`). Return `<<>>` for nothing, never `FALSE`.
- Put every tunable number on a line of its own (`Jump == 6`, `Late == 6`). The player gets live sliders (F8 or browser), and `tgstudio compare` can sweep ranges automatically.
- Keep state spaces finite for checking: bound clocks with `%`, cap counters, or add `VIEW` / `CONSTRAINT Small` in the `.cfg` file. Put `Won == ...` in the spec whenever there is a goal.

## 5. Verify with the model checker

Run the commands that match your change:

```sh
tgstudio check Game.tla                      # invariants and deadlocks across all plays
tgstudio solve Game.tla                      # shortest path to Won (add --each for levels)
tgstudio explore Game.tla                    # state count, traps (softlocks), unused IF arms
tgstudio compare Game.tla Jump=4..7          # sweep tunable constants
tgstudio test Game.tla                       # run .test assertions (`always can Won`, `never ...`)
tgstudio sim Game.tla                        # headless random play smoke test
```

Rules for reporting verification:

- Report what the checker printed: distinct states, shortest win length, trap count and percentage, dead `IF` branches, and exit status. Never write "it works" without the numbers.
- Check that every new invariant can actually fail. Temporarily flip a `With == 1` switch to `0` (or break the rule once), confirm `tgstudio check` reports the violation, then restore the fix and re-run.
- When the user reports a bug from playtesting, turn it into a `.test` case first so it stays fixed.
- If a check times out because a counter or clock grows without bound, bound it in the `.cfg` (or modulo the clock) and state the exact bounds checked.

## 6. Hand off for playtesting

The checker verifies reachability and rules, not fun. Finish with:

- What changed in the spec and which invariants or tests protect it.
- The checker's exact numbers (and any bounds or parts left out).
- How to play it: `tgstudio run --watch Game.tla` (F1 state, F2 pause, F3 step, F4 rewind, F5 restart, F6 hint, F8 live tuning), or `tgstudio build --html Game.tla` to share one HTML5 file.
- One concrete question about what to feel-check while playing (for example, whether a timing window feels forgiving or a risk route feels worth taking).
