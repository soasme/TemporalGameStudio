// What the state graph of a game says about it, from the text that manyan writes of one: src/graph.c for the browser.

/** The graph in `dump`, which is bytes: of the nodes, by number, which are goals and starts; `next` of node i are those at
    out[i] up to out[i + 1], and `prior` those at into[i] up to into[i + 1]; label(i) is its state as text. */
function graphOf(dump) {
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
  const label = (i) => /label="((?:[^"\\]|\\.)*)"/.exec(line(at[i]))[1].replace(/\\(.)/g, (_, c) => (c === "n" ? "\n" : c));
  return { n, goal, start, out, next, into, prior, label };
}

/** {states, starts, steps, deepest, goals, soonest, traps, trap, ends, end}, where trap and end are the labels of the
    states on a shortest way to one, or null. */
export function survey(dump) {
  const { n, goal, start, out, next, into, prior, label } = graphOf(dump);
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
  const way = (i) => {
    if (i === undefined) return null;
    const path = [];
    for (; i >= 0; i = before[i]) path.push(label(i));
    return path.reverse();
  };
  return { states: queue.length, starts: start.filter(Boolean).length, steps, deepest: queue.length ? depth[queue.at(-1)] : 0, goals: goals.length,
    soonest: goals.length ? depth[goals[0]] : -1, traps: traps.length, trap: way(traps[0]), ends: ends.length, end: way(ends[0]) };
}

/** [{start, ticks, states, traps}] of every start, the longest to win first: its label, the ticks to the soonest goal or -1,
    how many states it leads to, and how many of them are traps. Only those that can be among the first `best` are
    followed to count the last two, which are null for the others. */
export function levels(dump, best = Infinity) {
  const { n, goal, start, out, next, into, prior, label } = graphOf(dump);
  const far = new Int32Array(n).fill(-1), queue = [];   // how far the goal is
  goal.forEach((g, i) => { if (g) { far[i] = 0; queue.push(i); } });
  for (let q = 0; q < queue.length; q++) for (let i = queue[q], k = into[i]; k < into[i + 1]; k++)
    if (far[prior[k]] < 0) { far[prior[k]] = far[i] + 1; queue.push(prior[k]); }
  const starts = [], seen = new Int32Array(n).fill(-1);   // seen is the start that came here last
  start.forEach((s, i) => s && starts.push(i));
  starts.sort((a, b) => far[b] - far[a]);
  const least = starts.length > best ? far[starts[best - 1]] : -1;
  return starts.map((s) => {
    const one = { start: label(s), ticks: far[s], states: null, traps: null };
    if (far[s] < least) return one;
    const reached = [s];
    seen[s] = s;
    one.traps = 0;
    for (let q = 0; q < reached.length; q++) {
      const i = reached[q];
      if (far[i] < 0) one.traps++;
      for (let k = out[i]; k < out[i + 1]; k++) if (seen[next[k]] !== s) { seen[next[k]] = s; reached.push(next[k]); }
    }
    one.states = reached.length;
    return one;
  }).sort((a, b) => b.ticks - a.ticks || (b.traps ?? 0) / (b.states ?? 1) - (a.traps ?? 0) / (a.states ?? 1));
}
