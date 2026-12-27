// The browser's half of tests/shared.json, which tests/test_shared.py holds the desktop to.
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import test from "node:test";
import { Stage } from "../../site/effects.js";
import { keysOf } from "../../site/runtime.js";
import { synthesize } from "../../site/sound.js";
import { numbersOf, numbersOfConfig } from "../../web/tune.js";
import { KEYS, worker } from "./worker.mjs";

const data = JSON.parse(readFileSync(new URL("../shared.json", import.meta.url), "utf8"));

test("Stage", () => {
  for (const { about, at } of data.stage) {
    const s = new Stage();
    for (const [now, frame, want] of at) assert.deepEqual(s.resolve(frame, now), want, `${about}, at ${now}`);
  }
});

test("Stage says when the next moment would look different", () => {
  const s = new Stage(), box = (x) => [["Smooth", 1, 100, [["DrawPixel", x, 0, "red"]]]];
  const moving = (x, now) => (s.resolve(box(x), now), s.moving);
  assert.deepEqual([moving(0, 0), moving(9, 10), moving(9, 60), moving(9, 111), moving(9, 112)], [false, true, true, false, false]);
  s.resolve([["Animation", 5, [[], []]]], 0);
  assert.equal(s.moving, true);
  s.add(["Shake", 5, 100], 200);
  s.resolve([], 200);
  assert.equal(s.moving, true);
  s.offset(301);
  s.resolve([], 301);
  assert.equal(s.moving, false);
});

test("Burst, Shake and Flash end", () => {
  const s = new Stage();
  s.size = [200, 100];
  s.add(["Burst", [50, 60], 7, [255, 0, 0, 255], 100, 200], 1000);
  s.add(["Flash", [1, 2, 3, 200], 100], 1000);
  const start = s.resolve([], 1000);
  assert.equal(start.length, 8);
  assert.deepEqual(start[7], ["DrawRectangle", 0, 0, 200, 100, [1, 2, 3, 200]]);
  assert.equal(s.resolve([], 1150).length, 7);
  assert.deepEqual(s.resolve([], 1200), []);
});

test("keysOf", () => {
  for (const [source, want] of data.keys) assert.deepEqual(keysOf(source, KEYS).map(([k]) => k), want);
});

test("the waves of sounds", () => {
  for (const [wave, a, b, want] of data.waves) {
    const got = new Float32Array(want.length);
    synthesize(got, 0, want.length, wave, a, b, 0);
    want.forEach((w, i) => assert.ok(Math.abs(got[i] * 32768 - w) <= 1.5, `${wave} ${i}: ${got[i] * 32768} is not ${w}`));
  }
});

test("fmt and flatten, through the worker", async () => {
  // Values come from manyan, so say each in TLA+, and see how the worker writes it.
  const ask = await worker();
  for (const [, text] of data.text) {
    const { text: state } = await ask("load", { game: game(`VARIABLE v\nInit == v = ${text === "Red" ? '"Red"' : text}\nNext == v' = v\nDraw == <<>>`) });
    assert.equal(state, `/\\ v = ${text === "Red" ? '"Red"' : text}`);
  }
  const tla = (v) => Array.isArray(v) ? `<<${v.map(tla).join(", ")}>>` : typeof v === "string" ? JSON.stringify(v)
    : v && typeof v === "object" ? ("#set" in v ? `{${v["#set"].map(tla).join(", ")}}` : v["#map"].map(([k, x]) => `${k} :> ${tla(x)}`).join(" @@ ")) : String(v);
  for (const [frame, want] of data.frames) {
    const load = ask("load", { game: game(`VARIABLE v\nInit == v = 0\nNext == v' = v\nDraw == ${tla(frame)}`) });
    if (typeof want === "string") await assert.rejects(load, (e) => e.message.includes(want), want);
    else assert.deepEqual((await load).frame, want);
  }
});

test("numbers to turn", () => {
  for (const [source, want] of data.numbers) assert.deepEqual(numbersOf(source).map((n) => [n.name, n.value, n.at, n.end, n.about]), want);
  for (const [source, want] of data["config numbers"]) assert.deepEqual(numbersOfConfig(source).map((n) => [n.name, n.value, n.at, n.end]), want);
});

function game(body, model = {}) {
  return { name: "G", files: { "G.tla": `---- MODULE G ----\nEXTENDS Studio\n${body}\n====`, ...LIBRARY },
    model: { constants: "", init: "Init", next: "Next", invariants: [], view: null, ...model } };
}
const LIBRARY = Object.fromEntries(["Studio", "Grid", "Physics"].map((m) => [`${m}.tla`, readFileSync(new URL(`../../src/${m}.tla`, import.meta.url), "utf8")]));
