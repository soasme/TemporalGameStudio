"""Build the web site, where the examples run in the browser, into site/.

    make site

A program for spyc, as it asks the studio itself about the games.
"""
import engine
import host
import library

from studio import config
from studio.cli import for_page
from studio.files import text
from studio.game import Game
from studio.rules import for_browser
from studio.values import json

DOMAIN = "temporalgamestudio.julin.ai"
VENDOR = "build/vendor"
COPIES = {**{f: f"web/{f}" for f in ("play.js", "runtime.js", "draw.js", "spec.js", "style.css", "pad.css", "icon.svg")},
          "vendor/manyan/manyan.mjs": f"{VENDOR}/manyan/manyan.mjs",
          "vendor/manyan/manyan.wasm": f"{VENDOR}/manyan/manyan.wasm",
          **{f"vendor/raylib/{f}": f"{VENDOR}/raylib/{f}"
             for f in ("raylib.js", "raylib.wasm", "raylib_emscripten.js", "raylib_wc.js")},
          **{f"fonts/{f}.woff2": f"{VENDOR}/fonts/{f}.woff2" for f in ("stix", "stix-italic", "stix-bold", "fira")}}
NOTICES = {"Manyan": "manyan/LICENSE", "raylib-wasm": "raylib/LICENSE", "raylib": "raylib/LICENSE.raylib",
           "STIX Two Text": "fonts/LICENSE.stix", "Fira Code": "fonts/LICENSE.fira"}


def write(name, content):
    path = f"site/{name}"
    host.mkdir(path.rpartition("/")[0])
    host.write(path, content)


def fill(template, **parts):
    for k, v in parts.items():
        template = template.replace("{{" + k + "}}", v)
    return template


def button(id, label):
    return f'      <button id="{id}">{label}</button>'


def main():
    for name, path in COPIES.items():
        write(name, host.read(path))
    write("notices.txt", "\n\n".join([f"{n}\n\n{text(f'{VENDOR}/{p}')}" for n, p in NOTICES.items()]))
    write("CNAME", DOMAIN + "\n")
    write(".nojekyll", "")

    games, menu, cards = engine.parse(text("web/games.json")), [], []
    for g in games:
        name, slug, spec, win = g["name"], g["name"].lower(), f"examples/{g['name']}.tla", g.get("win")
        game = Game(spec)
        window = game.window
        data = for_page(game, game.model.spec, window)
        data["screen"] = for_browser()
        data["touch"] = g["touch"]
        data["pointer"] = name == "Life"
        data["small"] = config.for_browser(config.read(f"examples/{name}.cfg"))
        if win:
            data["files"][win["cfg"]] = text(f"examples/{win['cfg']}")
            data["win"] = {"cfg": win["cfg"], "model": config.for_browser(config.read(f"examples/{win['cfg']}"))}
        others = [f'      <a href="../{o["name"].lower()}/"{" aria-current=page" if o is g else ""}>{o["name"]}</a>' for o in games]
        write(f"{slug}/index.html", fill(
            text("web/play.html"), say=g["say"], keys=g["keys"], swipes=g["swipes"],
            drag=" drag" if data["pointer"] else "", width=str(window["width"]), height=str(window["height"]),
            shape=str(window["width"] / window["height"])[:6], others="\n".join(others),
            win_button=button("win", win["label"]) if win else "",
            win_why=f'    <p class="why">{win["why"]}</p>' if win else "",
            name=name, json=json(data).replace("</", "<\\/")))
        write(f"img/{slug}.gif", host.read(f"docs/img/{name}.gif"))
        menu.append(f'        <li><a href="{slug}/">{name}</a></li>')
        cards.append(f'  <a href="{slug}/"><img src="img/{slug}.gif" alt="" loading="lazy">'
                     f'<div><b>{name}</b><span>{g["say"]}</span></div></a>')
    write("index.html", fill(text("web/index.html"), menu="\n".join(menu), cards="\n".join(cards)))
    print("built site/")


main()
