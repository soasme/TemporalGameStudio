// What the game pages of the web site and the page of `tgstudio build --html`
// share: talking to the spec's Worker, and the keyboard, pointer and touch.

export class Spec {
  /** `wasm` is manyan.wasm, where `url` is a script that holds all its modules; without it the Worker fetches it. */
  constructor(url, wasm) {
    this.worker = new Worker(url, { type: wasm ? "classic" : "module" });
    this.waiting = new Map();
    this.n = 0;
    this.worker.onmessage = ({ data: { id, ok, error, place } }) => {
      const { resolve, reject } = this.waiting.get(id);
      this.waiting.delete(id);
      error === undefined ? resolve(ok) : reject(Object.assign(new Error(error), { place }));
    };
    this.worker.onerror = (e) => {
      for (const { reject } of this.waiting.values()) reject(new Error(e.message || "the spec could not be loaded"));
      this.waiting.clear();
    };
    this.ask("begin", { wasm });
  }

  ask(op, args = {}) {
    return new Promise((resolve, reject) => {
      this.waiting.set(++this.n, { resolve, reject });
      this.worker.postMessage({ id: this.n, op, ...args });
    });
  }
}

const NAMES = { ArrowLeft: "left", ArrowRight: "right", ArrowUp: "up", ArrowDown: "down", Space: "space", Tab: "tab",
  Enter: "enter", Backspace: "backspace", ShiftLeft: "shift", ShiftRight: "shift", ControlLeft: "ctrl",
  ControlRight: "ctrl", AltLeft: "alt", AltRight: "alt" };
const DIRECTIONS = { left: "←", right: "→", up: "↑", down: "↓" };
const BUTTONS = ["mouse_left", "mouse_middle", "mouse_right"];

// A gamepad is a keyboard with fewer keys, as in studio/window.py.
const PAD = { 12: "up", 15: "right", 13: "down", 14: "left", 0: "space", 1: "x", 2: "z", 3: "c", 9: "enter" };

function gamepad() {
  const down = new Set();
  for (const g of navigator.getGamepads?.() ?? []) {
    if (!g?.connected) continue;
    for (const [b, k] of Object.entries(PAD)) if (g.buttons[b]?.pressed) down.add(k);
    const [x = 0, y = 0] = g.axes;
    for (const [k, on] of [["left", x < -0.5], ["right", x > 0.5], ["up", y < -0.5], ["down", y > 0.5]]) if (on) down.add(k);
  }
  return down;
}

/** What the player is doing, as the spec's KeysDown, KeysPressed and MousePosition see it.
    `pad` lists the touch buttons, [key, label], for the boxes #arrows and
    #actions; with `drag`, the game reads the pointer, so no swipes. */
export class Input {
  constructor(canvas, keyNames, { onKey = () => false, drag = false, pad = [] } = {}) {
    Object.assign(this, { keyNames, down: new Set(), taps: new Set(), mouse: [0, 0], stick: new Set() });
    const nameOf = (code) => NAMES[code] ?? /^(?:Key|Digit)(.)$/.exec(code)?.[1].toLowerCase();
    // Typing in the spec is not playing, and a focused button keeps the keys that press it.
    const elsewhere = (e) => e.metaKey || e.ctrlKey || e.code === "Tab" || e.target.closest?.("textarea") ||
      (["Enter", "Space"].includes(e.code) && e.target.closest?.("button, a, summary"));
    addEventListener("keydown", (e) => {
      const k = nameOf(e.code);
      if (!k || elsewhere(e)) return;
      if (["left", "right", "up", "down", "space"].includes(k)) e.preventDefault();
      if (!e.repeat && !onKey(k)) this.press(k);
    });
    addEventListener("keyup", (e) => this.release(nameOf(e.code)));
    addEventListener("blur", () => this.down.clear());

    const point = (e) => {
      const r = canvas.getBoundingClientRect();
      this.mouse = [Math.round((e.clientX - r.left) * canvas.width / r.width),
        Math.round((e.clientY - r.top) * canvas.height / r.height)];
    };
    canvas.addEventListener("pointermove", point);
    canvas.addEventListener("pointerdown", (e) => {
      point(e);
      this.press(BUTTONS[e.button] ?? "mouse_left");
      if (drag) canvas.setPointerCapture(e.pointerId);
    });
    for (const t of ["pointerup", "pointercancel"]) addEventListener(t, () => BUTTONS.forEach((b) => this.release(b)));
    canvas.addEventListener("contextmenu", (e) => e.preventDefault());

    this.pad(pad);
    if (!drag) this.gestures(canvas);
  }

  /** The buttons on a touch screen: arrows under the left thumb, the rest under the right. */
  pad(buttons) {
    this.touchKeys = buttons.map(([k]) => k);
    for (const [side, wanted] of [["arrows", true], ["actions", false]]) {
      const old = document.getElementById(side), box = old.cloneNode(false), at = new Map();   // a clone, to be rid of listeners
      old.replaceWith(box);
      const mine = buttons.filter(([k]) => k in DIRECTIONS === wanted);
      const both = mine.some(([k]) => k === "left" || k === "right") && mine.some(([k]) => k === "up" || k === "down");
      box.classList.toggle("cross", wanted && both);
      box.classList.toggle("column", wanted && !both && mine.some(([k]) => k === "up"));
      for (const [k, label] of mine) {
        const b = document.createElement("button");
        Object.assign(b, { type: "button", textContent: label ?? DIRECTIONS[k] ?? k });
        b.dataset.key = k;
        b.setAttribute("aria-label", k);
        b.addEventListener("keydown", (e) => {
          if (["Enter", "Space"].includes(e.code) && !e.repeat) { e.preventDefault(); this.press(k); }
        });
        b.addEventListener("keyup", () => this.release(k));
        box.append(b);
      }
      // A thumb may slide from one button to the next, so the box follows it, not the buttons.
      const move = (e, k) => {
        const before = at.get(e.pointerId);
        if (k === before) return;
        if (before) { this.release(before); box.querySelector(`[data-key="${before}"]`).classList.remove("on"); }
        at.set(e.pointerId, k);
        if (k) {
          this.press(k);
          box.querySelector(`[data-key="${k}"]`).classList.add("on");
          navigator.vibrate?.(8);
        }
      };
      const under = (e) => {
        const b = document.elementFromPoint(e.clientX, e.clientY)?.closest("[data-key]");
        return b && box.contains(b) ? b.dataset.key : undefined;
      };
      box.addEventListener("pointerdown", (e) => { e.preventDefault(); box.setPointerCapture(e.pointerId); move(e, under(e)); });
      box.addEventListener("pointermove", (e) => { if (at.has(e.pointerId)) move(e, under(e) ?? at.get(e.pointerId)); });
      for (const t of ["pointerup", "pointercancel"]) box.addEventListener(t, (e) => { move(e, undefined); at.delete(e.pointerId); });
      box.addEventListener("contextmenu", (e) => e.preventDefault());
    }
  }

  /** On the picture itself, a swipe is an arrow, held until the finger lifts or turns, and a tap is the first other button. */
  gestures(canvas) {
    const FAR = 26, touches = new Map();
    canvas.addEventListener("pointerdown", (e) => {
      if (e.pointerType !== "touch") return;
      canvas.setPointerCapture(e.pointerId);
      touches.set(e.pointerId, { x: e.clientX, y: e.clientY, key: null });
    });
    canvas.addEventListener("pointermove", (e) => {
      const t = touches.get(e.pointerId);
      if (!t) return;
      const keys = this.touchKeys;
      const dx = e.clientX - t.x, dy = e.clientY - t.y;
      if (Math.max(Math.abs(dx), Math.abs(dy)) < FAR) return;
      const across = dx < 0 ? "left" : "right", along = dy < 0 ? "up" : "down";
      const [first, second] = Math.abs(dx) > Math.abs(dy) ? [across, along] : [along, across];
      Object.assign(t, { x: e.clientX, y: e.clientY });
      const k = keys.includes(first) ? first : keys.includes(second) && Math.min(Math.abs(dx), Math.abs(dy)) > FAR / 2 ? second : null;
      if (!k) return;
      if (t.key) this.release(t.key);
      this.press(t.key = k);   // again for each further stretch, so a long swipe moves several times
    });
    for (const type of ["pointerup", "pointercancel"]) canvas.addEventListener(type, (e) => {
      const t = touches.get(e.pointerId);
      touches.delete(e.pointerId);
      if (t?.key) this.release(t.key);
      const action = this.touchKeys.find((k) => !(k in DIRECTIONS));
      if (t && !t.key && type === "pointerup" && action) this.taps.add(action);
    });
  }

  press(k) { if (!this.down.has(k)) this.taps.add(k); this.down.add(k); }
  release(k) { this.down.delete(k); }

  /** The input of one tick. What was tapped since the last one is told once. */
  take() {
    const stick = gamepad();
    for (const k of stick) if (!this.stick.has(k)) this.taps.add(k);
    this.stick = stick;
    const tapped = [...this.taps];
    this.taps.clear();
    return { keys: this.keyNames, held: [...new Set([...this.down, ...stick, ...tapped])], tapped, mouse: this.mouse };
  }
}

/** The touch buttons for a spec: each key that it names, words before letters. As keys_in of studio/files.py. */
function named(spec, name) {   // the letters of what is defined as this name: Keys == {"a", "d"}, or Way == [a |-> ..., d |-> ...]
  const text = new RegExp(`^${name} ==(.*(?:\\n[ \\]}].*)*)`, "m").exec(spec)?.[1] ?? "";
  return [...text.matchAll(/"([^"\n])"|(?:[[,]\s*)(\w)\s*\|->/g)].map((m) => m[1] ?? m[2]);
}
export function keysOf(spec, keyNames) {
  const used = new Set([...spec.matchAll(/"([^"\n]*)"/g)].map((m) => m[1]).filter((s) => s.length > 1));
  for (const m of spec.matchAll(/"([^"\n])"\s*\\in /g)) used.add(m[1]);
  for (const m of spec.matchAll(/=\s*"([^"\n])"/g)) used.add(m[1]);
  for (const m of spec.matchAll(/Keys(?:Down|Pressed)\(([^)]*)\)/g)) {
    for (const q of m[1].matchAll(/"([^"\n])"/g)) used.add(q[1]);
    for (const [name] of m[1].matchAll(/\w+/g)) for (const k of named(spec, name)) used.add(k);
  }
  for (const m of spec.matchAll(/(\w{2,})\s*\|->/g)) used.add(m[1]);
  if (spec.includes("Toward")) for (const k of ["left", "right", "up", "down"]) used.add(k);
  const keys = keyNames.filter((k) => used.has(k) && !k.startsWith("mouse"));
  return [...keys.filter((k) => k.length > 1), ...keys.filter((k) => k.length === 1)].map((k) => [k]);
}

/** Fill a note with a message, whose quoted line of the spec, if it has one, is set as code. */
export function tell(note, text) {
  const [message, ...code] = text.split("\n\n  ");
  note.replaceChildren(message);
  if (code.length) note.append(Object.assign(document.createElement("code"), { textContent: "  " + code.join("\n\n  ") }));
  note.hidden = !text;
}

/** What the browser keeps under a key. Before 0.3.0 keys began "tstudio:": such a key is read when the new one is missing, and copied to it. */
export function load(key) {
  try {
    const text = localStorage.getItem(key);
    if (text !== null) return text;
    const old = localStorage.getItem("tstudio:" + key.slice("tgstudio:".length));
    if (old !== null) localStorage.setItem(key, old);
    return old;
  } catch { return null; }
}

/** Forget what is kept under a key, and under its old name. */
export function forget(key) {
  try {
    localStorage.removeItem(key);
    localStorage.removeItem("tstudio:" + key.slice("tgstudio:".length));
  } catch { /* nothing was kept */ }
}

/** What a game kept in this browser, by the variables that its Kept names. */
export class Kept {
  constructor(name) { this.key = `tgstudio:${name}`; this.last = null; }
  get saved() {
    try { return JSON.parse(load(this.key)) ?? undefined; } catch { return undefined; }
  }
  /** Take note of a view of the game. */
  note({ kept }) {
    const text = kept && JSON.stringify(kept);
    if (!text || text === this.last) return;
    this.last = text;
    try { localStorage.setItem(this.key, text); } catch { /* there is no room, or no leave: it is a new game each time */ }
  }
}
