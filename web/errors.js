// studio/errors.py for the browser: say what is wrong with a spec, and show where.
// tests/errors.json holds both to the same answers.

const KINDS = { StringValue: "a string", IntValue: "an integer", BoolValue: "TRUE or FALSE", TupleValue: "a sequence",
  RecordValue: "a record", FcnRcdValue: "a function", SetEnumValue: "a set", IntervalValue: "a set", ModelValue: "a model value" };
const SIGNS = { Plus: "+", Minus: "-", Times: "*", Divide: "\\div", Mod: "%", LT: "<", GT: ">", LE: "<=", GEQ: ">=", DotDot: "..", Neg: "-", Expt: "^" };
const base = (path) => path.split("/").pop().replace(/\.tla$/, "");

function simplify(text) {
  let where = null;
  if (text.includes("module.TLCEval.tlcEval(")) text = text.split("following error:\n").slice(1).join("following error:\n") || text;   // which spec.js puts around what it asks
  const lines = text.split("\n").filter((line) => {
    const m = /^\s*line (\d+), col (\d+) to line (\d+), col (\d+) of module (\w+)/.exec(line);
    if (m) where ??= [m[5], ...m.slice(1, 5).map(Number)];
    return !m && line.trim() && line.trim() !== "***Parse Error***";
  });
  let s = lines.join("\n"), m;
  if ((m = /^([^]*) at line (\d+), column (\d+) in (\S+\.tla)\s*$/.exec(s))) {
    const e = /^Encountered "([^]*?)": ([^]*)$/.exec(m[1]), found = e?.[1] ?? "", n = Number(m[2]), col = Number(m[3]);
    where = [base(m[4]), n, col, n, col + Math.max(found.length, 1) - 1];
    if (found) {
      const wanted = e[2].trim();
      s = `${wanted.startsWith("expected") ? wanted : "expected " + wanted}, but found ${found}`;
    } else s = m[1][0].toLowerCase() + m[1].slice(1);
  } else if ((m = /^Unknown operator: `(.*?)'/.exec(s))) s = `there is no operator called ${m[1]}`;
  else if (s.startsWith("Could not find declaration or definition of symbol '/'")) s = "there is no / for numbers: they are whole, and \\div divides them";
  else if (s.includes("overridden by the Java method")) {
    const name = /tlc2\.module\.\w+\.(\w+)\(/.exec(s)?.[1] ?? "", op = SIGNS[name] ?? name;
    const cast = /Cannot cast \S*?(\w+) to \S*?(\w+)\s*$/.exec(s), kind = (k) => KINDS[k] ?? "something else";
    s = cast ? `${op} was given ${kind(cast[1])}, but needs ${kind(cast[2])}` : `${op}: ${s.split("following error:\n")[1] ?? ""}`;
  } else if (s.startsWith("Attempted to compute the value of an expression of form\nCHOOSE")) s = "CHOOSE found nothing that satisfies its condition";
  else if ((m = /(initial )?state is not completely specified \(variable (\w+) undefined/.exec(s)))
    s = m[1] ? `Init does not say what ${m[2]} is` : `Next does not say what becomes of ${m[2]}: give ${m[2]}' a value, or say UNCHANGED ${m[2]}`;
  else if (s.startsWith("The first argument of Assert evaluated to FALSE")) s = s.slice(s.indexOf("\n") + 1).trim().replace(/^"|"$/g, "");
  else if (s.startsWith("Attempted to ")) s = "cannot " + s.slice(13);
  return [s, where];
}

function find(sources, word, start = false) {
  for (const [path, text] of Object.entries(sources)) {
    for (const [i, line] of text.split("\n").entries()) {
      const at = line.indexOf(word);
      if (at >= 0 && (!start || (at === 0 && line.slice(word.length).trimStart().startsWith("==")))) return [base(path), i + 1, at + 1, i + 1, at + word.length];
    }
  }
  return null;
}

/** What to do about an operator that is defined, but not before the place where it is used; or "". */
function tooEarly(name, at, sources) {
  for (const [path, text] of Object.entries(sources)) {
    if (base(path) !== at[0]) continue;
    for (const [i, line] of text.split("\n").entries()) {
      const m = /^(\w+)\s*(?:\(([^)]*)\))?\s*==/.exec(line);
      if (m?.[1] !== name) continue;
      if (i + 1 > at[1]) return ` yet: it is defined further down, in line ${i + 1}`;
      return ` yet: if it is to use itself, write  RECURSIVE ${name}${m[2] === undefined ? "" : `(${m[2].split(",").map(() => "_").join(", ")})`}  before it`;
    }
  }
  return "";
}

/** The key that is compared with a set of keys, or undefined. */
const oneKey = (s) => (/^cannot compare string "([^"]*)" with non-string:\n\{/.exec(s) ?? /^cannot check equality of the set \{[^]*?with the value:\n"([^"]*)"/.exec(s))?.[1];

/** [message, place], the place being [module, line, column, end line, end column] or null. */
export function explain(text, where, sources, keys = []) {
  let [s, at] = simplify(text);
  at ??= where ?? null;
  if (s.endsWith("asks for a key that does not exist")) {
    for (const source of Object.values(sources))
      for (const [, set] of source.matchAll(/Keys(?:Down|Pressed)\(\{([^]*?)\}\)/g))
        for (const [, k] of set.matchAll(/"([^"]*)"/g))
          if (!keys.includes(k)) { s = `there is no key called "${k}"`; at = find(sources, `"${k}"`); }
  } else if (/^(Init|Next) does/.test(s)) at = find(sources, s.slice(0, 4), true);
  else if (/^(<<|not a frame)/.test(s) && !at) {
    s = s.includes(">>: ") ? s.slice(s.indexOf(">>: ") + 4) : s;
    at = (s[0] === '"' ? find(sources, `"${s.split('"')[1]}"`) : null) ?? find(sources, "Draw", true);
  }
  else if (s.startsWith("there is no operator called ") && at) s += tooEarly(s.slice(28), at, sources);
  else if (keys.includes(oneKey(s))) s += `\nKeysDown and KeysPressed give a set of keys. Ask  "${oneKey(s)}" \\in keys`;
  if (at) {
    for (const [path, source] of Object.entries(sources)) {
      const lines = source.split("\n");
      if (base(path) !== at[0] || !(at[1] > 0 && at[1] <= lines.length)) continue;
      const line = lines[at[1] - 1], end = at[3] === at[1] ? at[4] : line.length;
      const width = Math.max(1, Math.min(end, line.length) - at[2] + 1);
      return [`${at[0]}.tla, line ${at[1]}: ${s}\n\n  ${at[1]} | ${line}\n  ${" ".repeat(String(at[1]).length + 3 + at[2] - 1)}${"^".repeat(width)}`, at];
    }
  }
  return [s, at];
}
