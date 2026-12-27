// rules.py for the browser: commands from the spec become calls of raylib,
// compiled to WebAssembly. The table of rules comes with the game.

import raylib_run from "./vendor/raylib/raylib.js";
import { Stage } from "./effects.js";
import { makeSolids } from "./solids.js";
import { decode } from "./sound.js";

/** `rules` and `colors` are studio/rules.py's; `assets` holds pictures and sounds by name, in base64. */
export async function makeScreen(canvas, { rules, effects, colors, wasm, assets = {} }) {
  const test = document.createElement("canvas");
  if (!test.getContext("webgl2") && !test.getContext("webgl"))
    throw new Error("This browser has WebGL turned off, and the games need it to draw. Turn on hardware acceleration in its settings, or try another browser.");
  const rl = await raylib_run(canvas, null, null, wasm);
  rl.SetTraceLogLevel(4);

  const made = new Map();
  const named = new Map();   // the colours given by name, as most are
  const color = (v) => {
    const known = named.get(v);
    if (known) return known;
    const c = typeof v === "string" ? colors[v.toUpperCase()] : v;
    const ok = Array.isArray(c) && (c.length === 3 || c.length === 4) && c.every((x) => Number.isInteger(x) && x >= 0 && x <= 255);
    if (!ok) throw new Error(`${JSON.stringify(v)} is not a colour; use <<r, g, b>> or one of ${Object.keys(colors).join(", ").toLowerCase()}`);
    const key = c.join();
    if (!made.has(key)) made.set(key, new rl.Color({ r: c[0], g: c[1], b: c[2], a: c[3] ?? 255 }));
    if (typeof v === "string") named.set(v, made.get(key));
    return made.get(key);
  };
  const integer = (v) => {
    if (!Number.isInteger(v)) throw new Error(`expected an integer, got ${JSON.stringify(v)}`);
    return v;
  };
  const text = (v) => (typeof v === "string" ? v : Array.isArray(v) ? v.map(text).join(" ") : JSON.stringify(v));   // several things, one after the other
  // Structs are reused, as each one is allocated in raylib's memory.
  const pool = { p: [0, 1, 2].map(() => new rl.Vector2()), r: [0, 1].map(() => new rl.Rectangle()), m: [new rl.Camera2D()] };
  const fields = (v, names, kind) => {
    if (!v || typeof v !== "object" || !names.every((n) => n in v)) throw new Error(`expected a ${kind} with ${names.join(", ")}`);
    return names.map((n) => v[n]);
  };
  const point = (v, struct) => {
    if (!Array.isArray(v) || v.length !== 2) throw new Error("expected a point <<x, y>>");
    integer(v[0]); integer(v[1]);
    rl.mod.HEAPF32.set(v, struct._address >> 2);   // where struct.x and struct.y are
    return struct;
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
  const rows = (v) => {
    if (!Array.isArray(v) || v.some((row) => typeof row !== "string")) throw new Error("expected rows of dots, a sequence of strings");
    return v;
  };
  const letters = (v) => {
    const all = v && typeof v === "object" && ("#map" in v ? v["#map"] : !Array.isArray(v) && !("#set" in v) && Object.entries(v));
    if (!all || all.some(([k]) => typeof k !== "string" || [...k].length !== 1)) throw new Error("expected a colour for each letter, such as [r |-> RED]");
    return new Map(all.map(([k, c]) => [k, color(c)]));
  };
  // The letters of rules.py. `next` gives an unused struct of the kind.
  const convert = {
    i: integer, f: integer, "%": (v) => integer(v) / 100, c: color, s: text, t: texture, g: rows, k: letters,
    p: (v, next) => point(v, next()),
    r: (v, next) => {
      const struct = next();
      rl.mod.HEAPF32.set(fields(v, ["x", "y", "width", "height"], "Rectangle").map(integer), struct._address >> 2);
      return struct;
    },
    m: (v, next) => {
      const [offset, target, rotation, zoom] = fields(v, ["offset", "target", "rotation", "zoom"], "Camera2D");
      const camera = next();
      point(offset, camera.offset);
      point(target, camera.target);
      return Object.assign(camera, { rotation: integer(rotation), zoom: integer(zoom) / 100 });
    },
  };

  const vector = (v) => {
    if (!Array.isArray(v) || v.length !== 3) throw new Error("expected a point in space <<x, y, z>>");
    return v.map((x) => integer(x) / 100);
  };
  const name = (v) => v;
  const solids = makeSolids(rl, texture, (file) => {
    if (!(file in assets)) throw new Error(`no such file: ${file}`);
    return decode(assets[file]);
  });
  // The same letters, for the commands of space, which want plain numbers.
  const inSpace = {
    i: integer, f: integer, "%": convert["%"], t: name, o: name, v: vector,
    c: (v) => rgba(v),
    q: (v) => { if (!Array.isArray(v) || v.length !== 2) throw new Error("expected a point <<x, y>>"); return v.map((x) => integer(x) / 100); },
    M: (v) => {
      const [position, target, up, fovy, projection] = fields(v, ["position", "target", "up", "fovy", "projection"], "Camera3D");
      return [vector(position), vector(target), vector(up), integer(fovy) / (projection === 1 ? 100 : 1), integer(projection)];
    },
  };

  // The rectangles of one letter in rows of dots, [letter, x, y, width, height], as Screen.blocks of rules.py finds them.
  // The rows are new objects in each frame, but the same text.
  const found = new Map();
  const blocks = (rows, mirrored) => {
    const key = (mirrored ? "<" : ">") + rows.join("\n");
    let out = found.get(key);
    if (out) return out;
    out = [];
    let above = new Map();
    rows.forEach((row, j) => {
      const dots = [...row], n = dots.length, here = new Map();
      for (let i = 0, k; i < n; i = k) {
        for (k = i + 1; k < n && dots[k] === dots[i];) k++;
        const at = mirrored ? n - k : i, same = `${dots[i]} ${at} ${k - i}`;
        let block = above.get(same);
        if (block) block[4]++;
        else out.push(block = [dots[i], at, j, k - i, 1]);
        here.set(same, block);
      }
      above = here;
    });
    if (found.size >= 500) found.clear();
    found.set(key, out);
    return out;
  };

  const special = {
    DrawTriangle: (v1, v2, v3, c) => {   // raylib only shows counter-clockwise triangles
      const clockwise = (v2.x - v1.x) * (v3.y - v1.y) - (v2.y - v1.y) * (v3.x - v1.x) > 0;
      rl.DrawTriangle(v1, clockwise ? v3 : v2, clockwise ? v2 : v3, c);
    },
    DrawPixels: (rows, x, y, scale, colors) => {
      const size = Math.abs(scale);
      for (const [dot, i, j, w, h] of blocks(rows, scale < 0)) {
        const c = colors.get(dot);
        if (c) rl.mod._DrawRectangle(x + i * size, y + j * size, w * size, h * size, c._address);
      }
    },
    DrawTextCentered: (s, x, y, size, c) => rl.DrawText(s, x - Math.trunc(rl.MeasureText(s, size) / 2), y, size, c),
  };

  // What carries out a command, and how to convert each argument, worked out once. Most go straight to raylib's own
  // function, which takes numbers and the addresses of structs, past two layers of wrappers.
  const plans = new Map(), used = { p: 0, r: 0, m: 0 };
  const next = { p: () => pool.p[used.p++], r: () => pool.r[used.r++], m: () => pool.m[used.m++] };
  function plan(name) {
    const kinds = rules[name];
    if (kinds === undefined) throw new Error(`there is no rule for ${name}`);
    const space = name in solids.commands, table = space ? inSpace : convert;
    const native = !space && !special[name] && !kinds.includes("s") && rl.mod[`_${name}`];
    const p = { kinds, native: !!native, does: space ? solids.commands[name] : special[name] ?? (native || rl[name]), converters: [...kinds].map((k) => table[k]) };
    plans.set(name, p);
    return p;
  }

  function run(cmd) {
    const name = cmd[0], { kinds, native, does, converters } = plans.get(name) ?? plan(name), n = kinds.length;
    if (n !== cmd.length - 1) throw new Error(`${name} takes ${n} arguments, given ${cmd.length - 1}`);
    used.p = used.r = used.m = 0;
    const given = new Array(n);
    for (let i = 0; i < n; i++) {
      const v = converters[i](cmd[i + 1], next[kinds[i]]);
      given[i] = native && typeof v === "object" ? v._address : v;
    }
    does(...given);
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
        solids.close();
        rl.EndDrawing();
      }
    },
  };
}
