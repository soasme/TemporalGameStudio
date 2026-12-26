// The page of one game: input, the loop, the spec beside it, and the checker.

import { makeScreen, playSounds, unlockSound } from "./draw.js";

const $ = (id) => document.getElementById(id);
const info = JSON.parse($("game").textContent);
const canvas = $("canvas"), spec = $("spec"), note = $("note");

// --- the spec, in a Worker

class Spec {
  constructor() {
    this.worker = new Worker(new URL("./spec.js", import.meta.url), { type: "module" });
    this.waiting = new Map();
    this.n = 0;
    this.worker.onmessage = ({ data: { id, ok, error } }) => {
      const { resolve, reject } = this.waiting.get(id);
      this.waiting.delete(id);
      error === undefined ? resolve(ok) : reject(new Error(error));
    };
    this.worker.onerror = (e) => {
      for (const { reject } of this.waiting.values()) reject(new Error(e.message || "the spec could not be loaded"));
      this.waiting.clear();
    };
  }

  ask(op, args = {}) {
    return new Promise((resolve, reject) => {
      this.waiting.set(++this.n, { resolve, reject });
      this.worker.postMessage({ id: this.n, op, ...args });
    });
  }

  end() { this.worker.terminate(); }
}

const files = () => ({ ...info.files, [`${info.name}.tla`]: spec.value });
const game = (model = info.model) => ({ name: info.name, files: files(), model });

// --- input

const NAMES = { ArrowLeft: "left", ArrowRight: "right", ArrowUp: "up", ArrowDown: "down", Space: "space",
  Enter: "enter", Backspace: "backspace", ShiftLeft: "shift", ShiftRight: "shift", ControlLeft: "ctrl",
  ControlRight: "ctrl", AltLeft: "alt", AltRight: "alt" };
const nameOf = (code) => NAMES[code] ?? /^(?:Key|Digit)(.)$/.exec(code)?.[1].toLowerCase();
const down = new Set();
let taps = new Set(), mouse = [0, 0];

const press = (k) => { if (!down.has(k)) taps.add(k); down.add(k); };
const release = (k) => down.delete(k);
// Typing in the spec is not playing, and a focused button keeps the keys that press it.
const elsewhere = (e) => e.metaKey || e.ctrlKey || e.target.closest?.("textarea") ||
  (["Enter", "Space"].includes(e.code) && e.target.closest?.("button, a, summary"));

addEventListener("keydown", (e) => {
  const k = nameOf(e.code);
  if (!k || elsewhere(e)) return;
  if (["left", "right", "up", "down", "space"].includes(k)) e.preventDefault();
  if (!playing && k === "space" && !$("start").hidden) return begin();
  if (!e.repeat) press(k);
});
addEventListener("keyup", (e) => { const k = nameOf(e.code); if (k) release(k); });
addEventListener("blur", () => down.clear());

const point = (e) => {
  const r = canvas.getBoundingClientRect();
  mouse = [Math.round((e.clientX - r.left) * canvas.width / r.width), Math.round((e.clientY - r.top) * canvas.height / r.height)];
};
const BUTTONS = ["mouse_left", "mouse_middle", "mouse_right"];
canvas.addEventListener("pointermove", point);
canvas.addEventListener("pointerdown", (e) => {
  point(e);
  press(BUTTONS[e.button] ?? "mouse_left");
  if (info.drag) canvas.setPointerCapture(e.pointerId);
});
for (const t of ["pointerup", "pointercancel"]) addEventListener(t, () => BUTTONS.forEach(release));
canvas.addEventListener("contextmenu", (e) => e.preventDefault());

for (const b of document.querySelectorAll("[data-key]")) {
  const k = b.dataset.key;
  b.addEventListener("pointerdown", (e) => { e.preventDefault(); b.setPointerCapture(e.pointerId); press(k); });
  for (const t of ["pointerup", "pointercancel", "lostpointercapture"]) b.addEventListener(t, () => release(k));
  b.addEventListener("contextmenu", (e) => e.preventDefault());
  b.addEventListener("keydown", (e) => { if (["Enter", "Space"].includes(e.code) && !e.repeat) { e.preventDefault(); press(k); } });
  b.addEventListener("keyup", () => release(k));
}

// --- the loop

let screen, live = new Spec(), view, playing = false, busy = false, tps = 60;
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
    const tapped = [...taps], held = [...new Set([...down, ...tapped])];
    taps = new Set();
    const v = await live.ask("tick", { keys: info.keyNames, held, tapped, mouse });
    if (from !== live || film || rewinding) return;
    if (v.still) return;
    past.push(before);
    if (past.length > 60 * tps) past.shift();
    show(v);
    playSounds(v.sound);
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
  taps = new Set();
  playing = true;
  buttons();
  canvas.focus({ preventScroll: true });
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
$("undo").onclick = () => { spec.value = info.files[`${info.name}.tla`]; enter(); };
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
  const worker = checking = new Spec();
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

$("check").onclick = () => check($("check"), { cfg: `${info.name}.cfg`, model: info.small, title: "The play that breaks it." });
if (info.win) $("win").onclick = () => check($("win"), { cfg: info.win.cfg, model: info.win.model, title: "Played by the checker." });

// --- go

spec.value = info.files[`${info.name}.tla`];
try {
  screen = await makeScreen(canvas);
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
