// The questions of `tgstudio compare` and `tgstudio levels`, asked in the playground.
import assert from "node:assert/strict";
import { after, test } from "node:test";
import { close, iphone, open, ready } from "./browser.mjs";

after(close);
const wide = (page) => page.evaluate(() => document.documentElement.scrollWidth - innerWidth);
const done = (page, id = "try") => page.waitForFunction((id) => document.getElementById(id).textContent !== "Stop", id, { timeout: 60000 });
const rows = (page) => page.$$eval("#rows tbody tr", (all) => all.map((r) => [...r.cells].map((c) => c.textContent)));
/** Every button of these is as high as a finger. */
const high = async (page, select) => { for (const b of await page.locator(select).all()) assert.ok((await b.boundingBox()).height >= 43.9, select); };
const SHOTS = process.env.SHOTS;   // a folder, to look at what it looks like
const shot = async (page, select, name) => { if (SHOTS) { await page.locator(select).scrollIntoViewIfNeeded(); await page.screenshot({ path: `${SHOTS}/${name}.png` }); } };

const COUNTER = `---- MODULE Mygame ----
EXTENDS Studio
VARIABLE n
Goal == 4   \\* where to
Most == 5
Init == n \\in 0..1
Next == \\E k \\in KeysPressed({"up"}) : n' = IF "up" \\in k /\\ n < Most THEN n + 1 ELSE n
Won == n = Goal
Sensible == n \\in 0..Most
Draw == DrawText(n, 0, 0, 10, WHITE)
====`;
const write = async (page, text) => { await page.fill("#spec", text); await page.click("#apply"); await page.waitForFunction(() => document.getElementById("which").options.length === 2); };

for (const [on, options] of [["a computer", { viewport: { width: 1200, height: 900 } }], ["a phone", iphone]]) {
  test(`compare a number on ${on}`, async () => {
    const page = await open("new/", options);
    await ready(page);
    await write(page, COUNTER);
    await page.click("#compare summary");
    await page.selectOption("#which", "Goal");
    assert.deepEqual([await page.inputValue("#least"), await page.inputValue("#most")], ["2", "6"], "around what it is");
    await page.fill("#least", "4");
    await page.click("#try");
    await done(page);
    assert.deepEqual(await rows(page), [["4", "6", "3", "16%", "1"], ["5", "6", "4", "0%", "0"], ["6", "6", "never", "100%", "1"]]);
    await high(page, "#compare button, #compare select, #compare input");
    assert.equal(await wide(page), 0);
    await shot(page, "#rows", `compare-${on}`);
    await page.click('#rows button[value="5"]');
    await page.waitForFunction(() => /^Goal == 5 /m.test(document.getElementById("spec").value));
    await page.waitForFunction(() => document.querySelector('#rows [aria-pressed="true"]')?.value === "5");
    assert.equal((await page.locator("#knobs output").allInnerTexts())[0], "5", "the slider follows");
    await page.fill("#spec", COUNTER.replace("0..1", "0..2"));   // another game: the table is not about it
    await page.click("#apply");
    await page.waitForFunction(() => document.getElementById("rows").hidden);
    assert.deepEqual(page.wrong, []);
  });

  test(`the levels that take longest on ${on}`, async () => {
    const page = await open("new/?template=puzzle", options);
    await ready(page);
    await page.click("#explore");
    await done(page, "explore");
    const report = await page.innerText("#report");
    assert.match(report, /There are \d+ starts, and .+ can be won/, report);
    assert.equal(await page.locator("#levels li").count(), 5);
    await high(page, "#levels button");
    assert.equal(await wide(page), 0);
    await shot(page, "#levels", `levels-${on}`);
    const text = await page.innerText("#levels code >> nth=0");
    await page.click("#levels button >> nth=0");
    await page.waitForFunction(() => document.getElementById("start").hidden);
    await page.click("#look");
    assert.ok((await page.innerText("#state")).includes(text), text);
    assert.match(await page.innerText("#note"), /smaller world/);
    assert.ok(await page.evaluate(() => document.getElementById("canvas").width) > 300, "in the world to play in, not that of the checker");
    await shot(page, "#canvas", `play-${on}`);
    assert.deepEqual(page.wrong, []);
  });
}

test("a value that does not work has a row that says so; Stop keeps what is there", async () => {
  const page = await open("new/");
  await ready(page);
  await write(page, COUNTER.replace("n + 1 ELSE n", "n + (4 \\div (Goal - 2)) ELSE n"));
  await page.click("#compare summary");
  await page.fill("#least", "2");
  await page.fill("#most", "3");
  await page.click("#try");
  await done(page);
  const [bad, good] = await rows(page);
  assert.match(bad[1], /^Does not work: /);
  assert.equal(good.length, 5);
  await page.fill("#most", "40");
  await page.click("#try");
  assert.match(await page.innerText("#tried"), /39 values/);
  await page.fill("#most", "21");
  await page.click("#try");
  await page.waitForFunction(() => document.querySelectorAll("#rows tbody tr").length >= 2);
  await page.click("#try");
  await done(page);
  assert.equal(await page.innerText("#tried"), "Stopped.");
  const n = (await rows(page)).length;
  assert.ok(n >= 2 && n < 20, `${n}`);
  assert.deepEqual(page.wrong, []);
});

test("a game of the site, without Won or with one start, has no levels", async () => {
  const page = await open("pong/");
  await ready(page);
  await page.click("#explore");
  await done(page, "explore");
  assert.match(await page.innerText("#report"), /states/);
  assert.equal(await page.isVisible("#levels"), false);
  assert.deepEqual(page.wrong, []);
});
