// The recipes, as somebody finds, plays and changes them.
import assert from "node:assert/strict";
import { after, test } from "node:test";
import { close, iphone, open, ready } from "./browser.mjs";

after(close);
const wide = (page) => page.evaluate(() => document.documentElement.scrollWidth - innerWidth);
const shown = (page) => page.locator(".card:visible").count();

for (const [on, options] of [["a computer", undefined], ["a phone", iphone]]) {
  test(`all of the recipes on ${on}: they can be found`, async () => {
    const page = await open("recipes/", options), all = await shown(page);
    assert.ok(all > 250, `${all}`);
    assert.equal(await wide(page), 0);
    await page.fill("#seek", "INPUT buffer");   // which none of them has as its name
    assert.ok(await page.locator('.card[href="jump-buffering/"]').isVisible());
    assert.ok(await shown(page) < 10);
    await page.fill("#seek", "zzz");
    assert.equal(await shown(page), 0);
    assert.ok(await page.isVisible("#none"));
    await page.goto(page.url().replace(/\?.*/, "?q=coyote"));
    assert.equal(await page.inputValue("#seek"), "coyote");
    await page.locator("#seek").press("Enter");
    await page.waitForURL("**/coyote-time/");
    assert.deepEqual(page.wrong, []);
  });

  test(`a recipe on ${on}: with and without, and on to the next`, async () => {
    const page = await open("recipes/coyote-time/", options);
    await ready(page);
    assert.equal(await wide(page), 0);
    const pressed = () => page.evaluate(() => [...document.querySelectorAll(".switch button")].map((b) => b.getAttribute("aria-pressed")).join());
    assert.equal(await pressed(), "false,true");
    await page.click("#start");
    await page.click("#without");
    await page.waitForFunction(() => /^With == 0/m.test(document.getElementById("spec").value));
    assert.equal(await pressed(), "true,false");
    assert.equal(await page.locator("#knobs b", { hasText: /^With$/ }).count(), 0, "it is no slider as well");
    await page.click("#with");
    await page.waitForFunction(() => /^With == 1/m.test(document.getElementById("spec").value));
    assert.equal(await page.isVisible("#note"), false);
    await page.click(".onward a");
    await page.waitForURL("**/jump-buffering/");
    assert.deepEqual(page.wrong, []);
  });
}

test("the claim of a recipe holds with it, and breaks without", async () => {
  const page = await open("recipes/ask-do-not-hope/");
  await ready(page);
  await page.click("#check");
  await page.waitForFunction(() => /No player can break it/.test(document.getElementById("report").textContent), null, { timeout: 30000 });
  await page.click("#without");
  await page.waitForFunction(() => /^With == 0/m.test(document.getElementById("spec").value));
  await page.click("#start");
  await page.keyboard.press("ArrowRight");
  await page.waitForTimeout(200);
  await page.keyboard.press("Space");
  await page.waitForTimeout(300);
  assert.equal(await page.isVisible("#note"), false, "one can feel what is wrong, and go on");
  await page.click("#check");
  await page.waitForFunction(() => /NeverStuck is false/.test(document.getElementById("report").textContent), null, { timeout: 30000 });
  assert.deepEqual(page.wrong, []);
});

test("a recipe goes on in the playground", async () => {
  const page = await open("recipes/a-deck/");
  await ready(page);
  await page.click("#onward");
  await page.waitForURL("**/new/#*");
  await ready(page);
  assert.match(await page.inputValue("#spec"), /MODULE Mygame[^]*AlwaysTen/);
  assert.equal(await page.isVisible("#note"), false);
  assert.deepEqual(page.wrong, []);
});
