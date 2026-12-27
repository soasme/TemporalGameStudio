// web/spec.js in Node.js, which has no Worker of the browser's kind: `ask` as Spec in web/runtime.js does.
import { readFileSync } from "node:fs";

export const KEYS = [..."abcdefghijklmnopqrstuvwxyz0123456789", "left", "right", "up", "down", "space", "enter", "tab",
  "backspace", "shift", "ctrl", "alt", "mouse_left", "mouse_right", "mouse_middle"];

let ready;
export function worker() {
  return ready ??= (async () => {
    const waiting = new Map();
    let n = 0;
    globalThis.self = { location: { href: import.meta.url }, postMessage({ id, ok, error, place }) {
      const { resolve, reject } = waiting.get(id);
      waiting.delete(id);
      process.exitCode = undefined;   // which manyan sets as it stops
      error === undefined ? resolve(ok) : reject(Object.assign(new Error(error), { place }));
    } };
    await import("../../site/spec.js");
    const ask = (op, args = {}) => new Promise((resolve, reject) => {
      waiting.set(++n, { resolve, reject });
      self.onmessage({ data: structuredClone({ id: n, op, ...args }) });
    });
    await ask("begin", { wasm: readFileSync(new URL("../../site/vendor/manyan/manyan.wasm", import.meta.url)) });
    return ask;
  })();
}
