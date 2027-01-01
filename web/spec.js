// A Worker that holds a game's spec in manyan and steps it, as studio/model.py
// and studio/game.py do for the desktop. The WebAssembly library cannot step a model made
// with the IR, so here the root module that joins the game to the real input is
// written out as text.

import createManyan from "./vendor/manyan/manyan.mjs";
import { explain } from "./errors.js";
import { levels, survey } from "./graph.js";

const REGISTER = 7777777;
const FORGET = 600, SLOW = 12, SOONEST = 8;   // see game.py

let compiled;   // manyan.wasm, from `begin`

let m, printed = [];

async function instance() {
  const module = await compiled;
  printed = [];
  m = await createManyan({
    noInitialRun: true,
    instantiateWasm: (imports, done) => {
      WebAssembly.instantiate(module, imports).then((i) => done(i, module));
      return {};
    },
    preRun: [(m) => m.FS.init(() => null, (c) => printed.push(c), (c) => printed.push(c))],
  });
  m.FS.mkdir("/work");
  m.FS.chdir("/work");
}

const output = () => new TextDecoder().decode(new Uint8Array(printed.splice(0).map((c) => c & 255)));

/** f(), or `otherwise` where manyan gives up by exiting. */
function attempt(f, otherwise) {
  try {
    return f();
  } catch (e) {
    const status = e?.name === "ExitStatus" ? e.status : null;
    m = null;   // whatever happened, this instance is not to be trusted again
    if (status === null && !(e instanceof RangeError)) throw e;
    return otherwise(status);
  }
}

const cString = (s) => m.stringToNewUTF8(s);

function ask(op, id, expr) {
  if (!m) throw new Error("manyan stopped");
  const text = attempt(() => {
    if (op === "initial") return m.UTF8ToString(m._manyan_initial());
    if (op === "next") return m.UTF8ToString(m._manyan_next(id));
    // manyan 0.36.5 gives a function over a product, such as Cells of Grid, only once it is worked out.
    const s = cString(expr.startsWith("TLCSet") ? expr : `TLCEval(\n${expr})`);
    try { return m.UTF8ToString(m._manyan_eval(id, s)); } finally { m._free(s); }
  }, () => '{"error": "manyan stopped"}');
  printed.length = 0;
  const r = JSON.parse(text);
  if (r && !Array.isArray(r) && Object.keys(r).join() === "error") throw new Error(r.error);
  return op === "eval" ? plain(r) : r;
}

// --- values, as TLA+ text (values.py)

// v with every sequence in it as an array.
function plain(v) {
  if (!v || typeof v !== "object" || "#tla" in v) return v;
  if (Array.isArray(v)) return v.map(plain);
  if ("#map" in v) {
    const seq = items(v);
    return seq ? seq.map(plain) : { "#map": v["#map"].map(plain) };
  }
  return Object.fromEntries(Object.entries(v).map(([k, x]) => [k, plain(x)]));
}

function items(v) {
  if (Array.isArray(v)) return v;
  if (v && typeof v === "object" && !Object.keys(v).length) return [];   // a record without fields is the empty sequence
  if (v && typeof v === "object" && "#map" in v) {
    const d = new Map(v["#map"]), out = [];
    for (let i = 1; i <= d.size; i++) {
      if (!d.has(i)) return null;
      out.push(d.get(i));
    }
    return out;
  }
  return null;
}

function fmt(v) {
  if (typeof v === "boolean") return v ? "TRUE" : "FALSE";
  if (typeof v === "string") return '"' + v.replace(/\\/g, "\\\\").replace(/"/g, '\\"').replace(/\n/g, "\\n") + '"';
  const seq = items(v);
  if (seq) return "<<" + seq.map(fmt).join(", ") + ">>";
  if (v && typeof v === "object") {
    if ("#set" in v) return "{" + v["#set"].map(fmt).join(", ") + "}";
    if ("#map" in v) return "(" + v["#map"].map(([k, x]) => `${fmt(k)} :> ${fmt(x)}`).join(" @@ ") + ")";
    if ("#tla" in v) return v["#tla"];
    return "[" + Object.entries(v).map(([k, x]) => `${k} |-> ${fmt(x)}`).join(", ") + "]";
  }
  return String(v);
}

const show = (state) => Object.entries(state).map(([k, v]) => `/\\ ${k} = ${fmt(v)}`).join("\n");

/** A command as draw.js wants it: sequences as arrays, records as objects, and what is written as text as text. */
function command([name, ...args]) {
  if (name === "Smooth" && args.length === 3 && Number.isInteger(args[1])) return [name, args[0], args[1], flatten(args[2])];
  if (name === "Animation" && args.length === 2 && Number.isInteger(args[0]) && items(args[1])) return [name, args[0], items(args[1]).map((f) => flatten(f))];
  if (name === "Smooth" || name === "Animation") throw new Error(`not a frame: ${fmt([name, ...args])}`);
  const plain = (v) => {
    const seq = items(v);
    if (seq) return seq.map(plain);
    return v && typeof v === "object" && ("#set" in v || "#map" in v || "#tla" in v) ? fmt(v) : v;
  };
  const written = name === "DrawText" || name === "DrawTextCentered";
  return [name, ...args.map((a, i) => (written && i === 0 && typeof a !== "string" ? fmt(a) : plain(a)))];
}

function flatten(frame, out = []) {
  const seq = items(frame);
  if (seq) {
    if (typeof seq[0] === "string") out.push(command(seq));
    else for (const x of seq) flatten(x, out);
  } else if (frame && typeof frame === "object" && "#set" in frame) for (const x of frame["#set"]) flatten(x, out);
  else throw new Error(`not a frame: ${fmt(frame)}`);
  return out;
}

// --- the root module

const defines = (files, op) => Object.values(files).some((t) => new RegExp(`^${op}\\s*==`, "m").test(t));

function rootModule({ name, files, model }, starts) {
  const read = (f) => `TLCGet(${REGISTER}).${f}`;
  const only = (op, f) => `Play${op}(K) == IF Assert(K \\subseteq ${read("keys")}, "${op} asks for a key that does not exist")
                 THEN {K \\cap ${read(f)}} ELSE {}`;
  const init = starts
    ? starts.map((s, i) => `  \\/ /\\ studio = ${i}\n` + Object.entries(s).map(([k, v]) => `     /\\ ${k} = ${fmt(v)}`).join("\n")).join("\n")
    : `  ${model.init} /\\ studio = <<>>`;
  return `---- MODULE Play ----
EXTENDS ${name}, TLC
VARIABLE studio
${only("KeysDown", "held")}
${only("KeysPressed", "tapped")}
PlayMousePosition(w, h) == {<<Clamp(${read("x")}, 0, w - 1), Clamp(${read("y")}, 0, h - 1)>>}
PlayInit ==
${init}
PlayNext == ${model.next} /\\ studio' = <<${["Sound", "Effects"].filter((n) => defines(files, n)).join(", ")}>>
====
`;
}

/** A model to search for a win, as Model.build_search in studio/model.py. */
const goalModule = ({ name, model }, starts, claim = "~Won") => `---- MODULE Goal ----
EXTENDS ${name}
GoalInit ==
${starts ? starts.map((s) => "  \\/ " + Object.entries(s).map(([k, v]) => `${k} = ${fmt(v)}`).join(" /\\ ")).join("\n") : "  " + model.init}
GoalNotWon == ${claim}
====
`;
const goalConfig = ({ model }, simple) => `CONSTANTS
${model.constants}
${simple ? "KeysDown <- OneAtATime\nKeysPressed <- OneAtATime\n" : ""}INIT GoalInit
NEXT ${model.next}
${model.view ? `VIEW ${model.view}\n` : ""}${(model.constraints ?? []).map((c) => `CONSTRAINT ${c}\n`).join("")}INVARIANT GoalNotWon
`;

const rootConfig = ({ model }) => `CONSTANTS
${model.constants}
KeysDown <- PlayKeysDown
KeysPressed <- PlayKeysPressed
MousePosition <- PlayMousePosition
INIT PlayInit
NEXT PlayNext
${model.invariants.map((i) => `INVARIANT ${i}\n`).join("")}`;

/** An error in a spec: a message that shows the place, and the place itself. See errors.js. */
class SpecError extends Error {
  constructor(text, where = null, keys = []) {
    const [message, place] = explain(text, where, Object.fromEntries(Object.entries(game.files).filter(([f]) => f.endsWith(".tla"))), keys);
    super(message);
    this.place = place;
  }
}

/** Where stepping from `state`, or evaluating `op` there, goes wrong. manyan says so when it checks, so check that one state. */
async function locate(state, op) {
  try {
    await instance();
    const files = { ...game.files, "Goal.tla": goalModule(game, state && [state], op ? `~${op}` : "TRUE"), "Goal.cfg": goalConfig(game, false) };
    for (const [f, text] of Object.entries(files)) m.FS.writeFile("/work/" + f, text);
    const own = m;
    attempt(() => own.callMain(["-deadlock", "-noGenerateSpecTE", "-timeout", "2", "-config", "Goal.cfg", "Goal"]), () => 0);
    const at = own._malloc(20);
    own._manyan_error_at(at);   // a struct, returned through a pointer in wasm32's C
    const [module, ...place] = Array.from(own.HEAPU32.subarray(at >> 2, (at >> 2) + 5));
    const name = module && own.UTF8ToString(module);
    return name && name !== "Goal" && place[0] ? [name, ...place] : null;
  } catch {
    return null;
  } finally {
    m = null;
  }
}

/** f(), or an error that says where. */
async function located(f, state, op, keys) {
  try {
    return f();
  } catch (e) {
    if (e instanceof SpecError) throw e;
    throw new SpecError(e.message, await locate(state, op), keys);
  }
}

/** The useful part of a report on a model that does not load. */
function errors(out) {
  const noise = /^(manyan version|Parsing file|Semantic |Starting|Finished|Computing|\*\*\* |Error: Parsing or semantic analysis failed)/;
  return [...new Set(out.split("\n").filter((x) => x.trim() && !noise.test(x)))].slice(0, 12).join("\n");
}

async function load(game, starts) {
  const used = !!m;
  if (!m) await instance();
  const files = { ...game.files, "Play.tla": rootModule(game, starts), "Play.cfg": rootConfig(game) };
  for (const [f, text] of Object.entries(files)) m.FS.writeFile("/work/" + f, text);
  const args = ["manyan", "-deadlock", "-config", "Play.cfg", "Play"];
  const argv = m._malloc(4 * (args.length + 1));
  args.forEach((a, i) => (m.HEAPU32[(argv >> 2) + i] = cString(a)));
  m.HEAPU32[(argv >> 2) + args.length] = 0;
  printed.length = 0;
  const status = attempt(() => m._manyan_explore_args(args.length, argv), (s) => s ?? 255);
  const out = output();
  if (status && used && !errors(out)) {   // an instance that has run before may stop without a word; a new one speaks
    m = null;
    return load(game, starts);
  }
  if (status) throw new SpecError(errors(out) || `manyan stopped with exit status ${status}`);
  const steps = (await located(() => ask("initial"), starts?.[0])).map(open);
  return starts ? steps.sort((a, b) => a.studio - b.studio) : steps;
}

function open(step) {
  const { studio, ...state } = step.state;
  return { ...step, state, studio };
}

// --- the game

let game, step, age = 0, usual = Infinity;   // usual: the milliseconds of the quickest tick, on this device
const pick = (xs) => xs[Math.floor(Math.random() * xs.length)];

async function jump(state) {
  [step] = await load(game, [state]);
  age = 0;
}

let kept = null;   // the names of the variables that Kept says to keep
/** Begin, with the values from last time of the variables that Kept names. */
async function start(saved) {
  const steps = await load(game);
  if (!steps.length) throw new Error("Init has no solution");
  const { state } = pick(steps);
  await jump(state);
  kept = null;
  if (!defines(game.files, "Kept")) return;
  const names = await located(() => ask("eval", step.id, "Kept"), step.state, "Kept");
  kept = names?.["#set"] ?? items(names);
  if (!kept?.length || !kept.every((n) => n in state)) throw new Error(`Kept is to be a set of the names of variables, such as {"${Object.keys(state)[0]}"}`);
  if (!saved || !kept.some((n) => n in saved)) return;
  try {   // what an older version of the game kept may not fit any more
    await jump(Object.fromEntries(Object.entries(state).map(([k, v]) => [k, kept.includes(k) && k in saved ? saved[k] : v])));
    flatten(ask("eval", step.id, "Draw"));
    if (step.violated?.length) await jump(state);
  } catch {
    await jump(state);
  }
}

async function view(more) {
  const frame = await located(() => ask("eval", step.id, "Draw"), step.state, "Draw");
  const music = !defines(game.files, "Music") ? [] : await located(() => flatten(ask("eval", step.id, "Music")), step.state, "Music");
  return { state: step.state, music, kept: kept && Object.fromEntries(kept.map((n) => [n, step.state[n]])), text: show(step.state), frame: await located(() => flatten(frame), step.state, "Draw"),
    violated: step.violated ?? [], ...more };
}

async function windowOf() {
  const w = { title: game.name, width: 640, height: 480, fps: 60,
    ...(defines(game.files, "Window") ? await located(() => ask("eval", step.id, "Window"), step.state, "Window") : {}) };
  for (const k of ["width", "height", "fps", "tps"]) if (k in w && !(Number.isInteger(w[k]) && w[k] > 0)) throw new Error(`Window: ${k} is to be a number from 1, not ${fmt(w[k])}`);
  return w;
}

/** Tell the root module what the player is doing. */
function input(keys, held, tapped, mouse) {
  const names = (ks) => "{" + ks.map((k) => `"${k}"`).join(",") + "}";
  ask("eval", step.id, `TLCSet(${REGISTER}, [keys |-> ${names(keys)}, held |-> ${names(held)}, ` +
    `tapped |-> ${names(tapped)}, x |-> ${mouse[0]}, y |-> ${mouse[1]}])`);
}

const ops = {
  begin({ wasm }) {
    compiled = wasm ? WebAssembly.compile(wasm)
      : fetch(new URL("./vendor/manyan/manyan.wasm", import.meta.url))
        .then((r) => { if (!r.ok) throw new Error(`manyan.wasm: ${r.status}`); return r.arrayBuffer(); })
        .then((b) => WebAssembly.compile(b));
    compiled.catch(() => {});   // whoever needs it will hear of it
  },

  /** Load a spec. With `keep`, go on from that state, for the variables the spec still has. */
  async load({ game: g, keep, saved }) {
    game = g;
    usual = Infinity;
    if (!defines(g.files, "Draw")) throw new Error(`${g.name} does not define Draw`);
    await start(saved);
    if (keep) await jump(Object.fromEntries(Object.entries(step.state).map(([k, v]) => [k, k in keep ? keep[k] : v])));
    return view({ window: await windowOf() });
  },
  async jump({ state }) { await jump(state); return view(); },
  async restart({ saved }) { await start(saved); return view(); },

  async tick({ keys, held, tapped, mouse }) {
    if (age >= FORGET || !m) await jump(step.state);
    age++;
    const clock = performance.now();
    const steps = await located(() => (input(keys, held, tapped, mouse), ask("next", step.id)), step.state, null, keys);
    const took = performance.now() - clock;
    usual = Math.min(usual, took);
    if (took > Math.max(SLOW, 3 * usual) && age >= SOONEST) age = FORGET;   // on a slow phone, every tick may take that long
    if (!steps.length) return { still: true };
    step = open(pick(steps));
    return view({ sound: flatten(step.studio) });
  },

  /** What Draw says of each state of a trace. */
  async frames({ game: g, states }) {
    game = g;
    const out = [];
    for (let i = 0; i < states.length; i += 100)
      for (step of await load(game, states.slice(i, i + 100))) out.push(await view());
    return { views: out, window: await windowOf() };
  },

  /** The keys that take the game from here to the state `want`, as text; with a ? if luck is needed too. */
  async move({ keys, names, want }) {
    const same = (v) => JSON.stringify(plain(v), (_, x) => (x && typeof x === "object" && !Array.isArray(x) ? Object.fromEntries(Object.entries(x).sort(([a], [b]) => (a < b ? -1 : 1))) : x));
    const wanted = same(want);   // the fields of a record may come in another order
    for (const down of [[], ...names.map((k) => [k]), ...names.flatMap((a, i) => names.slice(i + 1).map((b) => [a, b]))]) {
      input(keys, down, down, [0, 0]);
      const steps = ask("next", step.id).map(open);
      if (steps.some((s) => same(s.state) === wanted)) return (down.join(" + ") || "wait") + (steps.length > 1 ? "?" : "");
    }
    return "?";
  },

  /** The states of a shortest play that makes Won true, from `state` or the start; null if time runs out. */
  async solve({ game: g, state, seconds = 0, simple = false }) {
    if (!defines(g.files, "Won")) throw new Error("This spec does not say what winning is: define  Won == ...");
    const files = { ...g.files, "Goal.tla": goalModule(g, state && [state]), "Goal.cfg": goalConfig(g, simple) };
    const r = await ops.check({ files, spec: "Goal", cfg: "Goal.cfg", options: seconds ? ["-timeout", String(seconds)] : [] });
    if (r.status === 0 || r.status === 12) return r.states;
    if (r.status === 124 || r.status === 125) return null;
    throw new Error(errors(r.output));
  },

  /** What is in the game, as `tgstudio explore` says it; null if time runs out. With `best`, and more than one start,
      `levels` are that many of the starts that take longest to win, as `tgstudio levels` has them. */
  async survey({ game: g, seconds = 0, best = 0 }) {
    game = g;
    const won = defines(g.files, "Won") ? "Won" : "FALSE", { model } = g;
    const files = { ...g.files, "Survey.tla": `---- MODULE Survey ----
EXTENDS ${g.name}
VARIABLE studio
SurveyInit == ${model.init} /\\ studio = ${won}
SurveyNext == ${model.next} /\\ studio' = ${won}${won === "Won" ? "'" : ""}
====
`, "Survey.cfg": goalConfig({ model: { ...model, next: "SurveyNext" } }, false).replace("INIT GoalInit", "INIT SurveyInit").replace("INVARIANT GoalNotWon\n", "") };
    const r = await ops.check({ files, spec: "Survey", cfg: "Survey.cfg", dump: true, options: seconds ? ["-timeout", String(seconds)] : [] });
    if (r.status === 124 || r.status === 125) return null;
    if (r.status) throw new SpecError(errors(r.output) || `manyan stopped with exit status ${r.status}`);
    const s = survey(r.dump);
    const all = best && s.goals && s.starts > 1 ? levels(r.dump, best) : [], can = all.filter((l) => l.ticks >= 0);
    // The states are text: have them as values.
    const [first] = s.trap || s.end || can.length ? await load(g) : [];
    const parts = (label) => label.split("\n/\\ ").map((p) => p.replace(/^\/\\ /, "")).filter((p) => !p.startsWith("studio = "));
    const value = (label) => ask("eval", first.id, `[${parts(label).map((p) => p.replace(" = ", " |-> ")).join(", ")}]`);
    for (const k of ["trap", "end"]) if (s[k]) s[k] = s[k].map(value);
    if (can.length) {
      const one = parts(all[0].start), differ = one.map(() => false);   // the variables that make one start another
      for (const l of all) parts(l.start).forEach((p, i) => { if (p !== one[i]) differ[i] = true; });
      s.levels = { won: can.length, least: can.at(-1).ticks, most: can[0].ticks,
        best: can.slice(0, best).map((l) => ({ ...l, start: value(l.start), text: parts(l.start).filter((_, i) => differ[i]).join(", ") })) };
    }
    return { ...s, wins: won === "Won" };
  },

  /** Model check, as `tgstudio check` does. With `dump`, it gives the graph of the states too. */
  async check({ files, spec, cfg, options = [], dump = false }) {
    await instance();
    const { FS } = m;
    // A .cfg may leave out Init and Next, as `tgstudio check` has it.
    const named = files[cfg].replace(/\\\*.*/g, "").match(/\b(INIT|SPECIFICATION)\b/) ? "" : "\nINIT Init\nNEXT Next\n";
    for (const [f, text] of Object.entries({ ...files, [cfg]: files[cfg] + named })) FS.writeFile("/work/" + f, text);
    const status = attempt(
      () => m.callMain(["-deadlock", "-noGenerateSpecTE", "-result", "/result.json", ...(dump ? ["-dump", "dot", "/graph.dot"] : []), ...options, "-config", cfg, spec]),
      (s) => s ?? 255);
    const found = FS.analyzePath("/result.json").exists && FS.readFile("/result.json", { encoding: "utf8" });
    const result = found ? JSON.parse(found) : {};
    return { status, ...(dump && FS.analyzePath("/graph.dot").exists && { dump: FS.readFile("/graph.dot") }), output: output(), states: result.states ?? [], distinct: result.distinct, violated: result.violated ?? [] };
  },
};

self.onmessage = async ({ data: { id, op, ...args } }) => {
  try {
    self.postMessage({ id, ok: await ops[op](args) });
  } catch (e) {
    self.postMessage({ id, error: e?.message ?? String(e), place: e?.place });
  }
};
