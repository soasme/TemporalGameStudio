// rules.py for the browser: commands from the spec become calls of raylib,
// compiled to WebAssembly. The table of rules comes with the game.

import raylib_run from "./vendor/raylib/raylib.js";

/** `rules` and `colors` are studio/rules.py's; `assets` holds pictures and sounds by name, in base64. */
export async function makeScreen(canvas, { rules, colors, wasm, assets = {} }) {
  const test = document.createElement("canvas");
  if (!test.getContext("webgl2") && !test.getContext("webgl"))
    throw new Error("This browser has WebGL turned off, and the games need it to draw. Turn on hardware acceleration in its settings, or try another browser.");
  const rl = await raylib_run(canvas, null, null, wasm);
  rl.SetTraceLogLevel(4);

  const made = new Map();
  const color = (v) => {
    const c = typeof v === "string" ? colors[v.toUpperCase()] : v;
    const ok = Array.isArray(c) && (c.length === 3 || c.length === 4) && c.every((x) => Number.isInteger(x) && x >= 0 && x <= 255);
    if (!ok) throw new Error(`${JSON.stringify(v)} is not a colour`);
    const key = c.join();
    if (!made.has(key)) made.set(key, new rl.Color({ r: c[0], g: c[1], b: c[2], a: c[3] ?? 255 }));
    return made.get(key);
  };
  const integer = (v) => {
    if (!Number.isInteger(v)) throw new Error(`expected an integer, got ${JSON.stringify(v)}`);
    return v;
  };
  // Structs are reused, as each one is allocated in raylib's memory.
  const points = [0, 1, 2].map(() => new rl.Vector2()), rect = new rl.Rectangle(), camera = new rl.Camera2D();
  const set = (struct, values) => Object.assign(struct, values);
  const point = (v, i = 0) => {
    if (!Array.isArray(v) || v.length !== 2) throw new Error("expected a point <<x, y>>");
    return set(points[i], { x: integer(v[0]), y: integer(v[1]) });
  };
  const convert = { i: integer, c: color, p: point, s: (v) => (typeof v === "string" ? v : JSON.stringify(v)) };

  const textures = new Map();
  const special = {
    DrawRectangleRounded: (x, y, w, h, percent, c) =>
      rl.DrawRectangleRounded(set(rect, { x, y, width: w, height: h }), percent / 100, 8, color(c)),
    DrawRing: (x, y, inner, outer, c) => rl.DrawRing(point([x, y]), inner, outer, 0, 360, 48, color(c)),
    DrawTriangle: (p, q, r, c) => {
      if ((q[0] - p[0]) * (r[1] - p[1]) - (q[1] - p[1]) * (r[0] - p[0]) > 0) [q, r] = [r, q];
      rl.DrawTriangle(point(p, 0), point(q, 1), point(r, 2), color(c));
    },
    DrawTextCentered: (s, x, y, size, c) => {
      s = convert.s(s);
      rl.DrawText(s, x - Math.trunc(rl.MeasureText(s, size) / 2), y, size, color(c));
    },
    BeginMode2D: (x, y, percent) => {
      camera.target.x = x;
      camera.target.y = y;
      camera.zoom = percent / 100;
      rl.BeginMode2D(camera);
    },
    DrawTexture: (file, x, y, percent) => {
      if (!textures.has(file)) {
        if (!(file in assets)) throw new Error(`no such file: ${file}`);
        const path = `/${textures.size}.${file.split(".").pop()}`;
        rl.mod.FS.writeFile(path, decode(assets[file]));
        // Not rl.LoadTexture, which looks for it on the web, nor rl.Texture2D, which writes to wrong addresses.
        const texture = { _address: rl.mod._malloc(20) };
        rl.mod.cwrap("LoadTexture", "void", ["pointer", "string"])(texture._address, path);
        if (!rl.mod.getValue(texture._address, "i32")) throw new Error(`${file} is not a picture that raylib can load`);
        textures.set(file, texture);
      }
      rl.DrawTextureEx(textures.get(file), point([x, y]), 0, percent / 100, color([255, 255, 255, 255]));
    },
  };

  function run([name, ...args]) {
    if (special[name]) return special[name](...args);
    const spec = rules[name];
    if (spec === undefined) throw new Error(`there is no rule for ${name}`);
    if (spec.length !== args.length) throw new Error(`${name} takes ${spec.length} arguments, given ${args.length}`);
    let p = 0;
    rl[name](...args.map((a, i) => (spec[i] === "p" ? point(a, p++) : convert[spec[i]](a))));
  }

  let open = false;
  return {
    size(w, h, title) {
      if (open) rl.SetWindowSize(w, h);
      else rl.InitWindow(w, h, title);
      open = true;
      canvas.style.aspectRatio = `${w} / ${h}`;
    },
    paint(frame) {
      rl.BeginDrawing();
      try {
        for (const cmd of frame) run(cmd);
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
