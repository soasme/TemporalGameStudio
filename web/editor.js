// Writing a spec on the page: a row of what phones have no keys for, lines that begin where the last one did,
// and the games that you wrote here, kept in the browser.

const SIGNS = [["\\E ", "\\E"], ["\\A ", "\\A"], [" \\in ", "\\in"], [" == ", "=="], [" /\\ ", "/\\"], [" \\/ ", "\\/"], ["'", "′"], [" = ", "="], [" # ", "#"], ["<<|>>", "<< >>"],
  ["{|}", "{ }"], ["[|]", "[ ]"], ["(|)", "( )"], [" |-> ", "|->"], [" \\cup ", "\\cup"], ["IF | THEN  ELSE ", "IF"], ["LET | IN  ", "LET"], ['"|"', "\" \""], ["\\* ", "\\*"], ["  ", "indent"]];

/** Put text where the cursor is, as typing does, so that it can be undone. A | says where the cursor goes. */
function insert(area, text) {
  const at = text.length > 1 ? text.indexOf("|") : -1, middle = at >= 0 && text !== " |-> ";
  const from = area.selectionStart, chosen = area.value.slice(from, area.selectionEnd);
  const whole = middle ? text.slice(0, at) + chosen + text.slice(at + 1) : text;
  if (!document.execCommand("insertText", false, whole)) area.setRangeText(whole, from, area.selectionEnd, "end");
  if (middle) area.setSelectionRange(from + at + chosen.length, from + at + chosen.length);
}

/** The row of signs, for a screen without a keyboard. */
export function signs(area) {
  const row = document.createElement("div");
  row.className = "signs";
  row.setAttribute("role", "toolbar");
  row.setAttribute("aria-label", "Signs of TLA+");
  for (const [text, label] of SIGNS) {
    const b = document.createElement("button");
    b.type = "button";
    b.textContent = label;
    b.onclick = () => { if (document.activeElement !== area) area.focus({ preventScroll: true }); insert(area, text); };
    b.onpointerdown = (e) => e.preventDefault();   // or the keyboard would go away
    row.append(b);
  }
  area.before(row);
}

/** A new line begins where the last one did. */
export function indents(area) {
  area.addEventListener("beforeinput", (e) => {
    if (e.inputType !== "insertLineBreak" || e.isComposing) return;
    const line = area.value.slice(area.value.lastIndexOf("\n", area.selectionStart - 1) + 1, area.selectionStart);
    const space = /^ */.exec(line)[0];
    if (!space) return;
    e.preventDefault();
    insert(area, "\n" + space);
  });
}

import { load } from "./runtime.js";

const KEY = "tgstudio:games", MOST = 12;

/** The games that were written here, the last one first: [{id, when, parts}]. */
export class Mine {
  constructor() { this.id = null; }
  get all() {
    try { return (JSON.parse(load(KEY)) ?? []).filter((g) => g.id && Array.isArray(g.parts)); } catch { return []; }
  }
  /** Keep what is being written. */
  keep(parts) {
    this.id ??= Date.now().toString(36);
    const all = [{ id: this.id, when: Date.now(), parts }, ...this.all.filter((g) => g.id !== this.id)].slice(0, MOST);
    try { localStorage.setItem(KEY, JSON.stringify(all)); return true; } catch { return false; }
  }
  /** Go on with one of them. */
  open(id) {
    const game = this.all.find((g) => g.id === id);
    this.id = game?.id ?? null;
    return game?.parts;
  }
}

/** What a game is called in a list. */
export const called = ({ when, parts: [source] }) => `${/\btitle\s*\|->\s*"([^"]+)"/.exec(source)?.[1] ?? "A game"}, ${new Date(when).toLocaleString([], { month: "short", day: "numeric", hour: "2-digit", minute: "2-digit" })}`;
