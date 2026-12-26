// The page of one game: input, the loop, the spec beside it, and the checker.

import { makeScreen, playSounds, unlockSound } from "./draw.js";
import { Input, Spec, keysOf } from "./runtime.js";

const $ = (id) => document.getElementById(id);
const info = JSON.parse($("game").textContent);
const canvas = $("canvas"), spec = $("spec"), note = $("note");

const newSpec = () => new Spec(new URL("./spec.js", import.meta.url));
const NAME = `${info.name}.tla`, CFG = `${info.name}.cfg`;
const cfg = $("cfg");   // only in the playground
const files = () => ({ ...info.files, [NAME]: spec.value, ...(cfg && { [CFG]: cfg.value }) });
const model = () => (cfg ? readConfig(cfg.value) : info.model);
const game = (m = model()) => ({ name: info.name, files: files(), model: m });

/** A .cfg file, as spec.js wants it. */
function readConfig(text) {
  const parts = { constants: "", invariants: "", init: "", next: "" };
  let at = null;
  for (const word of text.replace(/\\\*[^\n]*/g, "").split(/(\s+)/)) {
    const section = /^(CONSTANT|INVARIANT|INIT|NEXT)S?$/.exec(word)?.[1];
    if (section) at = { CONSTANT: "constants", INVARIANT: "invariants" }[section] ?? section.toLowerCase();
    else if (/^(SPECIFICATION|PROPERT(Y|IES)|(ACTION_)?CONSTRAINTS?|SYMMETRY|VIEW|ALIAS|CHECK_DEADLOCK|POSTCONDITION)$/.test(word)) at = null;
    else if (at) parts[at] += word;
  }
  const words = (s) => s.split(/\s+/).filter(Boolean);
  return { constants: parts.constants, invariants: words(parts.invariants),
    init: words(parts.init)[0] ?? "Init", next: words(parts.next)[0] ?? "Next" };
}

const input = new Input(canvas, info.keyNames, {
  drag: info.pointer, pad: info.touch, onKey: (k) => k === "space" && !playing && !$("start").hidden && !$("start").disabled && (begin(), true) });

// --- the loop

let screen, live = newSpec(), view, playing = false, busy = false, tps = 60;
let past = [], rewinding = false, rewound = false, owed = 0, last = 0;
let film = null;   // {views, at}: a trace being shown instead of the game

const say = (text, bad = false) => { note.textContent = text; note.classList.toggle("bad", bad); note.hidden = !text; };

function fault(e) {
  playing = false;
  say(e.message, true);
  buttons();
}

function show(v) {
  view = v;
  if (!$("state").hidden) $("state").textContent = v.text;
  try {
    screen.paint(v.frame);
  } catch (e) {
    fault(new Error(`Draw: ${e.message}`));
  }
}

function fit(w) {
  tps = w.tps ?? w.fps;
  screen.size(w.width, w.height, w.title);
}

function buttons() {
  $("pause").textContent = playing || film?.on ? "Pause" : "Resume";
}

async function tick() {
  busy = true;
  const from = live, before = view;
  try {
    if (rewound) { rewound = false; await live.ask("jump", { state: view.state }); }
    const v = await live.ask("tick", input.take());
    if (from !== live || film || rewinding) return;
    if (v.still) return;
    past.push(before);
    if (past.length > 60 * tps) past.shift();
    show(v);
    playSounds(v.sound, info.assets);
    if (v.violated.length) fault(new Error(`Violated: ${v.violated.join(", ")}\n${v.text}`));
  } catch (e) {
    if (from === live) fault(e);
  } finally {
    busy = false;
  }
}

function loop(now) {
  requestAnimationFrame(loop);
  const dt = Math.min((now - last) / 1000, 0.1);
  last = now;
  if (film) {
    if (film.on && (owed += dt * 6) >= 1) {
      owed = 0;
      if (film.at < film.views.length - 1) filmTo(film.at + 1);
      else { film.on = false; buttons(); }
    }
  } else if (rewinding && !busy) {
    if (past.length) { show(past.pop()); rewound = true; say(""); }
  } else if (playing && !busy) {
    owed = Math.min(owed + dt * tps, 2);
    if (owed >= 0.98) { owed = Math.max(owed - 1, 0); tick(); }
  }
}

function begin() {
  unlockSound();
  $("start").hidden = true;
  input.taps.clear();
  playing = true;
  buttons();
  canvas.focus({ preventScroll: true });
  if (matchMedia("(pointer: coarse)").matches) $("arena").scrollIntoView({ block: "start" });   // all of it, under both thumbs
}

// --- the buttons under the screen

const settled = async () => { while (busy) await new Promise((r) => setTimeout(r, 5)); };

$("start").onclick = begin;
$("pause").onclick = () => {
  if (film) {
    if (film.at === film.views.length - 1) filmTo(0);
    film.on = !film.on;
  } else if (!$("start").hidden) return begin();
  else if (!note.classList.contains("bad")) playing = !playing;
  buttons();
};
$("step").onclick = () => {
  $("start").hidden = true;
  if (film) { film.on = false; filmTo(Math.min(film.at + 1, film.views.length - 1)); }
  else { playing = false; if (!busy) tick(); }
  buttons();
};
$("restart").onclick = () => enter();
$("rewind").addEventListener("pointerdown", (e) => {
  $("rewind").setPointerCapture(e.pointerId);
  playing = false;
  if (film) { film.on = false; filmTo(Math.max(film.at - 1, 0)); } else rewinding = true;
  buttons();
});
for (const t of ["pointerup", "pointercancel"]) $("rewind").addEventListener(t, () => (rewinding = false));
$("rewind").addEventListener("contextmenu", (e) => e.preventDefault());
$("rewind").addEventListener("keydown", (e) => { if (e.code === "Enter" || e.code === "Space") { playing = false; rewinding = !film; buttons(); } });
$("rewind").addEventListener("keyup", () => (rewinding = false));
$("look").onclick = () => {
  $("state").hidden = !$("state").hidden;
  $("look").setAttribute("aria-expanded", !$("state").hidden);
  if (view) $("state").textContent = view.text;
};

/** Load the spec in the editor and show its first state, or go on from `keep`. */
async function enter(keep) {
  await settled();
  const going = $("start").hidden;   // the game had begun
  playing = false;
  film = null;
  rewound = false;
  past = [];
  say("");
  if (cfg) input.pad(keysOf(spec.value, info.keyNames));
  try {
    const v = await live.ask("load", { game: game(), keep });
    fit(v.window);
    show(v);
    if (going) begin();
  } catch (e) {
    fault(e);
  }
  buttons();
}

$("apply").onclick = () => enter(film ? undefined : view?.state);
$("undo").onclick = () => {
  spec.value = info.files[NAME];
  if (cfg) { cfg.value = info.files[CFG]; history.replaceState(null, "", location.pathname); }
  enter();
};

// --- sharing: the spec, compressed, is the link

const through = (stream, bytes) => new Response(new Blob([bytes]).stream().pipeThrough(stream)).arrayBuffer();

async function link() {
  const text = new TextEncoder().encode(JSON.stringify([spec.value, cfg.value]));
  const packed = new Uint8Array(await through(new CompressionStream("deflate-raw"), text));
  let s = "";
  for (const b of packed) s += String.fromCharCode(b);
  return `${location.origin}${location.pathname}#${btoa(s).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "")}`;
}

async function fromLink() {
  if (!cfg || location.hash.length < 2) return;
  try {
    const packed = Uint8Array.from(atob(location.hash.slice(1).replace(/-/g, "+").replace(/_/g, "/")), (c) => c.charCodeAt(0));
    const [a, b] = JSON.parse(new TextDecoder().decode(await through(new DecompressionStream("deflate-raw"), packed)));
    [spec.value, cfg.value] = [String(a), String(b)];
  } catch {
    say("This link is damaged, so here is the game to start from instead.", true);
  }
}

if (cfg) $("share").onclick = async () => {
  const url = await link(), button = $("share"), label = button.textContent;
  history.replaceState(null, "", url);
  try {
    if (matchMedia("(pointer: coarse)").matches && navigator.share) await navigator.share({ title: "A game in TLA+", url });
    else { await navigator.clipboard.writeText(url); button.textContent = "Link copied"; }
  } catch (e) {
    if (e.name !== "AbortError") button.textContent = "The link is in the address bar";
  }
  setTimeout(() => (button.textContent = label), 2500);
};
spec.addEventListener("keydown", (e) => {
  if (e.key === "Enter" && (e.metaKey || e.ctrlKey)) { e.preventDefault(); $("apply").click(); }
});

// --- the checker

function filmTo(i) {
  film.at = i;
  show(film.views[i]);
  say(`${film.title} State ${i + 1} of ${film.views.length}.`);
}

let checking = null;

async function check(button, { cfg, model, title }) {
  if (checking) {
    checking.end();
    return;
  }
  const label = button.textContent, clock = performance.now();
  const worker = checking = newSpec();
  const stopped = new Promise((_, reject) => { worker.end = () => { worker.worker.terminate(); reject(null); }; });
  button.textContent = "Stop checking";
  $("report").hidden = false;
  $("report").textContent = "Trying every possible player…";
  try {
    const r = await Promise.race([stopped, worker.ask("check", { files: files(), spec: info.name, cfg })]);
    const took = ((performance.now() - clock) / 1000).toFixed(1);
    if (r.status === 0) $("report").textContent = `No player can break it. ${r.distinct.toLocaleString()} states, ${took} seconds.`;
    else if (r.states.length) {
      $("report").textContent = `Found it in ${took} seconds: ${r.violated.join(", ")} is false after ${r.states.length - 1} steps.`;
      const v = await Promise.race([stopped, worker.ask("frames", { game: game(model), states: r.states })]);
      await settled();
      playing = false;
      $("start").hidden = true;
      fit(v.window);
      film = { views: v.views, at: 0, on: true, title };
      filmTo(0);
      canvas.scrollIntoView({ block: "center", behavior: matchMedia("(prefers-reduced-motion: reduce)").matches ? "auto" : "smooth" });
    } else $("report").textContent = r.output.trim().split("\n").slice(-12).join("\n");
  } catch (e) {
    $("report").textContent = e ? e.message : "Stopped.";
  }
  worker.worker.terminate();
  checking = null;
  button.textContent = label;
  buttons();
}

$("check").onclick = () => check($("check"), { cfg: `${info.name}.cfg`, model: cfg ? model() : info.small, title: "The play that breaks it." });
if (info.win) $("win").onclick = () => check($("win"), { cfg: info.win.cfg, model: info.win.model, title: "Played by the checker." });

// --- go

spec.value = info.files[NAME];
if (cfg) {
  cfg.value = info.files[CFG];
  await fromLink();
  input.pad(keysOf(spec.value, info.keyNames));
  addEventListener("hashchange", async () => { await fromLink(); enter(); });
}
try {
  screen = await makeScreen(canvas, { ...info.screen, assets: info.assets });
  const v = await live.ask("load", { game: game() });
  fit(v.window);
  show(v);
  $("start").disabled = false;
  $("start").textContent = "Play";
  requestAnimationFrame(loop);
} catch (e) {
  $("start").hidden = true;
  fault(e);
}
