// studio/effects.py for the browser: what is seen but is no part of the state.

const between = (a, b, t) => {
  if (Number.isInteger(a) && Number.isInteger(b)) return a + Math.round((b - a) * t);
  if (Array.isArray(a) && Array.isArray(b) && a.length === b.length) return b.map((y, i) => between(a[i], y, t));
  if (a && b && typeof a === "object" && typeof b === "object" && !Array.isArray(b) && Object.keys(a).join() === Object.keys(b).join())
    return Object.fromEntries(Object.entries(b).map(([k, y]) => [k, between(a[k], y, t)]));
  return b;
};
/** A command, on its way from a to b. Which part of a sheet it shows does not glide. */
const glided = (a, b, t) => {
  const c = between(a, b, t);
  if (b[0] === "DrawTextureRec" || b[0] === "DrawTexturePro") c[2] = b[2];
  if (b[0] === "DrawPixels") c[4] = b[4];
  return c;
};
/** Are two values the same? Most often they are one object, or differ soon. */
const same = (a, b) => {
  if (a === b) return true;
  if (!a || !b || typeof a !== "object" || typeof b !== "object" || Array.isArray(a) !== Array.isArray(b)) return false;
  const keys = Object.keys(a), others = Object.keys(b);
  return keys.length === others.length && keys.every((k, i) => k === others[i] && same(a[k], b[k]));
};
const some = () => Math.floor(Math.random() * 201) - 100;

export class Stage {
  constructor() {
    this.size = [0, 0];
    this.gliding = new Map();
    this.clear();
  }

  clear() { this.bursts = []; this.shakes = []; this.flashes = []; }

  /** Start a Burst, Shake or Flash, with its colour as [r, g, b, a]. */
  add([name, ...args], now) {
    if (name === "Shake") this.shakes.push([now, ...args]);
    else if (name === "Flash") this.flashes.push([now, ...args]);
    else {
      const [[x, y], count, c, speed, ms] = args, bits = [];
      while (bits.length < Math.min(count, 200)) {
        const dx = some(), dy = some();
        if (dx * dx + dy * dy <= 10000) bits.push([dx, dy]);
      }
      this.bursts.push([now, x, y, bits, c, speed, Math.max(ms, 1)]);
    }
  }

  offset(now) {
    let x = 0, y = 0;
    this.shakes = this.shakes.filter(([since, , ms]) => now - since < ms);
    for (const [since, pixels, ms] of this.shakes) {
      const left = 1 - (now - since) / Math.max(ms, 1);
      x += some() * pixels * left / 100;
      y += some() * pixels * left / 100;
    }
    return [x, y];
  }

  /** The plain commands of a frame, now. Then `moving` says whether the next moment would look different. */
  resolve(frame, now) {
    this.seen = new Set();
    this.moving = false;
    const out = this.plain(frame, now);
    for (const k of this.gliding.keys()) if (!this.seen.has(k)) this.gliding.delete(k);
    this.bursts = this.bursts.filter((b) => now - b[0] < b[6]);
    this.flashes = this.flashes.filter((f) => now - f[0] < f[2]);
    for (const [since, x, y, bits, c, speed, ms] of this.bursts) {
      const age = now - since, left = 1 - age / ms, far = speed * age / 1000 * (1 + left) / 2;
      const size = 2 + Math.round(4 * left), faded = [c[0], c[1], c[2], Math.round(c[3] * Math.min(1, 2 * left))], half = size >> 1;
      for (const [dx, dy] of bits)
        out.push(["DrawRectangle", x + Math.round(dx * far / 100) - half, y + Math.round(dy * far / 100) - half, size, size, faded]);
    }
    for (const [since, c, ms] of this.flashes)
      out.push(["DrawRectangle", 0, 0, ...this.size, [c[0], c[1], c[2], Math.round(c[3] * (1 - (now - since) / ms))]]);
    this.moving ||= this.bursts.length + this.flashes.length + this.shakes.length > 0;
    return out;
  }

  plain(frame, now) {
    const out = [];
    for (const cmd of frame) {
      if (cmd[0] === "Smooth") out.push(...this.glide(JSON.stringify(cmd[1]), cmd[2], this.plain(cmd[3], now), now));
      else if (cmd[0] === "Animation") {
        this.moving = true;
        if (cmd[2].length) out.push(...this.plain(cmd[2][Math.floor(now / Math.max(cmd[1], 1)) % cmd[2].length], now));
      } else out.push(cmd);
    }
    return out;
  }

  glide(key, ms, want, now) {
    this.seen.add(key);
    const g = this.gliding.get(key);
    if (!g || g.to.length !== want.length || g.to.some((c, i) => c[0] !== want[i][0])) {
      this.gliding.set(key, { from: want, to: want, since: now });
      return want;
    }
    const t = Math.min((now - g.since) / Math.max(ms, 1), 1), at = t === 1 ? g.to : g.to.map((to, i) => glided(g.from[i], to, t));
    if (!same(g.to, want)) { this.gliding.set(key, { from: at, to: want, since: now }); this.moving = true; }
    else if (t < 1) this.moving = true;
    return at;
  }
}
