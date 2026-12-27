// Drawing in space, as src/raylib.c does it: solids as shaded triangles, so that their sides can be told apart.

const add = (a, b, k = 1) => [a[0] + b[0] * k, a[1] + b[1] * k, a[2] + b[2] * k];
const cross = (a, b) => [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]];
const corner = ([x, y, z], w, h, l, i) => [x + (i & 1 ? w : -w) / 2, y + (i & 2 ? h : -h) / 2, z + (i & 4 ? l : -l) / 2];
const FACES = [[4, 5, 7, 6], [1, 0, 2, 3], [5, 1, 3, 7], [0, 4, 6, 2], [6, 7, 3, 2], [0, 1, 5, 4]];
const around = ([x, y, z], r, up, i, n) => { const t = 2 * Math.PI * i / n; return [x + r * Math.sin(t), y + up, z + r * Math.cos(t)]; };

/** The commands of space. `rl` is raylib, `texture` and `file` load what the game has. */
export function makeSolids(rl, texture, bytes) {
  const { mod } = rl, room = mod._malloc(80), eye = mod._malloc(44);   // three points and a colour; a camera
  const LINE = "DrawLine3D", TRIANGLE = "DrawTriangle3D";
  const native = (name, n) => mod.cwrap(name, "void", Array(n).fill("pointer"));
  const triangle = native(TRIANGLE, 4), line = native(LINE, 3);
  const billboard = mod.cwrap("DrawBillboard", "void", ["pointer", "pointer", "pointer", "number", "pointer"]);
  const put = (at, v) => v.forEach((x, i) => mod.setValue(at + 4 * i, x, "float"));
  const paint = (at, c) => c.forEach((x, i) => mod.setValue(at + i, x, "i8"));
  let turns = [];
  const placed = (v) => { const [x, y, z, at] = turns.at(-1); return add(add(add(at, x, v[0]), y, v[1]), z, v[2]); };
  const face = (a, b, c, k) => {
    [a, b, c] = [placed(a), placed(b), placed(c)];
    const n = cross(add(b, a, -1), add(c, a, -1)), size = Math.hypot(...n);
    if (!size) return;
    const light = 0.72 + 0.28 * (n[0] * 0.35 + n[1] * 0.80 + n[2] * 0.49) / size;
    put(room, a); put(room + 12, b); put(room + 24, c);
    paint(room + 36, [k[0] * light, k[1] * light, k[2] * light, k[3]].map(Math.trunc));
    triangle(room, room + 12, room + 24, room + 36);
  };
  const side = (a, b, c, d, k) => { face(a, b, c, k); face(a, c, d, k); };
  const edge = (a, b, k) => { put(room, placed(a)); put(room + 12, placed(b)); paint(room + 36, k); line(room, room + 12, room + 36); };
  const cube = (p, w, h, l, k) => { for (const f of FACES) side(...f.map((i) => corner(p, w, h, l, i)), k); };
  const wires = (p, w, h, l, k) => {
    for (let i = 0; i < 8; i++) for (const b of [1, 2, 4]) if (!(i & b)) edge(corner(p, w, h, l, i), corner(p, w, h, l, i | b), k);
  };
  const camera = ([position, target, up, fovy, projection]) => {
    put(eye, position); put(eye + 12, target); put(eye + 24, up);
    mod.setValue(eye + 36, fovy, "float");
    mod.setValue(eye + 40, projection, "i32");
    return eye;
  };
  const models = new Map();
  const model = (name) => {
    if (!models.has(name)) {
      const path = `/model${models.size}.${name.split(".").pop()}`, at = mod._malloc(256);
      mod.FS.writeFile(path, bytes(name));
      mod.cwrap("LoadModel", "void", ["pointer", "string"])(at, path);
      if (!mod.getValue(at + 64, "i32")) throw new Error(`${name} is not a model that raylib can load`);   // how many meshes it has
      models.set(name, at);
    }
    return models.get(name);
  };
  let open = false;
  const commands = {
    BeginMode3D(c) { turns = [[[1, 0, 0], [0, 1, 0], [0, 0, 1], [0, 0, 0]]]; open = true; native("BeginMode3D", 1)(camera(c)); },
    EndMode3D() { open = false; rl.EndMode3D(); },
    BeginTurn3D(at, axis, degrees) {
      if (turns.length === 16) return;
      const size = Math.hypot(...axis), [x, y, z] = size ? axis.map((v) => v / size) : [0, 1, 0];
      const t = degrees * Math.PI / 180, s = Math.sin(t), c = Math.cos(t), d = 1 - c;
      const r = [[c + x * x * d, y * x * d + z * s, z * x * d - y * s], [x * y * d - z * s, c + y * y * d, z * y * d + x * s],
        [x * z * d + y * s, y * z * d - x * s, c + z * z * d]];
      const zero = placed([0, 0, 0]);
      turns.push([...r.map((v) => add(placed(v), zero, -1)), placed(add(add(add(at, r[0], -at[0]), r[1], -at[1]), r[2], -at[2]))]);
    },
    EndTurn3D() { if (turns.length > 1) turns.pop(); },
    DrawLine3D: edge,
    DrawTriangle3D(a, b, c, k) { face(a, b, c, k); face(a, c, b, k); },
    DrawPlane([x, y, z], [w, l], k) { side([x - w / 2, y, z + l / 2], [x + w / 2, y, z + l / 2], [x + w / 2, y, z - l / 2], [x - w / 2, y, z - l / 2], k); },
    DrawCube: cube,
    DrawCubeV: (p, size, k) => cube(p, ...size, k),
    DrawCubeWires: wires,
    DrawCubeWiresV: (p, size, k) => wires(p, ...size, k),
    DrawSphere(p, r, k) {
      for (let j = 0; j < 10; j++) {
        const u = Math.PI * j / 10, v = Math.PI * (j + 1) / 10, a = r * Math.sin(u), b = r * Math.sin(v), y = r * Math.cos(u), z = r * Math.cos(v);
        for (let i = 0; i < 16; i++) side(around(p, b, z, i, 16), around(p, b, z, i + 1, 16), around(p, a, y, i + 1, 16), around(p, a, y, i, 16), k);
      }
    },
    DrawCylinder(p, top, bottom, h, slices, k) {
      const n = Math.max(3, Math.min(64, slices));
      for (let i = 0; i < n; i++) {
        const a = around(p, bottom, 0, i, n), b = around(p, bottom, 0, i + 1, n), c = around(p, top, h, i + 1, n), d = around(p, top, h, i, n);
        side(a, b, c, d, k);
        face([p[0], p[1] + h, p[2]], d, c, k);
        face(p, b, a, k);
      }
    },
    DrawGrid(n, s) {
      const half = Math.trunc(n / 2), e = half * s;
      for (let i = -half; i <= half; i++) {
        const k = i ? [190, 190, 190, 255] : [127, 127, 127, 255];
        edge([i * s, 0, -e], [i * s, 0, e], k);
        edge([-e, 0, i * s], [e, 0, i * s], k);
      }
    },
    DrawBillboard(c, file, p, scale, k) {
      const t = texture(file)._address;
      put(room, placed(p)); paint(room + 36, k);
      billboard(camera(c), t, room, scale, room + 36);
    },
    DrawModel(name, p, scale, k) {
      const m = model(name);
      put(room, placed(p)); paint(room + 36, k);
      mod.cwrap("DrawModel", "void", ["pointer", "pointer", "number", "pointer"])(m, room, scale, room + 36);
    },
    DrawModelEx(name, p, axis, angle, scale, k) {
      const m = model(name);
      put(room, placed(p)); put(room + 12, axis); put(room + 24, scale); paint(room + 36, k);
      mod.cwrap("DrawModelEx", "void", ["pointer", "pointer", "pointer", "number", "pointer", "pointer"])(m, room, room + 12, angle, room + 24, room + 36);
    },
  };
  /** Leave space, where a mistake in the frame has left it open. */
  return { commands, close() { if (open) commands.EndMode3D(); } };
}
