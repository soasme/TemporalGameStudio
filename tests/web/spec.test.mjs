// The browser's Worker: it plays, checks and solves the same games as the desktop.
import assert from "node:assert/strict";
import { readFileSync, readdirSync } from "node:fs";
import test from "node:test";
import { KEYS, worker } from "./worker.mjs";

const ask = await worker();
const info = (slug) => JSON.parse(/<script type="application\/json" id="game">([\s\S]*?)<\/script>/.exec(readFileSync(new URL(`../../site/${slug}/index.html`, import.meta.url), "utf8"))[1]);
const nothing = { keys: KEYS, held: [], tapped: [], mouse: [0, 0] };
const COUNTER = `VARIABLE n
Init == n = 0
Next == \\E k \\in KeysDown({"up", "down"}), t \\in KeysPressed({"space"}) :
    n' = IF "space" \\in t THEN 0 ELSE IF "up" \\in k THEN (n + 1) % 5 ELSE n
Draw == DrawText(n, 0, 0, 10, WHITE)
Sound == IF n' > n THEN PlayTone(440, 10) ELSE <<>>
Effects == IF n' = 2 THEN Shake(5, 100) ELSE <<>>
Won == n = 3
Small == n < 3
Window == [title |-> "Counter", width |-> 100, height |-> 50, fps |-> 30]`;
const library = Object.fromEntries(["Studio", "Grid", "Physics"].map((m) => [`${m}.tla`, readFileSync(new URL(`../../src/${m}.tla`, import.meta.url), "utf8")]));
const game = (body, model = {}) => ({ name: "G", files: { "G.tla": `---- MODULE G ----\nEXTENDS Studio\n${body}\n====`, ...library },
  model: { constants: "", init: "Init", next: "Next", invariants: [], view: null, ...model } });

test("playing", async () => {
  let v = await ask("load", { game: game(COUNTER) });
  assert.deepEqual(v.state, { n: 0 });
  assert.deepEqual(v.window, { title: "Counter", width: 100, height: 50, fps: 30 });
  assert.deepEqual(v.frame, [["DrawText", "0", 0, 0, 10, "white"]]);
  v = await ask("tick", { ...nothing, held: ["up"] });
  assert.deepEqual([v.state, v.sound], [{ n: 1 }, [["PlayTone", 440, 10]]]);
  v = await ask("tick", { ...nothing, held: ["up"] });
  assert.deepEqual(v.sound, [["PlayTone", 440, 10], ["Shake", 5, 100]]);
  v = await ask("tick", { ...nothing, held: ["space"], tapped: ["space"] });
  assert.deepEqual(v.state, { n: 0 });
  v = await ask("jump", { state: { n: 4 } });
  assert.deepEqual(v.state, { n: 4 });
  v = await ask("restart");
  assert.deepEqual(v.state, { n: 0 });
});

test("a changed spec keeps the state", async () => {
  const v = await ask("load", { game: game(COUNTER.replace("VARIABLE n", "VARIABLES n, m").replace("Init == n = 0", "Init == n = 0 /\\ m = 7").replace("Next ==", "Next == m' = m /\\")), keep: { n: 3, gone: 1 } });
  assert.deepEqual(v.state, { n: 3, m: 7 });
});

test("music, and what is kept", async () => {
  const more = COUNTER.replace("VARIABLE n", "VARIABLES n, best").replace("Init == n = 0", "Init == n = 0 /\\ best = 0").replace("n' =", "best' = Max(best, n) /\\ n' =")
    + '\nMusic == PlayTune(<<440, n>>, 100, "sine", 50)\nKept == {"best"}\nFew == best < 50';
  let v = await ask("load", { game: game(more) });
  assert.deepEqual([v.music, v.kept], [[["PlayTune", [440, 0], 100, "sine", 50]], { best: 0 }]);
  v = await ask("load", { game: game(more, { invariants: ["Few"] }), saved: { best: 3, n: 2, gone: 1 } });
  assert.deepEqual(v.state, { n: 0, best: 3 });
  assert.deepEqual((await ask("restart", { saved: { best: 4 } })).state, { n: 0, best: 4 });
  assert.deepEqual((await ask("restart", { saved: { best: 99 } })).state, { n: 0, best: 0 }, "an invariant says that it cannot be");
  await assert.rejects(ask("load", { game: game(more.replace('{"best"}', '{"bets"}')) }), /names of variables/);
  assert.equal((await ask("load", { game: game(COUNTER) })).kept, null);
});

test("invariants are watched", async () => {
  await ask("load", { game: game(COUNTER, { invariants: ["Small"] }) });
  const seen = [];
  for (let i = 0; i < 3; i++) seen.push((await ask("tick", { ...nothing, held: ["up"] })).violated);
  assert.deepEqual(seen, [[], [], ["Small"]]);
});

test("a game that cannot step stands still", async () => {
  await ask("load", { game: game("VARIABLE n\nInit == n = 0\nNext == n < 1 /\\ n' = 1\nDraw == <<>>") });
  assert.deepEqual((await ask("tick", nothing)).state, { n: 1 });
  assert.deepEqual(await ask("tick", nothing), { still: true });
});

test("solving, and what to press", async () => {
  const g = game(COUNTER);
  assert.deepEqual((await ask("solve", { game: g })).map((s) => s.n), [0, 1, 2, 3]);
  assert.deepEqual((await ask("solve", { game: g, state: { n: 2 }, simple: true })).map((s) => s.n), [2, 3]);
  assert.deepEqual(await ask("solve", { game: game(COUNTER.replace("n = 3", "n = 9")) }), []);
  await assert.rejects(ask("solve", { game: game(COUNTER.replace("Won ==", "Done ==")) }), /does not say what winning is/);
  await ask("load", { game: g });
  assert.equal(await ask("move", { keys: KEYS, names: ["up", "space"], want: { n: 1 } }), "up");
});

test("checking", async () => {
  const cfg = "INIT Init\nNEXT Next\nINVARIANT Small", files = { ...game(COUNTER).files, "G.cfg": cfg };
  const r = await ask("check", { files, spec: "G", cfg: "G.cfg" });
  assert.equal(r.status, 12);
  assert.deepEqual([r.violated, r.states.map((s) => s.n)], [["Small"], [0, 1, 2, 3]]);
  const { views } = await ask("frames", { game: game(COUNTER), states: r.states });
  assert.deepEqual(views.map((v) => v.frame[0][1]), ["0", "1", "2", "3"]);
});

test("mistakes say where", async () => {
  await assert.rejects(ask("load", { game: game(COUNTER.replace("n + 1", "oops")) }), (e) => /line 6: there is no operator called oops/.test(e.message) && e.place?.[0] === "G");
  await assert.rejects(ask("load", { game: game(COUNTER.replace("Draw ==", "Paint ==")) }), /does not define Draw/);
  await assert.rejects(ask("load", { game: game(COUNTER.replace("DrawText(n,", "DrawText(Head(<<>>),")) }), /line 7/);
  await ask("load", { game: game(COUNTER.replace("n + 1", "Head(<<>>)")) });
  await assert.rejects(ask("tick", { ...nothing, held: ["up"] }), /line 6: cannot apply Head/);
  const v = await ask("load", { game: game(COUNTER) });
  assert.deepEqual(v.state, { n: 0 }, "and then it plays again");
});

// The numbers of states are TLC's.
const STATES = { pong: 4900, snake: 33667, life: 1024, tetris: 14331, sokoban: 52590, breakout: 97583 };
const slugs = readdirSync(new URL("../../site/", import.meta.url), { withFileTypes: true }).filter((d) => d.isDirectory() && !["vendor", "fonts", "img", "docs", "new", "recipes"].includes(d.name)).map((d) => d.name);

for (const slug of slugs) test(`${slug} plays 200 ticks`, async () => {
  const g = info(slug);
  await ask("load", { game: g });
  for (let i = 0; i < 200; i++) {
    const held = g.keyNames.filter((_, k) => (i * 7 + k * 13) % 11 === 0);
    const v = await ask("tick", { keys: g.keyNames, held, tapped: held, mouse: [i * 3 % 600, i * 5 % 300] });
    assert.ok(v.still || (v.violated.length === 0 && v.frame.length > 0));
  }
});

for (const [slug, want] of Object.entries(STATES)) test(`${slug} has as many states as TLC finds`, async () => {
  const g = info(slug);
  const r = await ask("check", { files: g.files, spec: g.name, cfg: `${g.name}.cfg` });
  assert.deepEqual([r.status, r.distinct], [0, want]);
});

test("a .cfg may leave out Init and Next, and a CONSTRAINT bounds a search", async () => {
  const files = { ...game(COUNTER).files, "G.cfg": "INVARIANT Small" };
  assert.equal((await ask("check", { files, spec: "G", cfg: "G.cfg" })).status, 12);
  const endless = COUNTER.replace("(n + 1) % 5", "n + 1").replace("Won == n = 3", "Won == n = -1") + "\nFew == n < 9";
  assert.deepEqual(await ask("solve", { game: game(endless, { constraints: ["Few"] }) }), []);
});

test("what is in a game", async () => {
  const rules = `VARIABLE n
Init == n = 0
Next == \\E k \\in KeysPressed({"left", "right"}) : n' = IF n = 0 THEN IF "left" \\in k THEN 10 ELSE IF "right" \\in k THEN 1 ELSE 0 ELSE IF n \\in 1..2 THEN n + 1 ELSE n
Draw == <<>>
Won == n = 3`;
  const s = await ask("survey", { game: game(rules) });
  assert.deepEqual(s, { states: 5, starts: 1, steps: 4, deepest: 3, goals: 1, soonest: 3, traps: 1, trap: [{ n: 0 }, { n: 10 }], ends: 1, end: [{ n: 0 }, { n: 10 }], wins: true });
  assert.equal((await ask("survey", { game: game(rules.replace("Won ==", "Lost ==")) })).wins, false);
  await assert.rejects(ask("survey", { game: game(rules.replace("n + 1", "nope")) }), /line 5: there is no operator called nope/);
});
