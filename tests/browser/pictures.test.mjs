// The browser draws every command as the desktop does: docs/api/*.png were drawn there.
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { after, test } from "node:test";
import { close, open, ready, root } from "./browser.mjs";

after(close);
const text = (f) => readFileSync(root + f, "utf8");
const names = [...text("docs/api/Pictures.tla").split("Pictures == [")[1].matchAll(/^ {4}(\w+) \|->/gm)].map((m) => m[1]);

test("every picture", { timeout: 180000 }, async () => {
  const page = await open("pong/");
  await ready(page);
  const wrong = await page.evaluate(async ({ names, files, assets }) => {
    const info = JSON.parse(document.getElementById("game").textContent);
    const { Spec } = await import("/runtime.js"), { makeScreen } = await import("/draw.js");
    const canvas = Object.assign(document.createElement("canvas"), { id: "canvas", width: 200, height: 100 });
    document.body.replaceChildren(canvas);
    const spec = new Spec("/spec.js");
    const screen = await makeScreen(canvas, { ...info.screen, assets });
    screen.size(200, 100, "");
    const pixels = (image) => {
      const c = new OffscreenCanvas(200, 100).getContext("2d", { willReadFrequently: true });
      c.drawImage(image, 0, 0, 200, 100);
      return c.getImageData(0, 0, 200, 100).data;
    };
    const out = [];
    for (const name of names) {
      const game = { name: "Pictures", model: { constants: "", init: "Init", next: "Next", invariants: [], view: "" },
        files: { ...Object.fromEntries(Object.entries(info.files).filter(([f]) => /^(Studio|Grid|Physics|Kit)\.tla$/.test(f))), "Pictures.tla": files["Pictures.tla"].replace("Draw   == ClearBackground(RAYWHITE)", "").replace(/\n={20,}/, `\nDraw == <<ClearBackground(RAYWHITE), Pictures.${name}>>$&`) } };
      const { frame } = await spec.ask("load", { game });
      screen.paint(frame);
      const got = pixels(canvas), image = new Image();   // in the same task as it was drawn, before it is cleared
      image.src = `/docs-of-repo/api/${name}.png`;
      await image.decode();
      const want = pixels(image);
      let n = 0;
      for (let i = 0; i < got.length; i += 4) if ([0, 1, 2].some((k) => Math.abs(got[i + k] - want[i + k]) > 40)) n++;
      if (n > 60) out.push(`${name}: ${n} pixels`);
    }
    return out;
  }, { names, files: { "Pictures.tla": text("docs/api/Pictures.tla") }, assets: Object.fromEntries(["slime.png", "tree.obj"].map((f) => [f, readFileSync(root + "docs/api/" + f).toString("base64")])) });
  assert.deepEqual(wrong, []);
  assert.ok(names.length > 50);
});
