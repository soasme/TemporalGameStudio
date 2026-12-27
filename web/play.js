// The page of one game: input, the loop, the spec beside it, and the checker.

import { makeScreen } from "./draw.js";
import { explain } from "./errors.js";
import { Input, Kept, Spec, keysOf, tell as write } from "./runtime.js";
import { numbersOf, numbersOfConfig, rangeOf, turned } from "./tune.js";
import { mute, playMusic, playSounds, unlockSound } from "./sound.js";

const $ = (id) => document.getElementById(id);
const info = JSON.parse($("game").textContent);
const canvas = $("canvas"), spec = $("spec"), note = $("note");

const newSpec = () => new Spec(new URL("./spec.js", import.meta.url));
const NAME = `${info.name}.tla`, CFG = `${info.name}.cfg`;
const cfg = $("cfg"), big = $("big");   // only in the playground: what to check, and the constants to play with
const files = () => ({ ...info.files, [NAME]: spec.value, ...(cfg && { [CFG]: cfg.value }) });
const model = () => (cfg ? readConfig(cfg.value) : info.model);
/** The model to play: the one to check, but with the constants for playing, if there are any. */
function toPlay() {
  if (!cfg || !big.value.trim()) return model();
  const small = model(), large = readConfig(big.value);
  return { ...large, invariants: large.invariants.length ? large.invariants : small.invariants, view: large.view || small.view };
}
const game = (m = toPlay()) => ({ name: info.name, files: files(), model: m });

/** Where the numbers to turn are written: the spec, and the constants that are played with. */
const HEAD = "CONSTANTS\n";
const texts = () => [
  { find: numbersOf, get: () => spec.value, set: (t) => (spec.value = t) },
  cfg ? { find: numbersOfConfig, get: () => (big.value.trim() ? big : cfg).value, set: (t) => ((big.value.trim() ? big : cfg).value = t) }
    : { find: numbersOfConfig, get: () => HEAD + info.model.constants, set: (t) => (info.model.constants = t.slice(HEAD.length)) }];
const constants = info.model.constants;

/** A .cfg file, as spec.js wants it. */
function readConfig(text) {
  const parts = { constants: "", invariants: "", init: "", next: "", view: "", constraint: "" };
  let at = null;
  for (const word of text.replace(/\\\*[^\n]*/g, "").split(/(\s+)/)) {
    const section = /^(CONSTANT|INVARIANT|INIT|NEXT|VIEW|CONSTRAINT)S?$/.exec(word)?.[1];
    if (section) at = { CONSTANT: "constants", INVARIANT: "invariants" }[section] ?? section.toLowerCase();
    else if (/^(SPECIFICATION|PROPERT(Y|IES)|ACTION_CONSTRAINTS?|SYMMETRY|ALIAS|CHECK_DEADLOCK|POSTCONDITION)$/.test(word)) at = null;
    else if (at) parts[at] += word;
  }
  const words = (s) => s.split(/\s+/).filter(Boolean);
  return { constants: parts.constants, invariants: words(parts.invariants),
    init: words(parts.init)[0] ?? "Init", next: words(parts.next)[0] ?? "Next", view: words(parts.view)[0] ?? "", constraints: words(parts.constraint) };
}

const input = new Input(canvas, info.keyNames, {
  drag: info.pointer, pad: info.touch, onKey: (k) => k === "space" && !playing && !$("start").hidden && !$("start").disabled && (begin(), true) });

// --- the loop

let screen, live = newSpec(), view, playing = false, busy = false, tps = 60;
let past = [], rewinding = false, rewound = false, owed = 0, last = 0;
let film = null;   // {views, at}: a trace being shown instead of the game

const say = (text, bad = false) => { write(note, text); note.classList.toggle("bad", bad); };

function fault(e) {
  playing = false;
  say(e.message, true);
  if (e.place?.[0] === info.name) select(e.place);
  buttons();
}

/** Show a place in the spec: [module, line, column, end line, end column]. */
function select([, line, column, endLine, endColumn]) {
  const lines = spec.value.split("\n"), at = (l, c) => lines.slice(0, l - 1).join("\n").length + (l > 1) + c;
  const typing = document.activeElement === spec;
  if (matchMedia("(pointer: coarse)").matches && !typing) return;   // it would bring up the keyboard
  const before = document.activeElement, x = scrollX, y = scrollY;
  spec.focus({ preventScroll: true });
  spec.setSelectionRange(at(line, column - 1), at(endLine, endColumn));
  spec.scrollTop = (line - 6) * parseFloat(getComputedStyle(spec).lineHeight);
  spec.scrollLeft = 0;
  if (!typing && before !== $("apply")) before?.focus?.({ preventScroll: true });
  scrollTo(x, y);
}

function show(v) {
  view = v;
  if (!$("state").hidden) $("state").textContent = v.text;
  repaint();
}

function repaint() {
  try {
    screen.paint(view.frame);
  } catch (e) {
    const [message, place] = explain(e.message, null, files());
    fault(Object.assign(new Error(message), { place }));
  }
}

function fit(w) {
  tps = w.tps ?? w.fps;
  screen.size(w.width, w.height, w.title);
  $("arena").style.setProperty("--shape", w.width / w.height);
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
    if (!note.hidden && v.text !== before.text) say("");   // a hint, that has been taken or passed by
    show(v);
    playSounds(screen.start(v.sound), info.assets);
    store.note(v);
    if (v.violated.length) fault(new Error(`Violated: ${v.violated.join(", ")}\n${v.text}`));
  } catch (e) {
    if (from === live) fault(e);
  } finally {
    busy = false;
  }
}

const NONE = [], store = new Kept(info.name);
function hear() {
  try {
    playMusic(playing && !film && !document.hidden ? view.music : NONE, info.assets);
  } catch (e) {
    view.music = NONE;
    fault(e);
  }
}
document.addEventListener("visibilitychange", () => document.hidden && hear());

function loop(now) {
  requestAnimationFrame(loop);
  const dt = Math.min((now - last) / 1000, 0.1);
  if (view && screen.moving) repaint();
  last = now;
  hear();
  if (film) {
    if (film.on && (owed += dt * 6) >= 1) {
      owed = 0;
      if (film.at < film.views.length - 1) filmTo(film.at + 1);
      else { film.on = false; buttons(); }
    }
  } else if (rewinding && !busy) {
    if (past.length) { screen.calm(); show(past.pop()); rewound = true; say(""); }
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
$("mute").onclick = () => {
  const off = $("mute").getAttribute("aria-pressed") !== "true";
  $("mute").setAttribute("aria-pressed", off);
  mute(off);
};
$("full").hidden = !document.fullscreenEnabled;
$("full").onclick = () => $("arena").requestFullscreen().then(() => canvas.focus());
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
  knobs();
  try {
    const v = await live.ask("load", { game: game(), keep, saved: store.saved });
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
  info.model.constants = constants;
  if (cfg) { cfg.value = info.files[CFG]; big.value = info.big; history.replaceState(null, "", location.pathname + location.search); }
  enter();
};

// --- tuning: a slider for each number of the game, which changes the text that says it

const PATIENCE = 4000;   // milliseconds for a game to load with a number, before that number is too much
let known = "";

function knobs() {
  const all = texts().flatMap((text) => text.find(text.get()).map((n, i) => ({ text, i, n })));
  const names = all.map(({ n }) => n.name).join();
  $("tune").hidden = !all.length;
  const fresh = names !== known;
  if (fresh) $("knobs").replaceChildren(...all.map(({ text, i, n }) => {
    const row = document.createElement("label"), name = document.createElement("b"), about = document.createElement("small");
    const slide = document.createElement("input"), value = document.createElement("output");
    [name.textContent, about.textContent] = [n.name, n.about];
    Object.assign(slide, { type: "range", step: 1 });
    row.append(name, slide, value, about);
    row.knob = { slide, value };
    slide.oninput = () => { value.textContent = slide.value; turn(text, i, +slide.value); };
    slide.onchange = () => $("start").hidden && canvas.focus({ preventScroll: true });   // the arrows play again
    return row;
  }));
  known = names;
  [...$("knobs").children].forEach(({ knob: { slide, value } }, k) => {
    const { n } = all[k], [min, max] = rangeOf(n.value);
    if (fresh || n.value < +slide.min || n.value > +slide.max) [slide.min, slide.max] = [min, max];
    slide.value = value.textContent = n.value;
  });
}

let turning = false, wanted = null;
/** Write a number, and go on playing with it. */
async function turn(text, i, to) {
  wanted = [text, i, to];
  if (turning) return;
  turning = true;
  while (wanted) {
    const [text, i, to] = wanted, was = text.get();
    wanted = null;
    text.set(turned(was, text.find(was)[i], to));
    await settled();
    if (film) { film = null; $("start").hidden = true; }
    busy = true;
    let late;
    try {
      const slow = new Promise((_, no) => { late = setTimeout(() => no(null), PATIENCE); });
      const v = await Promise.race([slow, live.ask("load", { game: game(), keep: view?.state })]);
      rewound = false;
      fit(v.window);
      if (note.classList.contains("bad") && $("start").hidden) playing = true;   // what had stopped it may be gone
      say("");
      show(v);
      buttons();
    } catch (e) {
      const name = text.find(was)[i].name;
      if (!e) { live.worker.terminate(); live = newSpec(); }
      text.set(was);
      knobs();
      say(`${name} = ${to} ${e ? "does not work" : "makes the game too large to play"}, so it is ${text.find(was)[i].value} again.${e ? "\n" + e.message : ""}`);
      try { await live.ask("load", { game: game(), keep: view?.state }); } catch (e) { fault(e); }
    }
    clearTimeout(late);
    busy = false;
  }
  turning = false;
}

// --- sharing: the spec, compressed, is the link

const through = (stream, bytes) => new Response(new Blob([bytes]).stream().pipeThrough(stream)).arrayBuffer();

async function link() {
  const text = new TextEncoder().encode(JSON.stringify([spec.value, cfg.value, big.value]));
  const packed = new Uint8Array(await through(new CompressionStream("deflate-raw"), text));
  let s = "";
  for (const b of packed) s += String.fromCharCode(b);
  return `${location.origin}${location.pathname}#${btoa(s).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "")}`;
}

async function fromLink() {
  if (!cfg || location.hash.length < 2) return;
  try {
    const packed = Uint8Array.from(atob(location.hash.slice(1).replace(/-/g, "+").replace(/_/g, "/")), (c) => c.charCodeAt(0));
    const [a, b, c = ""] = JSON.parse(new TextDecoder().decode(await through(new DecompressionStream("deflate-raw"), packed)));
    [spec.value, cfg.value, big.value] = [String(a), String(b), String(c)];
  } catch {
    say("This link is damaged, so here is the game to start from instead.", true);
  }
}

/** Begin from one of the starting games. */
function startFrom(kind) {
  const s = info.templates[kind];
  if (!s) return;
  Object.assign(info.files, { [NAME]: s.tla, [CFG]: s.cfg });
  info.big = s.big;
  [spec.value, cfg.value, big.value] = [s.tla, s.cfg, s.big];
  $("template").value = kind;
}
if (cfg) $("template").onchange = () => {
  startFrom($("template").value);
  history.replaceState(null, "", `${location.pathname}?template=${$("template").value}`);
  try { localStorage.removeItem(store.key); } catch { /* nothing was kept */ }
  spec.scrollTop = 0;
  enter();
};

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
  tell("Trying every possible player…");
  try {
    const r = await Promise.race([stopped, worker.ask("check", { files: files(), spec: info.name, cfg })]);
    const took = ((performance.now() - clock) / 1000).toFixed(1);
    if (r.status === 0) $("report").textContent = `No player can break it. ${r.distinct.toLocaleString()} states, ${took} seconds.`;
    else if (r.states.length) {
      $("report").textContent = `Found it in ${took} seconds: ${r.violated.join(", ")} is false after ${r.states.length - 1} steps.`;
      await watch(r.states, game(model), (op, args) => Promise.race([stopped, worker.ask(op, args)]), title);
    } else $("report").textContent = r.output.trim().split("\n").slice(-12).join("\n");
  } catch (e) {
    $("report").textContent = e ? e.message : "Stopped.";
  }
  worker.worker.terminate();
  checking = null;
  button.textContent = label;
  buttons();
}

$("check").onclick = () => check($("check"), { cfg: info.check ?? `${info.name}.cfg`, model: cfg ? model() : info.small, title: "The play that breaks it." });

/** Do some work in a Worker of its own, with a button that can stop it. */
async function apart(button, tell, waiting, work) {
  if (checking) return checking.end();
  const label = button.textContent, worker = checking = newSpec();
  const stopped = new Promise((_, reject) => { worker.end = () => { worker.worker.terminate(); reject(null); }; });
  button.textContent = "Stop";
  tell(waiting);
  try {
    await work((op, args) => Promise.race([stopped, worker.ask(op, args)]));
  } catch (e) {
    tell(e ? e.message : "Stopped.");
  }
  worker.worker.terminate();
  checking = null;
  button.textContent = label;
  buttons();
}
const tell = (text) => { $("report").hidden = false; $("report").textContent = text; $("ways").hidden = true; };

/** Show a play that the checker found. */
async function watch(states, g, ask, title) {
  const v = await ask("frames", { game: g, states });
  await settled();
  playing = false;
  $("start").hidden = true;
  fit(v.window);
  film = { views: v.views, at: 0, on: true, title };
  filmTo(0);
  canvas.scrollIntoView({ block: "center", behavior: matchMedia("(prefers-reduced-motion: reduce)").matches ? "auto" : "smooth" });
}

$("explore").onclick = () => apart($("explore"), tell, "Looking at every state…", async (ask) => {
  const clock = performance.now(), g = game(cfg ? model() : info.small), s = await ask("survey", { game: g, seconds: 60 });
  if (!s) return tell("There are too many states to see them all in a minute. Make the world smaller for the checker.");
  const n = (k, one, many = one + "s") => `${k.toLocaleString()} ${k === 1 ? one : many}`, cut = g.model.constraints?.length ? `, or the ${g.model.constraints.join(" and ")} leaves them out` : "";
  const out = [`${n(s.states, "state")}, the furthest ${n(s.deepest, "tick")} away. (${((performance.now() - clock) / 1000).toFixed(1)} seconds)`];
  if (s.wins) out.push(!s.goals ? "Won can never be reached." : `Won can be reached in ${n(s.soonest, "tick")}.\n` + (!s.traps ? "From everywhere there is still a way to win: there are no traps."
    : `From ${n(s.traps, "state")} (${Math.max(Math.floor(100 * s.traps / s.states), 1)}%) there is no way to win any more${cut}.`));
  if (s.ends) out.push(`In ${n(s.ends, "state")} nothing can happen any more${cut}.`);
  else out.push("There is always something that can happen.");
  tell(out.join("\n\n"));
  const ways = [[s.goals && s.trap, "Watch the soonest trap", "After this you cannot win."], [s.end, "Watch the soonest end", "After this nothing can happen."]].filter(([way]) => way);
  $("ways").hidden = !ways.length;
  $("ways").replaceChildren(...ways.map(([way, label, title]) => {
    const b = document.createElement("button");
    b.textContent = label;
    b.onclick = () => apart(b, () => {}, "", (ask) => watch(way, g, ask, title));
    return b;
  }));
});

if ($("win")) $("win").onclick = () => apart($("win"), tell, "Looking for the shortest way to win…", async (ask) => {
  const clock = performance.now(), g = game(info.win?.model ?? (cfg ? model() : info.small));
  const states = await ask("solve", { game: g });
  if (!states.length) return tell("There is no way to win.");
  tell(`Won in ${states.length - 1} steps, found in ${((performance.now() - clock) / 1000).toFixed(1)} seconds.`);
  await watch(states, g, ask, "Played by the checker.");
});

if ($("hint")) $("hint").onclick = () => apart($("hint"), say, "Thinking…", async (ask) => {
  if (film) return say("Restart the game to get hints.");
  if (note.classList.contains("bad")) return;
  playing = false;
  await settled();
  const here = view.state, g = game();
  const one = await ask("solve", { game: g, state: here, seconds: 10, simple: true });
  const states = one?.length === 0 ? await ask("solve", { game: g, state: here, seconds: 10 }) : one;
  if (!states) say("No way to win was found in 10 seconds.");
  else if (!states.length) say("You cannot win from here. Rewind, or start again.");
  else if (states.length === 1) say("You have won.");
  else {
    if (rewound) { rewound = false; await live.ask("jump", { state: here }); }
    const names = keysOf(spec.value, info.keyNames).map(([k]) => k), n = states.length - 1;
    const move = await live.ask("move", { keys: info.keyNames, names, want: states[1] });
    say(`Try ${move}. You can win in ${n} ${n === 1 ? "step" : "steps"}.`);
    for (const b of document.querySelectorAll("[data-key]")) b.classList.toggle("on", move.replace("?", "").split(" + ").includes(b.dataset.key));
    setTimeout(() => document.querySelectorAll("[data-key].on").forEach((b) => b.classList.remove("on")), 1500);
  }
  if ($("start").hidden) { playing = true; canvas.focus({ preventScroll: true }); }
});

// --- go

spec.value = info.files[NAME];
if (cfg) {
  cfg.value = info.files[CFG];
  startFrom(new URLSearchParams(location.search).get("template"));
  await fromLink();
  input.pad(keysOf(spec.value, info.keyNames));
  addEventListener("hashchange", async () => { await fromLink(); enter(); });
}
try {
  screen = await makeScreen(canvas, { ...info.screen, assets: info.assets });
  const v = await live.ask("load", { game: game(), saved: store.saved });
  fit(v.window);
  show(v);
  knobs();
  $("start").disabled = false;
  $("start").textContent = "Play";
  requestAnimationFrame(loop);
} catch (e) {
  $("start").hidden = true;
  fault(e);
}
