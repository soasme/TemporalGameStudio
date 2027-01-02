// The page that `tgstudio build --html` makes: one game and nothing else.

import { makeScreen } from "./draw.js";
import { explain } from "./errors.js";
import { Input, Kept, Spec, keysOf, tell } from "./runtime.js";
import { handOver, packPlay, toPlay, unpack } from "./share.js";
import { playMusic, playSounds, unlockSound } from "./sound.js";

const $ = (id) => document.getElementById(id);
const info = JSON.parse($("game").textContent);
const canvas = $("canvas");
const bytes = (id) => $(id) && Uint8Array.from(atob($(id).textContent.trim()), (c) => c.charCodeAt(0));
let parts = null, states = [];   // of a game that came in the link: see share.js

const stop = (e) => { playing = false; tell($("note"), e.message.startsWith("<<") ? explain(e.message, null, info.files)[0] : e.message); };
const NONE = [];
let playing = false, busy = false, owed = 0, last = 0;
if (!$("worker")) try {   // the page /play/ of the web site, whose game is in the link
  parts = (await unpack(location.hash)).slice(0, 3);
  const [source, cfg, big] = parts;
  Object.assign(info.files, { [`${info.name}.tla`]: source });
  info.model = toPlay(cfg, big);
  info.touch = keysOf(source, info.keyNames).map(([k]) => k);
  info.pointer = /MousePosition|"mouse_/.test(source);
} catch {
  parts = null;
}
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
  if (!$("worker") && !parts) throw new Error("There is no game in this link, or only a part of one. Ask for it again.");
  const worker = !$("worker") ? new URL("./spec.js", import.meta.url) : URL.createObjectURL(new Blob([$("worker").textContent], { type: "text/javascript" }));
  const spec = new Spec(worker, bytes("manyan"));
  const screen = await makeScreen(canvas, { ...info.screen, wasm: bytes("raylib"), assets: info.assets });
  const game = { name: info.name, files: info.files, model: info.model };
  const store = new Kept(info.name);
  let { frame, music, state, window: { width, height, title, fps, tps = fps } } = await spec.ask("load", { game, saved: store.saved });
  document.body.style.setProperty("--shape", width / height);
  screen.size(width, height, title);
  if (parts) {
    $("bar").hidden = false;
    document.title = $("name").textContent = title;
    $("rules").href = `../new/${location.hash}`;
    states = [state];
    $("back").onclick = async () => {
      playing = false;
      const button = $("back"), label = button.textContent;
      button.textContent = (await handOver(new URL(`../new/#${await packPlay(parts, states)}`, location.href).href, `What I did in ${title}`)) || label;
      setTimeout(() => (button.textContent = label), 2500);
      if ($("start").hidden && $("note").hidden) playing = true;
    };
  }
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
        music = v.music;
        store.note(v);
        if (parts) states = [...states.slice(-1999), v.state];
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
    try { playMusic(playing && !document.hidden ? music : NONE, info.assets); } catch (e) { stop(e); }
    if (screen.moving && $("note").hidden) try { screen.paint(frame); } catch (e) { stop(e); }
    if (playing && !busy && owed >= 0.98) { owed = Math.max(owed - 1, 0); tick(); }
  };
  requestAnimationFrame(loop);
  document.addEventListener("visibilitychange", () => document.hidden && playMusic(NONE));   // as no frames are drawn then
} catch (e) {
  $("start").hidden = true;
  stop(e);
}
