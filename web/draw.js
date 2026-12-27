// rules.py for the browser: commands from the spec become calls of raylib,
// compiled to WebAssembly. The table of rules comes with the game.

import raylib_run from "./vendor/raylib/raylib.js";
import { Stage } from "./effects.js";

/** `rules` and `colors` are studio/rules.py's; `assets` holds pictures and sounds by name, in base64. */
export async function makeScreen(canvas, { rules, effects, colors, wasm, assets = {} }) {
  const test = document.createElement("canvas");
  if (!test.getContext("webgl2") && !test.getContext("webgl"))
    throw new Error("This browser has WebGL turned off, and the games need it to draw. Turn on hardware acceleration in its settings, or try another browser.");
  const rl = await raylib_run(canvas, null, null, wasm);
  rl.SetTraceLogLevel(4);

  const made = new Map();
  const color = (v) => {
    const c = typeof v === "string" ? colors[v.toUpperCase()] : v;
    const ok = Array.isArray(c) && (c.length === 3 || c.length === 4) && c.every((x) => Number.isInteger(x) && x >= 0 && x <= 255);
    if (!ok) throw new Error(`${JSON.stringify(v)} is not a colour; use <<r, g, b>> or one of ${Object.keys(colors).join(", ").toLowerCase()}`);
    const key = c.join();
    if (!made.has(key)) made.set(key, new rl.Color({ r: c[0], g: c[1], b: c[2], a: c[3] ?? 255 }));
    return made.get(key);
  };
  const integer = (v) => {
    if (!Number.isInteger(v)) throw new Error(`expected an integer, got ${JSON.stringify(v)}`);
    return v;
  };
  const text = (v) => (typeof v === "string" ? v : JSON.stringify(v));
  // Structs are reused, as each one is allocated in raylib's memory.
  const pool = { p: [0, 1, 2].map(() => new rl.Vector2()), r: [0, 1].map(() => new rl.Rectangle()), m: [new rl.Camera2D()] };
  const fields = (v, names, kind) => {
    if (!v || typeof v !== "object" || !names.every((n) => n in v)) throw new Error(`expected a ${kind} with ${names.join(", ")}`);
    return names.map((n) => v[n]);
  };
  const point = (v, struct) => {
    if (!Array.isArray(v) || v.length !== 2) throw new Error("expected a point <<x, y>>");
    return Object.assign(struct, { x: integer(v[0]), y: integer(v[1]) });
  };
  const textures = new Map();
  const texture = (file) => {
    if (!textures.has(file)) {
      if (!(file in assets)) throw new Error(`no such file: ${file}`);
      const path = `/${textures.size}.${file.split(".").pop()}`;
      rl.mod.FS.writeFile(path, decode(assets[file]));
      // Not rl.LoadTexture, which looks for it on the web, nor rl.Texture2D, which writes to wrong addresses.
      const t = { _address: rl.mod._malloc(20) };
      rl.mod.cwrap("LoadTexture", "void", ["pointer", "string"])(t._address, path);
      if (!rl.mod.getValue(t._address, "i32")) throw new Error(`${file} is not a picture that raylib can load`);
      textures.set(file, t);
    }
    return textures.get(file);
  };
  // The letters of rules.py. `next` gives an unused struct of the kind.
  const convert = {
    i: integer, f: integer, "%": (v) => integer(v) / 100, c: color, s: text, t: texture,
    p: (v, next) => point(v, next()),
    r: (v, next) => {
      const [x, y, width, height] = fields(v, ["x", "y", "width", "height"], "Rectangle").map(integer);
      return Object.assign(next(), { x, y, width, height });
    },
    m: (v, next) => {
      const [offset, target, rotation, zoom] = fields(v, ["offset", "target", "rotation", "zoom"], "Camera2D");
      const camera = next();
      point(offset, camera.offset);
      point(target, camera.target);
      return Object.assign(camera, { rotation: integer(rotation), zoom: integer(zoom) / 100 });
    },
  };

  const special = {
    DrawTriangle: (v1, v2, v3, c) => {   // raylib only shows counter-clockwise triangles
      const clockwise = (v2.x - v1.x) * (v3.y - v1.y) - (v2.y - v1.y) * (v3.x - v1.x) > 0;
      rl.DrawTriangle(v1, clockwise ? v3 : v2, clockwise ? v2 : v3, c);
    },
    DrawTextCentered: (s, x, y, size, c) => rl.DrawText(s, x - Math.trunc(rl.MeasureText(s, size) / 2), y, size, c),
  };

  function run([name, ...args]) {
    const kinds = rules[name];
    if (kinds === undefined) throw new Error(`there is no rule for ${name}`);
    if (kinds.length !== args.length) throw new Error(`${name} takes ${kinds.length} arguments, given ${args.length}`);
    const used = { p: 0, r: 0, m: 0 };
    const given = args.map((a, i) => convert[kinds[i]](a, () => pool[kinds[i]][used[kinds[i]]++]));
    (special[name] ?? rl[name])(...given);
  }

  let open = false;
  const stage = new Stage(), still = matchMedia("(prefers-reduced-motion: reduce)");
  const rgba = (v) => { color(v); const c = typeof v === "string" ? colors[v.toUpperCase()] : v; return [c[0], c[1], c[2], c[3] ?? 255]; };
  return {
    /** The commands of Sound and Effects: starts the effects, and gives back the sounds. */
    start(cmds) {
      return cmds.filter(([name, ...args]) => {
        const kinds = effects[name];
        if (kinds === undefined) return true;
        if (kinds.length !== args.length) throw new Error(`<<"${name}">>: takes ${kinds.length} arguments, given ${args.length}`);
        const given = args.map((a, i) => (kinds[i] === "c" ? rgba(a) : kinds[i] === "p" ? a.map(integer) : integer(a)));
        if (!(still.matches && name !== "Burst")) stage.add([name, ...given], performance.now());
        return false;
      });
    },
    calm: () => stage.clear(),
    /** Would the same frame look different a moment later? */
    get moving() { return stage.moving; },
    size(w, h, title) {
      if (open) rl.SetWindowSize(w, h);
      else rl.InitWindow(w, h, title);
      open = true;
      stage.size = [w, h];
      canvas.style.aspectRatio = `${w} / ${h}`;
    },
    paint(frame) {
      const now = performance.now(), [dx, dy] = stage.offset(now), scale = canvas.clientWidth / canvas.width;
      canvas.style.transform = dx || dy ? `translate(${dx * scale}px, ${dy * scale}px)` : "";
      rl.BeginDrawing();
      try {
        for (const cmd of stage.resolve(frame, now)) {
          try { run(cmd); } catch (e) { throw new Error(`<<"${cmd[0]}">>: ${e.message}`); }
        }
      } finally {
        rl.EndDrawing();
      }
    },
  };
}

// --- sound: the same fading square-ish tones as rules.py, by the browser's synthesizer

const decode = (base64) => Uint8Array.from(atob(base64), (c) => c.charCodeAt(0));

let audio;
export const unlockSound = () => { audio ??= new (window.AudioContext ?? window.webkitAudioContext)(); audio.resume(); };

const sounds = new Map();
async function playFile(file, assets) {
  if (!(file in assets)) throw new Error(`no such file: ${file}`);
  if (!sounds.has(file)) sounds.set(file, audio.decodeAudioData(decode(assets[file]).buffer));
  const source = audio.createBufferSource();
  source.buffer = await sounds.get(file);
  source.connect(audio.destination);
  source.start();
}

export function playSounds(cmds, assets = {}) {
  if (audio?.state !== "running") return;
  for (const [name, hz, ms] of cmds) {
    if (name === "PlaySound") { playFile(hz, assets); continue; }
    if (name !== "PlayTone") throw new Error(`there is no rule for ${name}`);
    const osc = audio.createOscillator(), gain = audio.createGain(), t = audio.currentTime;
    osc.type = "square";
    osc.frequency.value = hz;
    gain.gain.setValueAtTime(0.06, t);
    gain.gain.linearRampToValueAtTime(0, t + ms / 1000);
    osc.connect(gain).connect(audio.destination);
    osc.start(t);
    osc.stop(t + ms / 1000);
  }
}
