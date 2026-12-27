// The sounds and the music of a game, as the class Screen of studio/rules.py and src/raylib.c make them.

export const decode = (base64) => Uint8Array.from(atob(base64), (c) => c.charCodeAt(0));

let audio, master, muted = false;
export const unlockSound = () => {
  audio ??= new (window.AudioContext ?? window.webkitAudioContext)();
  if (!master) { master = audio.createGain(); master.gain.value = muted ? 0 : 1; master.connect(audio.destination); }
  audio.resume();
};
/** Turn all sound off, or on again. */
export function mute(off) {
  muted = off;
  if (master) master.gain.value = off ? 0 : 1;
}

export const RATE = 22050;
const WAVES = ["square", "sine", "triangle", "noise"];
const count = (ms) => (ms > 0 ? Math.trunc(RATE * ms / 1000) + 1 : 1);

/** `synthesize` of src/raylib.c, as numbers from -1 to 1. */
export function synthesize(out, offset, n, wave, from, to, rest) {
  let at = 0, noise = 1;
  for (let i = 0; i < n; i++) {
    const t = i / n;
    let x = Math.sin(2 * Math.PI * at);
    if (wave === "triangle") x = Math.asin(x) * 2 / Math.PI;
    else if (wave === "noise") {
      if (Math.trunc(at * 2) !== Math.trunc((at - (from + (to - from) * t) / RATE) * 2) || !i) noise = (Math.imul(noise, 1103515245) + 12345) >>> 0;
      x = (noise >>> 16 & 0x7fff) / 16383.5 - 1;
    } else if (wave === "square") x = Math.max(-1, Math.min(1, x * 3));
    const edge = i < 60 ? i / 60 : n - i < 60 ? (n - i) / 60 : 1;
    out[offset + i] = 5000 / 32768 * edge * (1 - (1 - rest) * t) * (from > 0 ? x : 0);
    at += (from + (to - from) * t) / RATE;
  }
}
function toneBuffer(wave, from, to, ms) {
  const n = count(ms), buffer = audio.createBuffer(1, n, RATE);
  synthesize(buffer.getChannelData(0), 0, n, wave, from, to, 0);
  return buffer;
}
function tuneBuffer(notes, ms, wave) {
  const each = count(ms), buffer = audio.createBuffer(1, each * notes.length, RATE);
  notes.forEach((hz, i) => synthesize(buffer.getChannelData(0), i * each, each, wave, hz, hz, 0.3));
  return buffer;
}

const made = new Map();   // buffers, or promises of them, by what they are of
const once = (key, make) => { if (!made.has(key)) made.set(key, make()); return made.get(key); };
const fileBuffer = (name, assets) => {
  if (!(name in assets)) throw new Error(`no such file: ${name}`);
  return once(name, () => audio.decodeAudioData(decode(assets[name]).buffer));
};
const settings = new Map();   // of each sound: volume, pitch and pan
const setting = (name) => { if (!settings.has(name)) settings.set(name, { volume: 1, pitch: 1, pan: 0.5 }); return settings.get(name); };

async function sound(buffer, { volume = 1, pitch = 1, pan = 0.5 } = {}) {
  const source = audio.createBufferSource(), gain = audio.createGain();
  source.buffer = await buffer;
  source.playbackRate.value = pitch;
  gain.gain.value = volume;
  let out = source.connect(gain);
  if (pan !== 0.5) { const p = audio.createStereoPanner(); p.pan.value = 1 - 2 * pan; out = out.connect(p); }   // raylib's 1 is the left
  out.connect(master);
  source.start();
}

const whole = (...xs) => { for (const x of xs) if (!Number.isInteger(x)) throw new Error(`expected an integer, got ${JSON.stringify(x)}`); };
const known = (wave) => { if (!WAVES.includes(wave)) throw new Error(`${JSON.stringify(wave)} is not a wave; use one of ${WAVES.map((w) => `"${w}"`).join(", ")}`); };
const SETTINGS = {
  SetSoundVolume: (name, volume) => { whole(volume); setting(name).volume = volume / 100; },
  SetSoundPitch: (name, pitch) => { whole(pitch); setting(name).pitch = pitch / 100; },
  SetSoundPan: (name, pan) => { whole(pan); setting(name).pan = pan / 100; },
};

export function playSounds(cmds, assets = {}) {
  const on = audio?.state === "running";
  for (const [name, ...args] of cmds) {
    if (name === "PlaySound") { if (on) sound(fileBuffer(args[0], assets), setting(args[0])); }
    else if (name in SETTINGS) SETTINGS[name](...args);
    else if (name === "PlayTone" || name === "PlayToneEx") {
      const [wave, from, to, ms, volume] = name === "PlayTone" ? ["square", args[0], args[0], args[1], 100] : args;
      known(wave);
      whole(from, to, ms, volume);
      if (on) sound(once(`${wave} ${from} ${to} ${ms}`, () => toneBuffer(wave, from, to, ms)), { volume: volume / 100 });
    } else throw new Error(`<<"${name}">>: there is no sound like this`);
  }
}

const heard = new Map();   // music -> {source, gain}
let score = null;
/** Hear this music, a frame of Music, until it is called with another. */
export function playMusic(cmds, assets = {}) {
  if (cmds === score && audio?.state === "running") return;
  score = cmds;
  const want = new Map(), make = new Map();
  for (const [name, ...args] of cmds) {
    if (name === "PlayMusicStream") { if (!want.has(args[0])) want.set(args[0], 1); make.set(args[0], () => fileBuffer(args[0], assets)); }
    else if (name === "SetMusicVolume") { whole(args[1]); want.set(args[0], args[1] / 100); }
    else if (name === "PlayTune") {
      const [notes, ms, wave, volume] = args, key = JSON.stringify([notes, ms, wave]);
      if (!Array.isArray(notes) || !notes.length) throw new Error(`<<"PlayTune">>: expected a sequence of frequencies`);
      known(wave);
      whole(...notes, ms, volume);
      want.set(key, volume / 100);
      make.set(key, () => once(key, () => tuneBuffer(notes, ms, wave)));
    } else throw new Error(`<<"${name}">>: there is no music like this`);
  }
  if (audio?.state !== "running") return;
  const now = audio.currentTime;
  for (const [key, volume] of want) {
    if (!heard.has(key) && make.has(key)) {
      const gain = audio.createGain(), p = { gain, volume };
      gain.gain.value = volume;
      gain.connect(master);
      heard.set(key, p);
      Promise.resolve(make.get(key)()).then((buffer) => {
        if (p.over) return;
        p.source = Object.assign(audio.createBufferSource(), { buffer, loop: true });
        p.source.connect(gain);
        p.source.start();
      });
    }
    const p = heard.get(key);
    if (p && p.volume !== volume) { p.gain.gain.cancelScheduledValues(now); p.gain.gain.setTargetAtTime(p.volume = volume, now, 0.15); }
  }
  for (const [key, p] of heard) if (!want.has(key)) {
    heard.delete(key);
    p.over = true;
    p.gain.gain.setTargetAtTime(0, now, 0.15);
    p.source?.stop(now + 1);
  }
}
