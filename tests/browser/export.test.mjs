// What `tgstudio build --html` makes: one file, that plays from a disk with nothing beside it.
import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";
import { mkdtempSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { after, test } from "node:test";
import { close, iphone, open, ready, root } from "./browser.mjs";

after(close);
const here = mkdtempSync(join(tmpdir(), "tgstudio-html-"));

for (const game of ["Snake", "Tetris", "Life", "Cavern"]) test(game, async () => {
  const file = join(here, `${game}.html`);
  execFileSync(root + "bin/tgstudio", ["build", "--html", "-o", file, `${root}examples/${game}.tla`]);
  const page = await open("file://" + file, iphone), asked = [];
  page.on("request", (r) => /^https?:/.test(r.url()) && asked.push(r.url()));
  await ready(page);
  await page.tap("#start");
  await page.waitForTimeout(800);
  assert.equal(await page.isVisible("#note"), false);
  assert.deepEqual([page.wrong, asked], [[], []]);
  const keys = await page.evaluate(() => [...document.querySelectorAll("[data-key]")].map((b) => b.dataset.key));
  if (game !== "Life") assert.ok(["left", "right", "up"].every((k) => keys.includes(k)), keys.join());
});
