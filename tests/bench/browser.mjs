// How long a tick and a frame take in the browser, in milliseconds: make bench-browser
// Each game plays by itself with random keys: `tick` is a round trip to the Worker, `paint` is screen.paint of the
// new frame, `again` is painting that frame a second time, as while something glides. A phone is Chromium with its
// main thread slowed four times; Chromium cannot slow a Worker, so of a tick that slows only the page's part.
// ONLY=pong,maze takes some of them, and TICKS=100 as many ticks.
import { readFileSync } from "node:fs";
import { browser, close, open, ready, root } from "../browser/browser.mjs";

const ticks = Number(process.env.TICKS ?? 150), only = process.env.ONLY?.toLowerCase().split(",");
const slugs = JSON.parse(readFileSync(root + "web/games.json", "utf8")).map((g) => g.name.toLowerCase());
const read = (f) => readFileSync(root + f, "utf8");
const mid = (xs) => [...xs].sort((a, b) => a - b)[xs.length >> 1], late = (xs) => [...xs].sort((a, b) => a - b)[Math.floor(xs.length * 0.95)];
const cell = (xs) => [Math.min(...xs), mid(xs), late(xs)].map((x) => x.toFixed(1).padStart(5)).join(" ");

/** Play one game in a page of its own. `which` is a template's name, or thousand's files, or nothing for the page's own game. */
async function times(slug, which, rate) {
  const page = await open(slug);
  await ready(page);
  const cdp = await page.context().newCDPSession(page);
  const run = (ticks) => page.evaluate(async ({ which, ticks }) => {
    if (!window.bench) {
      const info = JSON.parse(document.getElementById("game").textContent);
      const [{ Spec, keysOf }, { makeScreen }, { toPlay }] = await Promise.all(["/runtime.js", "/draw.js", "/share.js"].map((f) => import(f)));
      const { tla, cfg, big = "" } = which && typeof which === "object" ? which : which ? info.templates[which] : {};
      const game = tla === undefined ? { name: info.name, files: info.files, model: info.model } : { name: /MODULE (\w+)/.exec(tla)[1], files: Object.fromEntries(Object.entries(info.files).filter(([f]) => /^(Studio|Grid|Physics)\.tla$/.test(f))), model: toPlay(cfg, big) };
      if (tla !== undefined) game.files[`${game.name}.tla`] = tla;
      const canvas = Object.assign(document.createElement("canvas"), { id: "canvas" });
      document.body.replaceChildren(canvas);
      const spec = new Spec("/spec.js"), screen = await makeScreen(canvas, { ...info.screen, assets: info.assets });
      const v = await spec.ask("load", { game });
      screen.size(v.window.width, v.window.height, "");
      screen.paint(v.frame);
      const keys = keysOf(game.files[`${game.name}.tla`], info.keyNames).map(([k]) => k);
      let seed = 1;
      const below = (n) => (seed = (seed * 48271) % 2147483647) % n;
      window.bench = { spec, screen, keys, below, names: info.keyNames, window: v.window, held: [] };
    }
    const { spec, screen, keys, below, names, window: w } = window.bench, out = { tick: [], paint: [], again: [], n: 0 };
    for (let i = 0; i < ticks; i++) {
      const before = window.bench.held;
      if (i % 8 === 0) window.bench.held = keys.length ? [keys[below(keys.length)]] : [];
      const held = window.bench.held, tapped = held.filter((k) => !before.includes(k));
      const a = performance.now();
      const v = await spec.ask("tick", { keys: names, held, tapped, mouse: [below(w.width), below(w.height)] });
      const b = performance.now();
      out.tick.push(b - a);
      if (v.still) continue;
      screen.start(v.sound);
      const c = performance.now();
      screen.paint(v.frame);
      const d = performance.now();
      screen.paint(v.frame);
      out.paint.push(d - c);
      out.again.push(performance.now() - d);
      out.n = v.frame.length;
      await new Promise(requestAnimationFrame);
    }
    return out;
  }, { which, ticks });
  await run(20);   // until it is compiled
  await cdp.send("Emulation.setCPUThrottlingRate", { rate });
  const out = await run(ticks);
  if (page.wrong.length) throw new Error(`${slug} ${which ?? ""}: ${page.wrong.join("; ")}`);
  await page.context().close();
  return out;
}

const all = slugs.map((s) => [s, `${s}/`, undefined]);
const page = await open("new/");
for (const t of await page.evaluate(() => Object.keys(JSON.parse(document.getElementById("game").textContent).templates))) all.push([t, "new/", t]);
await page.context().close();
all.push(["Thousand", "new/", { tla: read("tests/bench/Thousand.tla"), cfg: read("tests/bench/Thousand.cfg") }]);

console.log(`(ms: the least, the middle, and the slowest of twenty)   ${browser.version()}`);
console.log(`${"".padEnd(12)} cmds   ${"tick".padEnd(17)}   ${"paint".padEnd(17)}   ${"again".padEnd(17)}   ${"phone: tick".padEnd(17)}   ${"paint".padEnd(17)}   again`);
for (const [name, slug, which] of all) {
  if (only && !only.includes(name.toLowerCase())) continue;
  const fast = await times(slug, which, 1), slow = await times(slug, which, 4);
  const none = (xs) => (xs.length ? cell(xs) : "    -     -     -");
  console.log(`${name.padEnd(12)} ${String(fast.n).padStart(4)} ${[fast, slow].flatMap((t) => [t.tick, t.paint, t.again]).map(none).join("   ")}`);
}
await close();
