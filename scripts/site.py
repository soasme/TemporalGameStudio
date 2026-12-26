"""Build the web site, where the examples run in the browser, into site/.

    (cd web && npm ci) && python scripts/site.py
"""
import html
import json
import os
import re
import shutil

from temporal_game_studio import config
from temporal_game_studio.game import KEYS, Game
from temporal_game_studio.model import LIBRARY
from temporal_game_studio.rules import PALETTE, RULES
from temporal_game_studio.values import fmt

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
WEB, OUT, EXAMPLES = (os.path.join(ROOT, d) for d in ("web", "site", "examples"))
PACKAGES = os.path.join(WEB, "node_modules")
FONTS = {"stix": "@fontsource/stix-two-text/files/stix-two-text-latin-400-normal.woff2",
         "stix-italic": "@fontsource/stix-two-text/files/stix-two-text-latin-400-italic.woff2",
         "stix-bold": "@fontsource/stix-two-text/files/stix-two-text-latin-600-normal.woff2",
         "fira": "@fontsource/fira-code/files/fira-code-latin-400-normal.woff2"}
LICENCES = {"Manyan": "@soasme/manyan", "raylib-wasm, which contains raylib (zlib licence, Ramon Santamaria)": "raylib-wasm",
            "STIX Two Text": "@fontsource/stix-two-text", "Fira Code": "@fontsource/fira-code"}


def read(*path):
    with open(os.path.join(*path), encoding="utf-8") as f:
        return f.read()


def write(text, *path):
    path = os.path.join(OUT, *path)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8") as f:
        f.write(text)


def fill(template, **parts):
    return re.sub(r"\{\{(\w+)\}\}", lambda m: parts[m[1]], template)


def constant(v):
    if type(v) is frozenset:
        return "{" + ", ".join(sorted(map(constant, v))) + "}"
    return str(v) if isinstance(v, config.ModelValue) else fmt(v)


def model(cfg):
    """What the browser's root module needs to know of a .cfg file."""
    return {"constants": "\n".join([f"{k} = {constant(v)}" for k, v in cfg["constants"].items()]
                                   + [f"{k} <- {v}" for k, v in cfg["replace"].items()]),
            "invariants": cfg["invariants"], "init": cfg["init"][0], "next": cfg["next"][0]}


def main():
    shutil.rmtree(OUT, ignore_errors=True)
    for f in ("play.js", "draw.js", "spec.js", "style.css", "icon.svg"):
        write(read(WEB, f), f)
    for package, names, to in (("@soasme/manyan", ("manyan.mjs", "manyan.wasm"), "manyan"),
                               ("raylib-wasm/docs/raylib", ("raylib.js", "raylib.wasm", "raylib_emscripten.js", "raylib_wc.js"), "raylib")):
        os.makedirs(os.path.join(OUT, "vendor", to))
        for n in names:
            shutil.copyfile(os.path.join(PACKAGES, package, n), os.path.join(OUT, "vendor", to, n))
    os.makedirs(os.path.join(OUT, "fonts"))
    for name, path in FONTS.items():
        shutil.copyfile(os.path.join(PACKAGES, path), os.path.join(OUT, "fonts", name + ".woff2"))
    write("\n\n".join(f"{n}\n\n{read(PACKAGES, p, 'LICENSE')}" for n, p in LICENCES.items()), "notices.txt")
    write(json.dumps({"rules": {k: spec for k, (_, spec) in RULES.items()}, "colors": PALETTE}), "rules.json")
    write("", ".nojekyll")

    games = json.loads(read(WEB, "games.json"))
    menu, cards = [], []
    for g in games:
        name, slug = g["name"], g["name"].lower()
        spec, say = os.path.join(EXAMPLES, name + ".tla"), html.escape(g["say"])
        window = Game(spec).window
        files = {f: read(EXAMPLES, f) for f in sorted(os.listdir(EXAMPLES))
                 if f.startswith(name + ".") and f.endswith((".tla", ".cfg"))}
        files["Studio.tla"] = read(LIBRARY, "Studio.tla")
        win = g.get("win")
        data = {"name": name, "files": files, "keyNames": KEYS, "drag": g.get("drag", False),
                "model": model(config.for_play(spec)), "small": model(config.read(os.path.join(EXAMPLES, name + ".cfg"))),
                "win": win and {"cfg": win["cfg"], "model": model(config.read(os.path.join(EXAMPLES, win["cfg"])))}}
        write(fill(
            read(WEB, "play.html"), name=name, say=say, keys=html.escape(g["keys"]), drag=" drag" if g.get("drag") else "",
            width=str(window["width"]), height=str(window["height"]), shape=f"{window['width'] / window['height']:.4f}",
            others="\n".join(f'      <a href="../{o["name"].lower()}/"{" aria-current=page" if o is g else ""}>{o["name"]}</a>' for o in games),
            touch="\n".join(f'      <button data-key="{k}"{" class=arrow" if len(label) == 1 else ""} aria-label="{k}">{label}</button>'
                            for k, label in g["touch"]),
            win_button=f'      <button id="win">{html.escape(win["label"])}</button>' if win else "",
            win_why=f'    <p class="why">{html.escape(win["why"])}</p>' if win else "",
            json=json.dumps(data).replace("</", "<\\/")), slug, "index.html")
        os.makedirs(os.path.join(OUT, "img"), exist_ok=True)
        shutil.copyfile(os.path.join(ROOT, "docs", "img", name + ".gif"), os.path.join(OUT, "img", slug + ".gif"))
        menu.append(f'        <li><a href="{slug}/">{name}</a></li>')
        cards.append(f'  <a href="{slug}/"><img src="img/{slug}.gif" alt="" loading="lazy"><div><b>{name}</b><span>{say}</span></div></a>')
    write(fill(read(WEB, "index.html"), menu="\n".join(menu), cards="\n".join(cards)), "index.html")
    print(f"built {os.path.relpath(OUT)}")


if __name__ == "__main__":
    main()
