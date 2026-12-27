// web/errors.js gives the answers in errors.json, as studio/errors.py does.
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import test from "node:test";
import { explain } from "../../web/errors.js";

const { sources, keys, cases } = JSON.parse(readFileSync(new URL("../errors.json", import.meta.url), "utf8"));
for (const { report, where, message, place } of cases)
  test(message.split("\n")[0], () => assert.deepEqual(explain(report, where, sources, keys), [message, place]));
