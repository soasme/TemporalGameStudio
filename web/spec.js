// A Worker that holds a game's spec in manyan and steps it, as studio/model.py
// and studio/game.py do for the desktop. The WebAssembly library cannot step a model made
// with the IR, so here the root module that joins the game to the real input is
// written out as text.

import createManyan from "./vendor/manyan/manyan.mjs";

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
    const s = cString(expr);
    try { return m.UTF8ToString(m._manyan_eval(id, s)); } finally { m._free(s); }
  }, () => '{"error": "manyan stopped"}');
  printed.length = 0;
  const r = JSON.parse(text);
  if (r && !Array.isArray(r) && Object.keys(r).join() === "error") throw new Error(r.error);
  return r;
}

// --- values, as TLA+ text (values.py)

function items(v) {
  if (Array.isArray(v)) return v;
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
PlayNext == ${model.next} /\\ studio' = ${defines(files, "Sound") ? "Sound" : "<<>>"}
====
`;
}

/** A model to search for a win, as Model.build_search in studio/model.py. */
const goalModule = ({ name, model }, starts) => `---- MODULE Goal ----
EXTENDS ${name}
GoalInit ==
${starts ? starts.map((s) => "  \\/ " + Object.entries(s).map(([k, v]) => `${k} = ${fmt(v)}`).join(" /\\ ")).join("\n") : "  " + model.init}
GoalNotWon == ~Won
====
`;
const goalConfig = ({ model }, simple) => `CONSTANTS
${model.constants}
${simple ? "KeysDown <- OneAtATime\nKeysPressed <- OneAtATime\n" : ""}INIT GoalInit
NEXT ${model.next}
${model.view ? `VIEW ${model.view}\n` : ""}INVARIANT GoalNotWon
`;

const rootConfig = ({ model }) => `CONSTANTS
${model.constants}
KeysDown <- PlayKeysDown
KeysPressed <- PlayKeysPressed
MousePosition <- PlayMousePosition
INIT PlayInit
NEXT PlayNext
${model.invariants.map((i) => `INVARIANT ${i}\n`).join("")}`;

/** The useful part of a report on a model that does not load. */
function errors(out) {
  const noise = /^(manyan version|Parsing file|Semantic |Starting|Finished|Computing|\*\*\* |Error: Parsing or semantic analysis failed)/;
  return [...new Set(out.split("\n").filter((x) => x.trim() && !noise.test(x)))].slice(0, 12).join("\n");
}

async function load(game, starts) {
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
  if (status) throw new Error(errors(out) || `manyan stopped with exit status ${status}`);
  const steps = ask("initial").map(open);
  return starts ? steps.sort((a, b) => a.studio - b.studio) : steps;
}

function open(step) {
  const { studio, ...state } = step.state;
  return { ...step, state, studio };
}

// --- the game

let game, step, age = 0;
const pick = (xs) => xs[Math.floor(Math.random() * xs.length)];

async function jump(state) {
  [step] = await load(game, [state]);
  age = 0;
}

async function start() {
  const steps = await load(game);
  if (!steps.length) throw new Error("Init has no solution");
  await jump(pick(steps).state);
}

const view = (more) => ({
  state: step.state, text: show(step.state), frame: flatten(ask("eval", step.id, "Draw")),
  violated: step.violated ?? [], ...more,
});

const windowOf = () => ({
  title: game.name, width: 640, height: 480, fps: 60,
  ...(defines(game.files, "Window") ? ask("eval", step.id, "Window") : {}),
});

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
  async load({ game: g, keep }) {
    if (!defines(g.files, "Draw")) throw new Error(`${g.name} does not define Draw`);
    game = g;
    await start();
    if (keep) await jump(Object.fromEntries(Object.entries(step.state).map(([k, v]) => [k, k in keep ? keep[k] : v])));
    return view({ window: windowOf() });
  },
  async jump({ state }) { await jump(state); return view(); },
  async restart() { await start(); return view(); },

  async tick({ keys, held, tapped, mouse }) {
    if (age >= FORGET || !m) await jump(step.state);
    age++;
    const clock = performance.now();
    input(keys, held, tapped, mouse);
    const steps = ask("next", step.id);
    if (performance.now() - clock > SLOW && age >= SOONEST) age = FORGET;
    if (!steps.length) return { still: true };
    step = open(pick(steps));
    return view({ sound: flatten(step.studio) });
  },

  /** What Draw says of each state of a trace. */
  async frames({ game: g, states }) {
    game = g;
    const out = [];
    for (let i = 0; i < states.length; i += 100)
      for (step of await load(game, states.slice(i, i + 100))) out.push(view());
    return { views: out, window: windowOf() };
  },

  /** The keys that take the game from here to the state `want`, as text; with a ? if luck is needed too. */
  async move({ keys, names, want }) {
    const wanted = fmt(want);
    for (const down of [[], ...names.map((k) => [k]), ...names.flatMap((a, i) => names.slice(i + 1).map((b) => [a, b]))]) {
      input(keys, down, down, [0, 0]);
      const steps = ask("next", step.id).map(open);
      if (steps.some((s) => fmt(s.state) === wanted)) return (down.join(" + ") || "wait") + (steps.length > 1 ? "?" : "");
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

  /** Model check, as `tstudio check` does. */
  async check({ files, spec, cfg, options = [] }) {
    await instance();
    const { FS } = m;
    for (const [f, text] of Object.entries(files)) FS.writeFile("/work/" + f, text);
    const status = attempt(
      () => m.callMain(["-deadlock", "-noGenerateSpecTE", "-result", "/result.json", ...options, "-config", cfg, spec]),
      (s) => s ?? 255);
    const found = FS.analyzePath("/result.json").exists && FS.readFile("/result.json", { encoding: "utf8" });
    const result = found ? JSON.parse(found) : {};
    return { status, output: output(), states: result.states ?? [], distinct: result.distinct, violated: result.violated ?? [] };
  },
};

self.onmessage = async ({ data: { id, op, ...args } }) => {
  try {
    self.postMessage({ id, ok: await ops[op](args) });
  } catch (e) {
    self.postMessage({ id, error: e?.message ?? String(e) });
  }
};
