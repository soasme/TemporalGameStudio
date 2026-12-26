// web/errors.js gives the answers in errors.json, as studio/errors.py does. make test runs this where there is a Node.js.
import { readFileSync } from "node:fs";
import { explain } from "../web/errors.js";

const { sources, keys, cases } = JSON.parse(readFileSync(new URL("./errors.json", import.meta.url), "utf8"));
for (const { report, where, message, place } of cases) {
  const got = JSON.stringify(explain(report, where, sources, keys)), want = JSON.stringify([message, place]);
  if (got !== want) { console.error(`${got}\nis not\n${want}`); process.exitCode = 1; }
}
console.log(`web/errors.js: ${cases.length} cases`);
