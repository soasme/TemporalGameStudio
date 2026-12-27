// The page that `tstudio build --html` makes: one game and nothing else.

import { makeScreen, playSounds, unlockSound } from "./draw.js";
import { explain } from "./errors.js";
import { Input, Spec, tell } from "./runtime.js";

const $ = (id) => document.getElementById(id);
const info = JSON.parse($("game").textContent);
const canvas = $("canvas");
const bytes = (id) => Uint8Array.from(atob($(id).textContent.trim()), (c) => c.charCodeAt(0));

const stop = (e) => { playing = false; tell($("note"), e.message.startsWith("<<") ? explain(e.message, null, info.files)[0] : e.message); };
let playing = false, busy = false, owed = 0, last = 0;
const input = new Input(canvas, info.keyNames, {
  drag: info.pointer, pad: info.touch.map((k) => [k]), onKey: (k) => k === "space" && !playing && begin() });

function begin() {
  if ($("start").disabled || $("start").hidden) return false;
  unlockSound();
  $("start").hidden = true;
  input.taps.clear();
  return (playing = true);
}
$("start").onclick = begin;

try {
  const worker = URL.createObjectURL(new Blob([$("worker").textContent], { type: "text/javascript" }));
  const spec = new Spec(worker, bytes("manyan"));
  const { width, height, title, fps, tps = fps } = info.window;
  const screen = await makeScreen(canvas, { ...info.screen, wasm: bytes("raylib"), assets: info.assets });
  document.body.style.setProperty("--shape", width / height);
  screen.size(width, height, title);
  const game = { name: info.name, files: info.files, model: info.model };
  let frame = (await spec.ask("load", { game })).frame;
  screen.paint(frame);
  $("start").textContent = "Play";
  $("start").disabled = false;

  const tick = async () => {
    busy = true;
    try {
      const v = await spec.ask("tick", input.take());
      if (!v.still) {
        frame = v.frame;
        playSounds(screen.start(v.sound), info.assets);
        screen.paint(frame);
        if (v.violated.length) throw new Error(`Violated: ${v.violated.join(", ")}\n${v.text}`);
      }
    } catch (e) {
      stop(e);
    }
    busy = false;
  };
  const loop = (now) => {
    requestAnimationFrame(loop);
    owed = Math.min(owed + Math.min((now - last) / 1000, 0.1) * tps, 2);
    last = now;
    if (screen.moving && $("note").hidden) try { screen.paint(frame); } catch (e) { stop(e); }
    if (playing && !busy && owed >= 0.98) { owed = Math.max(owed - 1, 0); tick(); }
  };
  requestAnimationFrame(loop);
} catch (e) {
  $("start").hidden = true;
  stop(e);
}
