// web/graph.js reads the graph of a game as src/graph.c does: the same starts, and the same numbers, as tests/test_cli.py has them.
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import test from "node:test";
import { levels, survey } from "../../web/graph.js";
import { worker } from "./worker.mjs";

// From n, up goes one further round, but 7 is a trap that all above 4 can fall into. 0 is won.
const state = (n, goal, more = "") => `${n - 100} [label="/\\\\ n = ${n}\\n/\\\\ studio = ${goal ? "TRUE" : "FALSE"}"${more}];`;
const GRAPH = ["strict digraph DiskGraph {", state(0, true), ...[1, 2, 3, 4, 5, 6, 7].map((n) => state(n, false, ",style = filled")),
  ...[1, 2, 3, 4, 5, 6].flatMap((n) => [`${n - 100} -> ${n - 101} [label="",color="black"];`, `${n - 100} -> ${n - 100};`]), "-95 -> -93;", "-94 -> -93;", "}"].join("\n");
const dump = new TextEncoder().encode(GRAPH);
const short = (all) => all.map((l) => [+/n = (\d)/.exec(l.start)[1], l.ticks, l.states, l.traps]);

test("levels: every start, the longest to win first", () => {
  assert.deepEqual(short(levels(dump)), [[6, 6, 8, 1], [5, 5, 7, 1], [4, 4, 5, 0], [3, 3, 4, 0], [2, 2, 3, 0], [1, 1, 2, 0], [7, -1, 1, 1]]);
  assert.deepEqual(short(levels(dump, 2)).slice(0, 3), [[6, 6, 8, 1], [5, 5, 7, 1], [4, 4, null, null]], "what cannot be among the best is not counted");
  assert.deepEqual(levels(new TextEncoder().encode("strict digraph DiskGraph {\n}")), []);
});

test("survey of the same graph", () => {
  const { states, starts, goals, soonest, traps, trap } = survey(dump);
  assert.deepEqual([states, starts, goals, soonest, traps, trap.length], [8, 7, 1, 1, 1, 1]);
});

test("the Worker gives the longest levels as states to begin from", async () => {
  const ask = await worker(), files = { "Studio.tla": readFileSync(new URL("../../src/Studio.tla", import.meta.url), "utf8"), "G.tla": `---- MODULE G ----
EXTENDS Studio
VARIABLES n, size
Init == n \\in 1..7 /\\ size = <<3, "a">>
Next == \\E k \\in KeysPressed({"up", "down"}) : UNCHANGED size /\\ n > 0 /\\ n < 7 /\\
    n' = IF "up" \\in k THEN n - 1 ELSE IF "down" \\in k /\\ n > 4 THEN 7 ELSE n
Draw == <<>>
Won == n = 0
====` };
  const game = { name: "G", files, model: { constants: "", init: "Init", next: "Next", invariants: [], view: null } };
  const { levels: found, starts } = await ask("survey", { game, best: 2 });
  assert.equal(starts, 7);
  assert.deepEqual(found, { won: 6, least: 1, most: 6, best: [
    { start: { n: 6, size: [3, "a"] }, text: "n = 6", ticks: 6, states: 8, traps: 1 },
    { start: { n: 5, size: [3, "a"] }, text: "n = 5", ticks: 5, states: 7, traps: 1 }] });
  assert.equal((await ask("jump", { state: found.best[0].start })).state.n, 6);
  assert.equal((await ask("survey", { game })).levels, undefined);
  files["G.tla"] = files["G.tla"].replace("1..7", "{6}");
  assert.equal((await ask("survey", { game, best: 2 })).levels, undefined, "one start is no choice");
});
