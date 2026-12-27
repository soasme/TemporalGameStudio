// The numbers of a game that can be turned while it is played: studio/tune.py for the browser.
// tests/shared.json holds both to the same answers.

/** [{name, value, at, end, about}] of a module: `Speed == 4` on a line of its own, and the tps of Window. */
export function numbersOf(text) {
  const out = [];
  for (const m of text.matchAll(/^([A-Za-z]\w*)([ \t]*==[ \t]*)(-?\d+)[ \t]*(?:\\\*[ \t]*(.*?)[ \t]*)?$/gm)) {
    const at = m.index + m[1].length + m[2].length;
    out.push({ name: m[1], value: +m[3], at, end: at + m[3].length, about: m[4] ?? "" });
  }
  const m = /^Window\s*==[^=]*?\btps\s*\|->\s*(\d+)/m.exec(text);
  if (m) out.push({ name: "tps", value: +m[1], at: m.index + m[0].length - m[1].length, end: m.index + m[0].length, about: "ticks in a second" });
  return out;
}

/** The same, of the constants of a .cfg file. */
export function numbersOfConfig(text) {
  const out = [];
  let inside = false;
  for (const m of text.matchAll(/\\\*[^\n]*|\b(\w+)([ \t]*=[ \t]*)(-?\d+)\b|\b[A-Z_]{4,}\b/g)) {
    if (m[1] === undefined) { if (m[0][0] !== "\\") inside = /^CONSTANTS?$/.test(m[0]) || (inside && !/^(INIT|NEXT|VIEW|INVARIANTS?|CONSTRAINTS?|SPECIFICATION|PROPERT(Y|IES)|SYMMETRY|ALIAS|CHECK_DEADLOCK|POSTCONDITION|ACTION_CONSTRAINTS?)$/.test(m[0])); continue; }
    const at = m.index + m[1].length + m[2].length;
    if (inside) out.push({ name: m[1], value: +m[3], at, end: at + m[3].length, about: "" });
  }
  return out;
}

/** How far a number can sensibly be turned: [least, most]. */
export const rangeOf = (n) => (n < 0 ? [Math.min(3 * n, n - 5), 0] : [0, Math.max(3 * n, n + 5)]);

export const turned = (text, { at, end }, value) => text.slice(0, at) + value + text.slice(end);
