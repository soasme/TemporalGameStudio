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
COPIES = {**{f: f"web/{f}" for f in ("play.js", "runtime.js", "errors.js", "effects.js", "draw.js", "spec.js", "style.css", "pad.css", "icon.svg")},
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


OWN = '      <a href="../new/">Your own</a>'
CHECKS = ("The checker plays a small {{name}} as every possible player at once, looking for one who can break "
          "a rule at the end of the spec.")
RULES_BOX = """    <h2>What to check</h2>
    <p>A configuration, as TLC has them: the rules that must always hold, and the values of any constants.</p>
    <textarea id="cfg" spellcheck="false" autocapitalize="off" autocomplete="off" autocorrect="off" wrap="off" aria-label="The configuration"></textarea>"""


def playground():
    """A page to write a game on, which starts from web/Start.tla."""
    folder, name = "build/playground", "Mygame"
    host.mkdir(folder)
    host.write(f"{folder}/{name}.tla", host.read("web/Start.tla"))
    host.write(f"{folder}/{name}.cfg", "INIT Init\nNEXT Next\nINVARIANT Sensible\n")
    game = Game(f"{folder}/{name}.tla")
    window = game.window
    data = for_page(game, game.model.spec, window)
    data.update({"screen": for_browser(), "touch": [], "pointer": False, "small": data["model"]})
    others = ['      <a href="../new/" aria-current=page>Your own</a>'] + [
        f'      <a href="../{o["name"].lower()}/">{o["name"]}</a>' for o in engine.parse(text("web/games.json"))]
    write("new/index.html", fill(
        text("web/play.html"), title="Write a game in TLA+ · Temporal Game Studio", heading="Your own game",
        say="Write a game here, and share it as a link.", keys="Whatever your spec asks for",
        swipes="Swipes on the picture are arrows, and a tap is the first other key.",
        checks="The checker plays your game as every possible player at once, looking for one who can break a rule.",
        drag="", width=str(window["width"]), height=str(window["height"]), shape=str(window["width"] / window["height"])[:6],
        others="\n".join(others), win_why="",
        win_button=button("win", "Watch the shortest win"), hint=button("hint", "Hint"), undo="Start again", share=button("share", "Share as a link"), cfg=RULES_BOX,
        intro="This is a whole game. Change anything, and it goes on from where it is.",
        more='<a href="https://github.com/soasme/TemporalGameStudio#writing-a-game">How to write a game</a>',
        name=name, json=json(data).replace("</", "<\\/")))


def main():
    for name, path in COPIES.items():
        write(name, host.read(path))
    write("notices.txt", "\n\n".join([f"{n}\n\n{text(f'{VENDOR}/{p}')}" for n, p in NOTICES.items()]))
    write("CNAME", DOMAIN + "\n")
    write(".nojekyll", "")

    playground()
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
            data["win"] = {"model": config.for_browser(config.read(f"examples/{win['cfg']}"))}
        others = [OWN] + [f'      <a href="../{o["name"].lower()}/"{" aria-current=page" if o is g else ""}>{o["name"]}</a>' for o in games]
        write(f"{slug}/index.html", fill(
            text("web/play.html"), say=g["say"], keys=g["keys"], swipes=g["swipes"],
            drag=" drag" if data["pointer"] else "", width=str(window["width"]), height=str(window["height"]),
            shape=str(window["width"] / window["height"])[:6], others="\n".join(others),
            win_button=button("win", win["label"]) if win else "", hint=button("hint", "Hint") if g.get("hint") else "",
            win_why=f'    <p class="why">{win["why"]}</p>' if win else "",
            title=f"{name} in TLA+ · Temporal Game Studio", heading=name, checks=CHECKS, share="", cfg="", undo="Undo them all",
            intro="This is the program. Change it, and the game goes on from where it is.",
            more=f'<a href="https://github.com/soasme/TemporalGameStudio/blob/main/examples/{name}.tla">{name}.tla on GitHub</a>',
            name=name, json=json(data).replace("</", "<\\/")))
        write(f"img/{slug}.gif", host.read(f"docs/img/{name}.gif"))
        menu.append(f'        <li><a href="{slug}/">{name}</a></li>')
        cards.append(f'  <a href="{slug}/"><img src="img/{slug}.gif" alt="" loading="lazy">'
                     f'<div><b>{name}</b><span>{g["say"]}</span></div></a>')
    write("index.html", fill(text("web/index.html"), menu="\n".join(menu), cards="\n".join(cards)))
    print("built site/")


main()
