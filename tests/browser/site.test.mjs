// The web site, as a visitor and a phone have it.
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { after, test } from "node:test";
import { browser, close, iphone, open, ready, state, url } from "./browser.mjs";

after(close);
const GAMES = JSON.parse(readFileSync(new URL("../../web/games.json", import.meta.url), "utf8")).map((g) => g.name.toLowerCase());
const wide = (page) => page.evaluate(() => document.documentElement.scrollWidth - innerWidth);
/** Until the state has this in it. */
const until = (page, text, timeout = 5000) => page.waitForFunction((t) => document.getElementById("state").textContent.includes(t), text, { timeout });
const show = (page) => page.evaluate(() => { document.getElementById("state").hidden = false; });
async function swipe(page, dx, dy) {
  const box = await page.locator("#canvas").boundingBox(), x = box.x + box.width / 2, y = box.y + box.height / 2;
  const cdp = await page.context().newCDPSession(page);
  await cdp.send("Input.dispatchTouchEvent", { type: "touchStart", touchPoints: [{ x, y }] });
  for (let i = 1; i <= 4; i++) await cdp.send("Input.dispatchTouchEvent", { type: "touchMove", touchPoints: [{ x: x + dx * i / 4, y: y + dy * i / 4 }] });
  await cdp.send("Input.dispatchTouchEvent", { type: "touchEnd", touchPoints: [] });
}

for (const [on, options] of [["a computer", { viewport: { width: 1200, height: 900 } }], ["a phone", iphone]])
  for (const slug of [...GAMES, "new"]) test(`${slug} on ${on}`, async () => {
    const page = await open(`${slug}/`, options);
    await ready(page);
    await page.click("#start");
    await page.keyboard.press("Space");
    await page.keyboard.down("ArrowRight");
    await page.waitForTimeout(600);
    await page.keyboard.up("ArrowRight");
    assert.equal(await page.isVisible("#note"), false, await page.innerText("#note").catch(() => ""));
    assert.equal(await wide(page), 0, "nothing sticks out sideways");
    const colours = await page.evaluate(async (png) => {   // the picture is not blank
      const image = await createImageBitmap(await (await fetch(png)).blob()), c = new OffscreenCanvas(image.width, image.height).getContext("2d");
      c.drawImage(image, 0, 0);
      return new Set(new Uint32Array(c.getImageData(0, 0, image.width, image.height).data.buffer)).size;
    }, "data:image/png;base64," + (await page.locator("#canvas").screenshot()).toString("base64"));
    assert.ok(colours > 1);
    assert.deepEqual(page.wrong, []);
  });

test("the front page leads to every game", async () => {
  const page = await open("");
  for (const slug of [...GAMES, "new"]) assert.ok(await page.locator(`a[href="${slug}/"]`).count(), slug);
  assert.equal(await wide(page), 0);
  assert.deepEqual(page.wrong, []);
});

test("the front page, the games and the rest say what they are when a link is sent, and a wrong address has a page", async () => {
  const page = await open("404.html");
  assert.equal(await wide(page), 0);
  const bad = await page.evaluate(async (pages) => {
    const out = [];
    for (const p of pages) {
      const doc = new DOMParser().parseFromString(await (await fetch("/" + p)).text(), "text/html");
      const og = (k) => doc.querySelector(`meta[property="og:${k}"]`)?.content ?? "", image = og("image");
      if (!og("title") || !og("description") || !og("url").endsWith("julin.ai/" + p)) out.push(p + " says too little");
      if (p !== "play/" && !(image.startsWith("https://temporalgamestudio.julin.ai/") && (await fetch(new URL(image).pathname)).ok)) out.push(`${p}: ${image}`);
    }
    return out;
  }, ["", "new/", "play/", "docs/", "docs/tutorial/", "recipes/", "recipes/parry/", ...GAMES.map((g) => g + "/")]);
  assert.deepEqual(bad, []);
  assert.ok(await page.locator("a.cta[href='/new/']").count());
});

test("keys, pausing, stepping and rewinding", async () => {
  const page = await open("sokoban/");
  await ready(page);
  await page.click("#start");
  await show(page);
  await page.keyboard.press("ArrowRight");
  await until(page, "man = <<5, 4>>");
  await page.keyboard.press("ArrowRight");
  await until(page, "steps = 2");
  await page.locator("#rewind").hover();
  await page.mouse.down();
  await until(page, "steps = 0");
  await page.mouse.up();
});

test("a phone: buttons and swipes", async () => {
  const page = await open("sokoban/", iphone);
  await ready(page);
  await page.tap("#start");
  await show(page);
  await page.tap('[data-key="right"]');
  await until(page, "steps = 1");
  await swipe(page, 40, 0);
  await until(page, "man = <<6, 4>>");
});

test("a changed spec goes on from where it is; a mistake is explained; undo", async () => {
  const page = await open("pong/");
  await ready(page);
  await page.click("#start");
  const spec = await page.inputValue("#spec");
  await page.fill("#spec", spec.replace("Speed ELSE 0) - ", "Spede ELSE 0) - "));
  await page.click("#apply");
  await page.waitForFunction(() => /no operator called Spede/.test(document.getElementById("note").textContent));
  await page.click("#undo");
  await page.waitForFunction(() => document.getElementById("note").hidden);
  assert.equal(await page.inputValue("#spec"), spec);
});

test("checking, on the page", async () => {
  const page = await open("pong/");
  await ready(page);
  await page.click("#check");
  await page.waitForFunction(() => /4,?900/.test(document.getElementById("report").textContent), null, { timeout: 30000 });
});

test("music while it is played, mute, and the best score kept", async () => {
  const page = await (await browser.newContext()).newPage();
  await page.addInitScript(() => {   // count what is played
    window.started = [];
    const start = AudioBufferSourceNode.prototype.start;
    AudioBufferSourceNode.prototype.start = function (...a) { window.started.push(this.loop); return start.apply(this, a); };
  });
  await page.goto(url + "cavern/");
  await ready(page);
  await page.click("#start");
  await page.waitForFunction(() => window.started.includes(true));
  await page.click("#mute");
  assert.equal(await page.getAttribute("#mute", "aria-pressed"), "true");
  await page.goto(url + "snake/");
  await ready(page);
  await page.evaluate(() => localStorage.setItem("tgstudio:Snake", JSON.stringify({ best: 31 })));
  await page.reload();
  await ready(page);
  await show(page);
  await page.click("#start");
  await until(page, "best = 31");
});

test("what 0.2.0 kept under tstudio: is found under tgstudio:, and stays", async () => {
  const page = await open("new/");
  await ready(page);
  const spec = (await page.inputValue("#spec")).replace(/title \|-> "[^"]*"/, 'title |-> "Limes"');
  const games = JSON.stringify([{ id: "old", when: 1, parts: [spec, await page.inputValue("#cfg"), await page.inputValue("#big")] }]);
  await page.evaluate((games) => {
    localStorage.clear();
    localStorage.setItem("tstudio:games", games);
    localStorage.setItem("tstudio:Snake", JSON.stringify({ best: 7 }));
  }, games);
  await page.reload();
  await ready(page);
  const kept = await page.evaluate(() => [localStorage.getItem("tgstudio:games"), localStorage.getItem("tstudio:games")]);
  assert.deepEqual(kept, [games, games]);
  assert.match(await page.locator("#mine option").first().textContent(), /^Limes, /);
  await page.goto(url + "snake/");
  await ready(page);
  await show(page);
  await page.click("#start");
  await until(page, "best = 7");
  assert.equal(await page.evaluate(() => localStorage.getItem("tgstudio:Snake")), JSON.stringify({ best: 7 }));
  assert.equal(await page.evaluate(() => localStorage.getItem("tstudio:Snake")), JSON.stringify({ best: 7 }));
});

test("a hint", async () => {
  const page = await open("sokoban/");
  await ready(page);
  await page.click("#start");
  await page.click("#hint");
  await page.waitForFunction(() => /23/.test(document.getElementById("note").textContent), null, { timeout: 60000 });
});

test("the documentation: links lead somewhere, and names can be found", async () => {
  const page = await open("docs/reference/");
  const pages = ["", "prototyping/", "tutorial/", "templates/", "guide/", "recipes/", "assistant/", "tla/", "reference/", "testing/", "help/", "commands/"];
  const bad = await page.evaluate(async (pages) => {
    const out = [], read = async (u) => { const r = await fetch(u); return r.ok ? r.text() : null; };
    for (const p of pages) {
      const doc = new DOMParser().parseFromString(await read("/docs/" + p), "text/html");
      for (const a of doc.querySelectorAll("a[href], img[src]")) {
        const to = a.getAttribute("href") ?? a.getAttribute("src");
        if (/^https?:/.test(to)) continue;
        const u = new URL(to, location.origin + "/docs/" + p), there = await read(u);
        if (there === null || (u.hash && !there.includes(`id="${u.hash.slice(1)}"`))) out.push(`${p} -> ${to}`);
      }
    }
    return out;
  }, pages);
  assert.deepEqual(bad, []);
  await page.fill("#find", "circle");
  const names = await page.locator("h3:visible").allInnerTexts();
  assert.ok(names.length > 5 && names.every((n) => /circle/i.test(n)), names.join());
  for (const p of pages) { const q = await open("docs/" + p, iphone); assert.equal(await wide(q), 0, p); }
});

test("a game of one's own, shared as a link", async () => {
  const page = await open("new/", { viewport: { width: 1200, height: 900 }, permissions: ["clipboard-read", "clipboard-write"] });
  await ready(page);
  await page.fill("#spec", (await page.inputValue("#spec")).replaceAll("ORANGE", "LIME"));
  await page.click("#apply");
  await page.click("#share");
  await page.waitForFunction(() => location.hash.length > 100);
  const other = await open(page.url());
  await ready(other);
  assert.match(await other.inputValue("#spec"), /LIME/);
  assert.deepEqual([...page.wrong, ...other.wrong], []);
});

test("no WebGL, and the page says so", async () => {
  const page = await open("", {});
  await page.addInitScript(() => { HTMLCanvasElement.prototype.getContext = () => null; });
  await page.goto(page.url() + "pong/");
  await page.waitForFunction(() => /WebGL/.test(document.getElementById("note").textContent));
});

test("every kind of game to start from plays, on the page", { timeout: 200000 }, async () => {
  const page = await open("new/");
  await ready(page);
  const kinds = await page.locator("#template option").evaluateAll((os) => os.map((o) => o.value));
  assert.ok(kinds.length >= 11);
  for (const kind of kinds) {
    await page.selectOption("#template", kind);
    await page.waitForFunction(() => !document.getElementById("spec").value.includes("undefined"));
    await page.waitForTimeout(300);
    if (await page.isVisible("#start")) await page.click("#start");
    for (const key of ["ArrowRight", "ArrowUp", "Space", "ArrowRight", "ArrowDown", "ArrowLeft"]) await page.keyboard.press(key, { delay: 60 });
    await page.waitForTimeout(200);
    assert.equal(await page.isVisible("#note"), false, `${kind}: ${await page.innerText("#note").catch(() => "")}`);
    if (process.env.SHOTS) await page.locator("#canvas").screenshot({ path: `${process.env.SHOTS}/${kind}.png` });
  }
  await page.goto(url + "new/?template=maze");
  await ready(page);
  assert.match(await page.inputValue("#spec"), /From your own eyes/);
  await page.click("#check");
  await page.waitForFunction(() => /304/.test(document.getElementById("report").textContent));
  assert.deepEqual(page.wrong, []);
});

/** Put a slider somewhere, as a drag does. */
const slide = (page, name, to) => page.evaluate(([name, to]) => {
  const input = [...document.querySelectorAll("#knobs label")].find((l) => l.querySelector("b").textContent === name).querySelector("input");
  input.max = Math.max(input.max, to);
  input.value = to;
  input.dispatchEvent(new Event("input"));
  input.dispatchEvent(new Event("change"));
}, [name, to]);

test("numbers are turned while playing", async () => {
  const page = await open("new/?template=runner", iphone);
  await ready(page);
  await page.tap("#start");
  await show(page);
  await until(page, "run = 3");
  await slide(page, "Jump", 4);
  await slide(page, "Ahead", 10);
  await page.waitForFunction(() => document.getElementById("canvas").width === 400);
  assert.match(await page.inputValue("#spec"), /^Jump   == 4 /m);
  assert.match(await page.inputValue("#big"), /Ahead = 10/);
  assert.match(await page.inputValue("#cfg"), /Ahead = 6/, "what is checked stays small");
  assert.doesNotMatch(await page.textContent("#state"), /run = [012]\n/, "it goes on from where it was");
  assert.equal(await page.isVisible("#note"), false);
  await slide(page, "Ahead", 0);   // which does not work
  await page.waitForFunction(() => /^Ahead = 0 does not work, so it is 10 again/.test(document.getElementById("note").textContent));
  assert.match(await page.inputValue("#big"), /Ahead = 10/);
  assert.deepEqual(page.wrong, []);
});

test("a number that is too much is put back", async () => {
  const page = await open("new/");
  await ready(page);
  await page.fill("#spec", `---- MODULE Mygame ----
EXTENDS Studio
VARIABLE n
Many == 2
Init == n = Cardinality({s \\in SUBSET (1..Many) : Cardinality(s) = 1})
Next == n' = n
Draw == DrawText(n, 0, 0, 20, WHITE)
====`);
  await page.fill("#cfg", "");
  await page.click("#apply");
  await show(page);
  await until(page, "n = 2");
  await slide(page, "Many", 26);
  await page.waitForFunction(() => /^Many = 26 (makes the game too large|does not work)/.test(document.getElementById("note").textContent), null, { timeout: 15000 });
  assert.match(await page.inputValue("#spec"), /Many == 2\n/);
  await slide(page, "Many", 3);
  await page.waitForFunction(() => document.getElementById("note").hidden);
});

test("dead ends are found, and shown", async () => {
  const page = await open("tumble/", iphone);
  await ready(page);
  await page.tap("#explore");
  await page.waitForFunction(() => document.getElementById("explore").textContent !== "Stop", null, { timeout: 60000 });
  assert.match(await page.textContent("#report"), /^502 states, the furthest 37 ticks away[^]*Won can be reached in 5 ticks\.\nFrom 292 states \(58%\) there is no way to win any more\.[^]*In 292 states nothing can happen/);
  await page.tap("#ways button");
  await page.waitForFunction(() => /^After this you cannot win\. State \d+ of/.test(document.getElementById("note").textContent), null, { timeout: 20000 });
  assert.deepEqual(page.wrong, []);
});

test("a game for players, and a play that comes back", async () => {
  const page = await open("new/?template=maze", iphone);
  await ready(page);
  const context = page.context();
  await page.evaluate(() => { navigator.share = undefined; navigator.clipboard.writeText = async (s) => { window.link = s; }; });
  await page.tap("#send");
  await page.waitForFunction(() => window.link);
  const link = await page.evaluate(() => window.link);
  assert.match(link, /\/play\/#[\w-]+$/);

  const player = await context.newPage(), wrong = [];
  player.on("pageerror", (e) => wrong.push(String(e)));
  await player.goto(link);
  await player.waitForFunction(() => document.getElementById("start").textContent === "Play" && !document.getElementById("start").disabled);
  assert.equal(await player.innerText("#name"), "Mygame");
  assert.deepEqual(await player.evaluate(() => [...document.querySelectorAll("[data-key]")].map((b) => b.dataset.key).sort()), ["down", "left", "right", "up"]);
  assert.equal(await wide(player), 0);
  assert.ok(await player.evaluate(() => document.documentElement.scrollHeight <= innerHeight), "all of it is on the screen");
  await player.tap("#start");
  for (let i = 0; i < 3; i++) { await player.tap('[data-key="up"]'); await player.waitForTimeout(300); }
  await player.evaluate(() => { navigator.share = undefined; navigator.clipboard.writeText = async (s) => { window.link = s; }; });
  await player.tap("#back");
  await player.waitForFunction(() => window.link);
  const back = await player.evaluate(() => window.link);
  assert.match(back, /\/new\/#[\w-]+$/);
  assert.ok(back.length < 7000, back.length);
  assert.match(await player.getAttribute("#rules", "href"), /^\.\.\/new\/#/);

  const author = await context.newPage();
  author.on("pageerror", (e) => wrong.push(String(e)));
  await author.goto(back);
  await author.waitForFunction(() => /^What was played\. State \d+ of 4\./.test(document.getElementById("note").textContent), null, { timeout: 20000 });
  await show(author);
  await author.waitForFunction(() => /State 4 of 4/.test(document.getElementById("note").textContent), null, { timeout: 20000 });
  const there = await state(author);
  await author.tap("#from");
  await author.waitForFunction(() => document.getElementById("from").hidden && document.getElementById("note").hidden);
  assert.equal(await state(author), there, "it goes on from there");
  assert.deepEqual(wrong, []);
});

test("a link for players that is damaged says so", async () => {
  const page = await open("play/#nonsense");
  await page.waitForFunction(() => /no game in this link/.test(document.getElementById("note").textContent));
});

test("what is written here is there the next time", async () => {
  const page = await open("new/");
  await ready(page);
  const at = () => page.evaluate(() => document.getElementById("template").selectedOptions[0].textContent);
  assert.equal(await page.locator("#mine option").count(), 0);
  await page.fill("#spec", (await page.inputValue("#spec")).replaceAll("ORANGE", "LIME").replace(/title \|-> "[^"]*"/, 'title |-> "Limes"'));
  await page.goto(url + "new/");   // before it has been a moment
  await ready(page);
  assert.match(await page.inputValue("#spec"), /LIME/);
  assert.match(await at(), /^Limes, /);
  await page.selectOption("#template", "runner");   // another one, which is changed too
  await page.waitForFunction(() => /It runs by itself/.test(document.getElementById("spec").value));
  assert.equal(await page.locator("#mine option").count(), 1, "looking at a template keeps nothing");
  await slide(page, "Jump", 3);
  await page.waitForFunction(() => document.querySelectorAll("#mine option").length === 2);
  await page.selectOption("#template", { index: await page.locator("#template option").count() - 1 });
  await page.waitForFunction(() => /LIME/.test(document.getElementById("spec").value));
  await page.goto(url + "new/?template=maze");
  await ready(page);
  assert.match(await page.inputValue("#spec"), /From your own eyes/, "a link to a template opens that");
  await page.goto(url + "new/");
  await ready(page);
  assert.match(await page.inputValue("#spec"), /Jump   == 3/, "the last one that was written");
  assert.deepEqual(page.wrong, []);
});

test("signs for a phone, and lines that begin where the last one did", async () => {
  const page = await open("new/", iphone);
  await ready(page);
  await page.fill("#spec", "    x");
  await page.locator("#spec").evaluate((a) => { a.focus(); a.setSelectionRange(5, 5); });
  await page.keyboard.press("Enter");
  assert.equal(await page.inputValue("#spec"), "    x\n    ");
  const tap = async (label) => page.locator(".signs button", { hasText: new RegExp(`^${label.replace(/[\\^$.*+?()[\]{}|/]/g, "\\$&")}$`) }).first().tap();
  await tap("\\E");
  await tap("<< >>");
  await page.keyboard.type("1");
  assert.equal(await page.inputValue("#spec"), "    x\n    \\E <<1>>");
  await page.keyboard.press("ControlOrMeta+z");
  await page.keyboard.press("ControlOrMeta+z");
  assert.doesNotMatch(await page.inputValue("#spec"), /</, "it can be undone");
  assert.equal(await wide(page), 0);
  assert.equal(await (await open("new/")).isVisible(".signs"), false, "a keyboard has them");
});
