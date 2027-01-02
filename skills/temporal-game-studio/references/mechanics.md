# Game design mechanics and TLA+ recipes

This catalogue maps 20 game design mechanics (by Gogna, `@gognaa`, transcribed in `luisMDev/game-mechanics-skill`) to playable, model-checked recipes in Temporal Game Studio (`https://temporalgamestudio.julin.ai/recipes/<slug>/`). Pick one to three mechanics that fit the user's question and check each against its common mistake before implementing.

## 1. Risk and reward
- **Idea.** Place a harder, faster path beside a safe one and pay more for it. Show both before the player commits.
- **Common mistake.** Paying so much for risk that the safe path is never worth taking, or gating required progress behind risk.
- **Recipe.** `10-mastery.md` / `The brave way` (`the-brave-way`).
- **TLA+ check.** Keep `Won` reachable along the safe route (`tgstudio solve` with risky pickups excluded) and verify optional coins never appear in required win conditions.

## 2. Press your luck
- **Idea.** Grow an unbanked pot with each step, allow banking at any time, and wipe the pot on a slip.
- **Common mistake.** Banking automatically, removing the bet.
- **Recipe.** `15-turns.md` / `Once more?` (`once-more`).
- **TLA+ check.** Invariant confirming unbanked pot resets to 0 on a bust and only moves to `safe` when the player chooses to bank.

## 3. The combo meter
- **Idea.** Start a short timer that refills on every hit while raising the multiplier and feedback pitch.
- **Common mistake.** Letting one repeated idle move keep the combo alive forever.
- **Recipe.** `04-impact.md` / `So many in a row` (`so-many-in-a-row`).
- **TLA+ check.** `Always` bound on the timer and `Never` check that an idle tick cannot raise or refill the meter.

## 4. Perfect timing
- **Idea.** Make normal timing work, add a narrow high-value window (about 80 to 120 ms) with clear audio/visual feedback.
- **Common mistake.** Hiding the cue so players cannot time it.
- **Recipe.** `10-mastery.md` / `Good, and perfect` (`good-and-perfect`).
- **TLA+ check.** Sweep `Wide` and `Narrow` tick constants with `tgstudio compare`; verify normal hits remain reachable even when perfect timing is missed.

## 5. Pick one of three
- **Idea.** Pause and offer three distinct choices that change how play works, keeping one.
- **Common mistake.** Offering one strictly dominant option or three duplicates.
- **Recipe.** `11-reward.md` / `One of three` (`one-of-three`).
- **TLA+ check.** Invariant guaranteeing all three offered entries are distinct and valid (never already maxed or repeating the same type).

## 6. Synergy
- **Idea.** Give items tags and let some pairs multiply rather than add so players discover strong builds.
- **Common mistake.** Balancing away every exciting interaction.
- **Recipe.** `11-reward.md` / `Together they are more` (`together-they-are-more`).
- **TLA+ check.** `NeverOnlySum == (combo /\ last > 0) => last > 25` (breaks when `With == 0` removes the multiplier).

## 7. Hard counters
- **Idea.** Arrange three types in a rock-paper-scissors loop with distinct silhouettes, and mix them in encounters.
- **Common mistake.** Making one weapon dominate all types, or making counters so harsh fights feel decided before they start.
- **Recipe.** `08-fights.md` / `Each beats one, and fears one` (`each-beats-one-and-fears-one`).
- **TLA+ check.** `NeverOneDominates == Cardinality(swept) < 3` (breaks when `With == 0` lets weapon 1 deal full damage to all three enemy types).

## 8. One resource, two uses
- **Idea.** Spend one scarce bar on both survival (heal) and power (special attack), earned by active play.
- **Common mistake.** Refilling the bar passively for free so players stall and wait.
- **Recipe.** `08-fights.md` / `One tank for two needs` (`one-tank-for-two-needs`).
- **TLA+ check.** `NeverFreeBar == ~free` (breaks when `With == 0` allows passive refills).

## 9. Telegraphed danger
- **Idea.** Split every enemy attack into wind-up, fast strike, and recovery opening with distinct pose and sound.
- **Common mistake.** Sharing one wind-up for two attacks that demand opposite responses.
- **Recipe.** `08-fights.md` / `He says what he will do` (`he-says-what-he-will-do`).
- **TLA+ check.** Invariant that an attack strike state is only reachable from its own wind-up state, never directly from idle.

## 10. The power spike
- **Idea.** Follow pressure with a rare, short window where roles flip and enemies flee, warning before it expires.
- **Common mistake.** Granting the spike so often that normal play feels weak.
- **Recipe.** `11-reward.md` / `Unstoppable, for a while` (`unstoppable-for-a-while`).
- **TLA+ check.** Invariant bounding duration `t <= Long` and checking that player invulnerability ends when `t = 0`.

## 11. The comeback
- **Idea.** Tie item quality to distance behind the leader and fade help as the gap closes.
- **Common mistake.** Secretly slowing the leader down, which feels unfair.
- **Recipe.** `08-fights.md` / `Better luck from behind` (`better-luck-from-behind`).
- **TLA+ check.** `NeverSlowsLeader == ~slowed` (breaks when `With == 0` stalls the leader).

## 12. The closing space
- **Idea.** Shrink the safe arena in announced steps with increasing danger outside the boundary.
- **Common mistake.** Closing without warning or killing players before they can reach the inner ring.
- **Recipe.** `08-fights.md` / `Less room each minute` (`less-room-each-minute`).
- **TLA+ check.** `NeverUnwarnedShrink == ~unwarned` (breaks when `With == 0` shrinks without previewing the next ring).

## 13. So close
- **Idea.** On defeat, show one honest progress bar with the failure point, personal best, and goal above retry.
- **Common mistake.** Faking near misses.
- **Recipe.** `10-mastery.md` / `Nearly there` (`nearly-there`).
- **TLA+ check.** `NeverFakeProgress == dead => shown = x` (breaks when `With == 0` inflates `shown`).

## 14. Instant retry
- **Idea.** Reset state in memory and put players back in play in under a second with one button.
- **Common mistake.** Unskippable death animations or menus between attempts.
- **Recipe.** `10-mastery.md` / `Again, at once` (`again-at-once`).
- **TLA+ check.** Bound `dead` ticks before restart and verify every level variable resets cleanly to `Init`.

## 15. The surprise reward
- **Idea.** Guarantee a base prize and add a rare bonus roll (with a pity cap) behind a brief reveal.
- **Common mistake.** Empty rewards or real-money randomization.
- **Recipe.** `11-reward.md` / `What you came for, and a bit more` (`what-you-came-for-and-a-bit-more`).
- **TLA+ check.** Invariant that every chest open increases reward by at least the base amount, and pity counter never exceeds its cap without dropping a bonus.

## 16. Race your ghost
- **Idea.** Record the player's own best run and play it back without collision beside the live time gap.
- **Common mistake.** Comparing only against an unreachable world record.
- **Recipe.** `17-prototyping.md` / `A race with yourself` (`a-race-with-yourself`).
- **TLA+ check.** Verify `last` only updates when a finished run beats the previous best length.

## 17. The hidden shortcut
- **Idea.** Place a faster, skill-gated bypass hinted by a small visual clue while keeping the main road clear.
- **Common mistake.** Hiding it so well that players never discover it.
- **Recipe.** `10-mastery.md` / `Across the gap` (`across-the-gap`).
- **TLA+ check.** `NeverBlindShortcut == entered => Clue` (breaks when `With == 0` removes the clue), plus `tgstudio solve` showing the shortcut takes fewer steps than the main road.

## 18. Tension and release
- **Idea.** Alternate rising challenge peaks with quiet rests before saving the highest peak for last.
- **Common mistake.** Constant high intensity until everything feels flat.
- **Recipe.** `10-mastery.md` / `Up, and rest` (`up-and-rest`).
- **TLA+ check.** Invariant verifying no two consecutive wave peaks exceed threshold without a rest window between them.

## 19. Tools that open the world
- **Idea.** Show locked spots early, grant a movement tool useful everywhere, and route back past the old spot soon after.
- **Common mistake.** Creating a single-use key disguised as a tool.
- **Recipe.** `11-reward.md` / `A power is a new verb` (`a-power-is-a-new-verb`) and `09-teaching.md` / `A door you cannot open yet` (`a-door-you-cannot-open-yet`).
- **TLA+ check.** Check `tgstudio explore` confirms locked goal is unreachable before unlock (`has = FALSE`) and reachable with zero traps after (`has = TRUE`).

## 20. Systems that collide
- **Idea.** Write global element rules (fire burns grass, wind spreads fire, water puts fire out, updraft lifts gliders) instead of one-off scripts.
- **Common mistake.** Special-casing away emergent solutions.
- **Recipe.** `14-worlds.md` / `Rules that meet` (`rules-that-meet`).
- **TLA+ check.** `NeverWetFire == \A i \in 1..N : ~(i \in fire /\ i \in water)` (breaks when `With == 0` lets elements ignore each other).
