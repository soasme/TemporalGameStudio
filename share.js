// A game in a link: the spec, what to check, the constants to play with, and perhaps a play of it.

const through = (stream, bytes) => new Response(new Blob([bytes]).stream().pipeThrough(stream)).arrayBuffer();

/** What comes after the # for [spec, cfg, constants to play with], and the states of a play if there is one. */
export async function pack(parts) {
  const packed = new Uint8Array(await through(new CompressionStream("deflate-raw"), new TextEncoder().encode(JSON.stringify(parts))));
  let s = "";
  for (const b of packed) s += String.fromCharCode(b);
  return btoa(s).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");
}

/** [spec, cfg, constants to play with, states or null]; throws if the link is damaged. */
export async function unpack(hash) {
  const packed = Uint8Array.from(atob(hash.replace(/^#/, "").replace(/-/g, "+").replace(/_/g, "/")), (c) => c.charCodeAt(0));
  const [a, b, c = "", states] = JSON.parse(new TextDecoder().decode(await through(new DecompressionStream("deflate-raw"), packed)));
  const fine = Array.isArray(states) && states.length && states.every((s) => s && typeof s === "object" && !Array.isArray(s));
  return [String(a), String(b), String(c), fine ? states : null];
}

/** The end of a play, as much of it as a link can carry. */
export async function packPlay(parts, states, most = 6000) {
  for (let n = states.length; ; n >>= 1) {
    const s = await pack([...parts, states.slice(-n)]);
    if (s.length <= most || n < 2) return s;
  }
}

/** Hand a link over: to the phone's own sheet, or to the clipboard. What to tell, or "" if it was called off. */
export async function handOver(url, title) {
  try {
    if (matchMedia("(pointer: coarse)").matches && navigator.share) { await navigator.share({ title, url }); return ""; }
    await navigator.clipboard.writeText(url);
    return "Link copied";
  } catch (e) {
    if (e.name === "AbortError") return "";
    prompt("Copy this link:", url);
    return "";
  }
}

/** A .cfg file, as spec.js wants it. */
export function readConfig(text) {
  const parts = { constants: "", invariants: "", init: "", next: "", view: "", constraint: "" };
  let at = null;
  for (const word of text.replace(/\\\*[^\n]*/g, "").split(/(\s+)/)) {
    const section = /^(CONSTANT|INVARIANT|INIT|NEXT|VIEW|CONSTRAINT)S?$/.exec(word)?.[1];
    if (section) at = { CONSTANT: "constants", INVARIANT: "invariants" }[section] ?? section.toLowerCase();
    else if (/^(SPECIFICATION|PROPERT(Y|IES)|ACTION_CONSTRAINTS?|SYMMETRY|ALIAS|CHECK_DEADLOCK|POSTCONDITION)$/.test(word)) at = null;
    else if (at) parts[at] += word;
  }
  const words = (s) => s.split(/\s+/).filter(Boolean);
  return { constants: parts.constants, invariants: words(parts.invariants),
    init: words(parts.init)[0] ?? "Init", next: words(parts.next)[0] ?? "Next", view: words(parts.view)[0] ?? "", constraints: words(parts.constraint) };
}

/** The model to play: the one to check, but with the constants for playing, if there are any. */
export function toPlay(cfg, big) {
  const small = readConfig(cfg);
  if (!big.trim()) return small;
  const large = readConfig(big);
  return { ...large, invariants: large.invariants.length ? large.invariants : small.invariants, view: large.view || small.view };
}
