// What the state graph of a game says about it, from the text that manyan writes of one: src/graph.c for the browser.

/** `dump` is the graph as bytes. {states, starts, steps, deepest, goals, soonest, traps, trap, ends, end}, where trap and
    end are the labels of the states on a shortest way to one, or null. */
export function survey(dump) {
  const nodes = new Map(), at = [], goal = [], start = [], from = [], to = [];
  const node = (id) => { let n = nodes.get(id); if (n === undefined) { nodes.set(id, n = nodes.size); at.push(-1); goal.push(0); start.push(0); } return n; };
  const text = new TextDecoder(), line = (a) => text.decode(dump.subarray(a, dump.indexOf(10, a) < 0 ? dump.length : dump.indexOf(10, a)));
  for (let a = 0; a < dump.length;) {
    let b = dump.indexOf(10, a);
    if (b < 0) b = dump.length;
    if (dump[a] === 45 || (dump[a] > 47 && dump[a] < 58)) {
      const s = text.decode(dump.subarray(a, b)), id = /^-?\d+/.exec(s)[0], n = node(id), rest = s.slice(id.length);
      if (rest.startsWith(" -> ")) {
        const k = node(/^-?\d+/.exec(rest.slice(4))[0]);
        if (k !== n) { from.push(n); to.push(k); }
      } else if (rest.startsWith(' [label="')) {
        at[n] = a;
        goal[n] = rest.includes("studio = TRUE") ? 1 : 0;
        start[n] = rest.includes("style = filled") ? 1 : 0;
      }
    }
    a = b + 1;
  }
  const n = nodes.size, by = (keys, values) => {
    const first = new Int32Array(n + 1), out = new Int32Array(keys.length), next = new Int32Array(n);
    for (const k of keys) first[k + 1]++;
    for (let i = 0; i < n; i++) first[i + 1] += first[i];
    next.set(first.subarray(0, n));
    keys.forEach((k, i) => (out[next[k]++] = values[i]));
    return [first, out];
  };
  const [out, next] = by(from, to), [into, prior] = by(to, from);
  let steps = 0;
  for (let i = 0; i < n; i++) steps += new Set(next.subarray(out[i], out[i + 1])).size;
  const depth = new Int32Array(n).fill(-1), before = new Int32Array(n).fill(-1), queue = [];
  start.forEach((s, i) => { if (s) { depth[i] = 0; queue.push(i); } });
  for (let q = 0; q < queue.length; q++) {
    const i = queue[q];
    for (let k = out[i]; k < out[i + 1]; k++) if (depth[next[k]] < 0) { depth[next[k]] = depth[i] + 1; before[next[k]] = i; queue.push(next[k]); }
  }
  const wins = Uint8Array.from(goal), back = [];
  goal.forEach((g, i) => g && back.push(i));
  for (let q = 0; q < back.length; q++) for (let k = into[back[q]]; k < into[back[q] + 1]; k++) if (!wins[prior[k]]) { wins[prior[k]] = 1; back.push(prior[k]); }
  const goals = queue.filter((i) => goal[i]), traps = queue.filter((i) => !wins[i]), ends = queue.filter((i) => !goal[i] && out[i] === out[i + 1]);
  const label = (i) => /label="((?:[^"\\]|\\.)*)"/.exec(line(at[i]))[1].replace(/\\(.)/g, (_, c) => (c === "n" ? "\n" : c));
  const way = (i) => {
    if (i === undefined) return null;
    const path = [];
    for (; i >= 0; i = before[i]) path.push(label(i));
    return path.reverse();
  };
  return { states: queue.length, starts: start.filter(Boolean).length, steps, deepest: queue.length ? depth[queue.at(-1)] : 0, goals: goals.length,
    soonest: goals.length ? depth[goals[0]] : -1, traps: traps.length, trap: way(traps[0]), ends: ends.length, end: way(ends[0]) };
}
