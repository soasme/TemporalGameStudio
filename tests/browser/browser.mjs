// The site, served, and opened in Chromium. npm install -g playwright && npx playwright install chromium
import { createReadStream, existsSync } from "node:fs";
import { createServer } from "node:http";
import { createRequire } from "node:module";
import { extname, join } from "node:path";
import { fileURLToPath } from "node:url";

const { chromium, devices } = createRequire(import.meta.url)("playwright");
export const root = fileURLToPath(new URL("../../", import.meta.url));
const TYPES = { ".html": "text/html", ".js": "text/javascript", ".mjs": "text/javascript", ".css": "text/css", ".wasm": "application/wasm", ".png": "image/png", ".gif": "image/gif", ".svg": "image/svg+xml", ".woff2": "font/woff2" };
const inside = (path) => path.startsWith("/docs-of-repo/") ? join(root, path.replace("/docs-of-repo/", "docs/")) : join(root, "site", path);
const server = createServer((req, res) => {
  let path = decodeURIComponent(new URL(req.url, "http://x").pathname);
  if (path.endsWith("/")) path += "index.html";
  const file = inside(path);
  if (path.includes("..") || !existsSync(file)) return res.writeHead(404).end();
  res.writeHead(200, { "content-type": TYPES[extname(file)] ?? "text/plain" });
  createReadStream(file).pipe(res);
});
await new Promise((r) => server.listen(0, "127.0.0.1", r));
export const url = `http://127.0.0.1:${server.address().port}/`;
export const browser = await chromium.launch({ executablePath: process.env.CHROMIUM, args: ["--use-gl=swiftshader", "--enable-webgl", "--ignore-gpu-blocklist"] });
const { defaultBrowserType, ...iphone } = devices["iPhone 13"];
export { iphone };

/** A page that fails the test when a script on it does. `slug` is under the site, or a whole URL. */
export async function open(slug, options = { viewport: { width: 1200, height: 900 } }) {
  const page = await (await browser.newContext(options)).newPage();
  page.wrong = [];
  page.on("pageerror", (e) => page.wrong.push(String(e)));
  page.on("console", (m) => m.type() === "error" && page.wrong.push(m.text()));
  await page.goto(slug.includes("://") ? slug : url + slug);
  return page;
}
export const ready = (page) => page.waitForFunction(() => document.getElementById("start").textContent === "Play", null, { timeout: 30000 });
export const state = (page) => page.evaluate(() => document.getElementById("state").textContent);
export async function close() { await browser.close(); server.close(); }
