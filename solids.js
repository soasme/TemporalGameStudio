// Drawing in space, as src/raylib.c does it: solids as shaded triangles, so that their sides can be told apart.

const add = (a, b, k = 1) => [a[0] + b[0] * k, a[1] + b[1] * k, a[2] + b[2] * k];
const corner = ([x, y, z], w, h, l, i) => [x + (i & 1 ? w : -w) / 2, y + (i & 2 ? h : -h) / 2, z + (i & 4 ? l : -l) / 2];
const FACES = [[4, 5, 7, 6], [1, 0, 2, 3], [5, 1, 3, 7], [0, 4, 6, 2], [6, 7, 3, 2], [0, 1, 5, 4]];
const around = ([x, y, z], r, up, i, n) => { const t = 2 * Math.PI * i / n; return [x + r * Math.sin(t), y + up, z + r * Math.cos(t)]; };

/** The commands of space. `rl` is raylib, `texture` and `file` load what the game has. */
export function makeSolids(rl, texture, bytes) {
  const { mod } = rl, room = mod._malloc(80), eye = mod._malloc(44);   // three points and a colour; a camera
  const native = (name, n) => mod.cwrap(name, "void", Array(n).fill("pointer"));
  const billboard = mod.cwrap("DrawBillboard", "void", ["pointer", "pointer", "pointer", "number", "pointer"]);
  const put = (at, v) => v.forEach((x, i) => (mod.HEAPF32[(at >> 2) + i] = x));
  const paint = (at, c) => c.forEach((x, i) => (mod.HEAPU8[at + i] = x));
  let turns = [];
  const placed = (v) => { const [x, y, z, at] = turns.at(-1); return add(add(add(at, x, v[0]), y, v[1]), z, v[2]); };
  // The corners of what is being drawn, where the turns put them. A game draws thousands of triangles in each frame, so
  // from here on there are plain numbers in one place, and no arrays that have to be thrown away.
  const P = new Float64Array(24);
  const corners = (i, x, y, z) => {
    const [a, b, c, at] = turns[turns.length - 1];
    P[i] = at[0] + a[0] * x + b[0] * y + c[0] * z;
    P[i + 1] = at[1] + a[1] * x + b[1] * y + c[1] * z;
    P[i + 2] = at[2] + a[2] * x + b[2] * y + c[2] * z;
  };
  /** The triangle of three corners, by where they are in P. */
  const shaded = (a, b, c, k) => {
    const ax = P[a], ay = P[a + 1], az = P[a + 2], bx = P[b], by = P[b + 1], bz = P[b + 2], cx = P[c], cy = P[c + 1], cz = P[c + 2];
    const ux = bx - ax, uy = by - ay, uz = bz - az, vx = cx - ax, vy = cy - ay, vz = cz - az;
    const nx = uy * vz - uz * vy, ny = uz * vx - ux * vz, nz = ux * vy - uy * vx, size = Math.sqrt(nx * nx + ny * ny + nz * nz);
    if (!size) return;
    const light = 0.72 + 0.28 * (nx * 0.35 + ny * 0.80 + nz * 0.49) / size, F = mod.HEAPF32, C = mod.HEAPU8, f = room >> 2;
    F[f] = ax; F[f + 1] = ay; F[f + 2] = az; F[f + 3] = bx; F[f + 4] = by; F[f + 5] = bz; F[f + 6] = cx; F[f + 7] = cy; F[f + 8] = cz;
    C[room + 36] = k[0] * light; C[room + 37] = k[1] * light; C[room + 38] = k[2] * light; C[room + 39] = k[3];
    mod._DrawTriangle3D(room, room + 12, room + 24, room + 36);
  };
  const face = (a, b, c, k) => { corners(0, ...a); corners(3, ...b); corners(6, ...c); shaded(0, 3, 6, k); };
  const quad = (k) => { shaded(0, 3, 6, k); shaded(0, 6, 9, k); };
  const side = (a, b, c, d, k) => { corners(0, ...a); corners(3, ...b); corners(6, ...c); corners(9, ...d); quad(k); };
  const edge = (a, b, k) => { put(room, placed(a)); put(room + 12, placed(b)); paint(room + 36, k); mod._DrawLine3D(room, room + 12, room + 36); };
  const cube = ([x, y, z], w, h, l, k) => {
    for (let i = 0; i < 8; i++) corners(3 * i, x + (i & 1 ? w : -w) / 2, y + (i & 2 ? h : -h) / 2, z + (i & 4 ? l : -l) / 2);
    for (const [a, b, c, d] of FACES) { shaded(3 * a, 3 * b, 3 * c, k); shaded(3 * a, 3 * c, 3 * d, k); }
  };
  const SIXTEENTHS = Array.from({ length: 17 }, (_, i) => [Math.sin(2 * Math.PI * i / 16), Math.cos(2 * Math.PI * i / 16)]);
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
        for (let i = 0; i < 16; i++) {
          const [s, c] = SIXTEENTHS[i], [s2, c2] = SIXTEENTHS[i + 1];
          corners(0, p[0] + b * s, p[1] + z, p[2] + b * c);
          corners(3, p[0] + b * s2, p[1] + z, p[2] + b * c2);
          corners(6, p[0] + a * s2, p[1] + y, p[2] + a * c2);
          corners(9, p[0] + a * s, p[1] + y, p[2] + a * c);
          quad(k);
        }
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
