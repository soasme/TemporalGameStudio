"""Build the web site, where the examples run in the browser, into site/.

    make site

A program for spyc, as it asks the studio itself about the games.
"""
import engine
import host
import library
import markdown
import recipes

from studio import config
from studio.cli import for_page, started
from studio.files import text
from studio.game import Game
from studio.rules import for_browser
from studio.values import json

DOMAIN = "temporalgamestudio.julin.ai"
VENDOR = "build/vendor"
COPIES = {**{f: f"web/{f}" for f in ("play.js", "editor.js", "runtime.js", "errors.js", "graph.js", "tune.js", "share.js", "player.js", "effects.js", "sound.js", "solids.js", "draw.js", "spec.js", "style.css", "pad.css", "icon.svg", "find.js", "seek.js")},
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


def quoted(s):
    """Text for an attribute."""
    return s.replace("&", "&amp;").replace('"', "&quot;").replace("<", "&lt;")


def preview(path, title, say, image="img/templates/platformer.png"):
    """What a link to the page shows, where one is sent to someone."""
    tags = {"type": "website", "site_name": "Temporal Game Studio", "url": f"https://{DOMAIN}/{path}", "title": title, "description": say}
    if image:
        tags["image"] = f"https://{DOMAIN}/{image}"
    return "\n".join([f'<meta property="og:{k}" content="{quoted(v)}">' for k, v in tags.items()]
                     + [f'<meta name="twitter:card" content="{"summary_large_image" if image else "summary"}">'])


def opening(source):
    """The first paragraph of a page of Markdown, without its marks."""
    lines = source.split("\n")
    start = next(i for i, x in enumerate(lines) if x[:1].isalpha())
    words = " ".join(lines[start:lines.index("", start)]).replace("*", "").replace("`", "")
    while "](" in words:   # a link: keep its words
        head, _, tail = words.partition("](")
        at = head.rindex("[")
        words = head[:at] + head[at + 1:] + tail.partition(")")[2]
    return words


def button(id, label):
    return f'      <button id="{id}">{label}</button>'


OWN = '      <a href="../new/">Your own</a>'
CHECKS = ("The checker plays a small {{name}} as every possible player at once, looking for one who can break "
          "a rule at the end of the spec.")
RULES_BOX = """    <h2>What to check</h2>
    <p>A configuration, as TLC has them: the rules that must always hold, and the values of any constants.</p>
    <textarea id="cfg" spellcheck="false" autocapitalize="off" autocomplete="off" autocorrect="off" wrap="off" aria-label="The configuration"></textarea>
    <h2>What to play with</h2>
    <p>The constants again, with larger values, if the world to play in is to be larger than the one to check. It may be empty.</p>
    <textarea id="big" spellcheck="false" autocapitalize="off" autocomplete="off" autocorrect="off" wrap="off" aria-label="The constants to play with"></textarea>"""
KINDS = {"stars": "Catch the stars", "platformer": "Platformer", "shooter": "Shooter", "maze": "Maze in 3D", "space": "Ball in 3D", "runner": "Endless runner",
         "puzzle": "Puzzle", "board": "Board game", "cards": "Card game", "story": "Story", "defence": "Tower defence", "stealth": "Stealth",
         "causeway": "Connection game"}

WORDS = {"platformer": "platformer", "shooter": "shooter", "maze": "maze", "space": "3D world", "runner": "runner", "puzzle": "puzzle",
         "board": "board game", "cards": "card game", "story": "story", "defence": "tower defence", "stealth": "stealth",
         "causeway": "connection game"}


def templates(name, first):
    """The templates of the playground, by name: {tla, cfg, big}."""
    out = {"stars": first}
    for kind in KINDS:
        if kind != "stars":
            files = started(kind, name)
            out[kind] = {"tla": files[f"{name}.tla"], "cfg": files[f"{name}.cfg"], "big": files.get(f"{name}.play.cfg", "")}
    assert len(out) == len(library.TEMPLATES) + 1, "a kind has no name"
    return out


def playground():
    """A page to write a game on, which starts from web/Start.tla."""
    folder, name = "build/playground", "Mygame"
    host.mkdir(folder)
    host.write(f"{folder}/{name}.tla", host.read("web/Start.tla"))
    host.write(f"{folder}/{name}.cfg", "INIT Init\nNEXT Next\nINVARIANT Sensible\n")
    game = Game(f"{folder}/{name}.tla")
    window = game.window
    data = for_page(game, game.model.spec, window)
    data.update({"screen": for_browser(), "touch": [], "pointer": False, "small": data["model"], "big": "",
                 "templates": templates(name, {"tla": text("web/Start.tla"), "cfg": data["files"][f"{name}.cfg"], "big": ""})})
    others = ['      <a href="../new/" aria-current=page>Your own</a>'] + [
        f'      <a href="../{o["name"].lower()}/">{o["name"]}</a>' for o in engine.parse(text("web/games.json"))]
    write("new/index.html", fill(
        text("web/play.html"), title="Write a game in TLA+ · Temporal Game Studio", heading="Your own game",
        preview=preview("new/", "Make a game in your browser", "Write its rules, play it at once, and send it to a friend as a link. Nothing to install."),
        say="Write a game here, and share it as a link.", keys="Whatever your spec asks for",
        swipes="Swipes on the picture are arrows, and a tap is the first other key.",
        checks="The checker plays your game as every possible player at once, looking for one who can break a rule.",
        drag="", width=str(window["width"]), height=str(window["height"]), shape=str(window["width"] / window["height"])[:6],
        others="\n".join(others), win_why="",
        win_button=button("win", "Watch the shortest win"), hint=button("hint", "Hint"), undo="Start again", share=button("send", "Send it to a player") + "\n" + button("share", "Share it with its rules"), cfg=RULES_BOX,
        intro="This is a whole game. Change anything, and it goes on from where it is.",
        kinds='    <p class="kinds"><label for="template">Template</label> <select id="template">' + "".join([f'<option value="{k}">{t}</option>' for k, t in KINDS.items()]) + '<optgroup id="mine" label="Written here" hidden></optgroup></select></p>',
        more='<a href="../docs/tutorial/">Tutorial</a>, <a href="../docs/guide/">how to write a game</a>, <a href="../docs/reference/">reference</a>',
        name=name, json=json(data).replace("</", "<\\/")))

    # A page for players, with the game that the link holds.
    player = text("web/player.html").replace("{{pad.css}}", text("web/pad.css"), 1).replace("{{title}}</title>", "A game</title>\n" + preview("play/", "A game to play", "Somebody made this game, and sent it to you. It plays here, on a phone too.", None), 1)
    player = "".join([line for line in player.splitlines(True) if not any(f"{{{{{n}}}}}" in line for n in ("manyan.wasm", "raylib.wasm", "worker"))])
    data["touch"] = []
    write("play/index.html", player.replace("{{main}}", 'import "../player.js";', 1).replace("{{game}}", json(data).replace("</", "<\\/"), 1))


REPO = "https://github.com/soasme/TemporalGameStudio/blob/main"
PAGES = {"README": "Documentation", "prototyping": "Prototyping", "tutorial": "Tutorial", "templates": "Templates", "guide": "Writing a game",
         "recipes": "Small pieces", "assistant": "With an assistant", "tla": "The language", "reference": "Reference", "testing": "Testing", "help": "Help", "commands": "Commands"}

SAYS = {"README": "How to make a game by writing its rules: a tutorial, a guide, recipes, and a reference.",
        "commands": "What tgstudio can do, with every option: new, run, check, test, solve, explore, levels, compare, build, replay and sim."}


def documentation():
    """docs/*.md, as pages under /docs/."""
    for name, title in PAGES.items():
        home = name == "README"
        up = "../" if home else "../../"

        def link(target):
            page, hash_, at = target.partition("#")
            if "://" in target or not page:
                return target
            if page.endswith(".md") and page[:-3] in PAGES:
                return ("" if home else "../") + ("" if page == "README.md" else page[:-3] + "/") + hash_ + at
            if page.startswith(("api/", "img/")):
                return ("" if home else "../") + page
            return REPO + "/" + page[3:] if page.startswith("../") else f"{REPO}/docs/{page}"
        source = text(f"docs/{name}.md")
        others = [f'      <a href="{link(p + ".md") or "./"}"{" aria-current=page" if p == name else ""}>{t}</a>' for p, t in PAGES.items()]
        say = SAYS.get(name) or opening(source)
        write(f"docs/{'' if home else name + '/'}index.html", fill(
            text("web/doc.html"), title=title, say=quoted(say), up=up, others="\n".join(others),
            source=f"{REPO}/docs/{name}.md", preview=preview(f"docs/{'' if home else name + '/'}", f"{title} · Temporal Game Studio", say), script=f'<script type="module" src="{up}find.js"></script>\n' if name == "reference" else "",
            body=markdown.html(source, link)))
    for f in host.listdir("docs/api"):
        if f.endswith(".png"):
            write(f"docs/api/{f}", host.read(f"docs/api/{f}"))
    for f in host.listdir("docs/img/templates"):
        write(f"docs/img/templates/{f}", host.read(f"docs/img/templates/{f}"))


TASTE = ("coyote-time", "a-hand-like-a-fan", "a-pattern-of-shots", "a-marble-on-a-tray", "a-wheel-of-choices", "as-loud-as-it-was-great")   # on the front page


def inline(s):
    return markdown.inline(s.replace("\n", " "), lambda to: to)


def cookbook():
    """The recipes: a page of all of them, and one for each, to play."""
    folder, book = "build/recipes", recipes.chapters()
    host.mkdir(folder)
    write("library.json", json(dict(library.MODULES)))
    every = [r for c in book for r in c.recipes]
    listed, sections = [], []
    for at, r in enumerate(every):
        host.write(f"{folder}/{r.module}.tla", r.source)
        host.write(f"{folder}/{r.module}.cfg", r.cfg)
        game = Game(f"{folder}/{r.module}.tla")
        window = game.window
        data = for_page(game, game.model.spec, window)
        for f in library.MODULES:
            del data["files"][f]
        data.update({"library": True, "screen": for_browser(), "small": data["model"], "pointer": "MousePosition" in r.source, "touch": []})   # which play.js finds
        after, never = every[(at + 1) % len(every)], [c for c in r.claims if c.startswith("Never")]
        claims = " and ".join([f"<code>{c}</code>" for c in r.claims])
        claim = f"The last lines claim {claims}. The checker plays as every possible player at once, looking for one who can break {'it' if len(r.claims) == 1 else 'them'}." + (
            " Then choose Without and check again: it shows you the play that does." if never and r.switch else "")
        write(f"recipes/{r.slug}.tla", r.source)
        write(f"recipes/{r.slug}/index.html", fill(
            text("web/recipe.html"), title=f"{r.name} · Recipes · Temporal Game Studio", about=quoted(f"{r.feel} {r.how}"), feel=inline(r.feel), how=inline(r.how),
            preview=preview(f"recipes/{r.slug}/", r.name, r.feel, f"img/recipes/{r.slug}.png"), chapter=r.chapter.slug, chaptername=r.chapter.name,
            before=every[at - 1].slug, after=after.slug, aftername=after.name, name=r.name, slug=r.slug, module=r.module,
            switch='    <div class="switch" role="group" aria-label="With or without it">\n      <button id="without" aria-pressed="false">Without</button>\n      <button id="with" aria-pressed="true">With</button>\n    </div>' if r.switch else "",
            also=f'    <p class="also">Also known as {quoted(r.also)}.</p>' if r.also else "", checkable="" if r.claims else " hidden", claim=f"    <p>{claim}</p>",
            win_button=button("win", "Watch the shortest win") if "\nWon ==" in r.body and not data["pointer"] else "",
            drag=" drag" if data["pointer"] else "", width=str(window["width"]), height=str(window["height"]), shape=str(window["width"] / window["height"])[:6],
            json=json(data).replace("</", "<\\/")))
        write(f"img/recipes/{r.slug}.png", host.read(f"docs/img/recipes/{r.slug}.png"))
        listed.append({"name": r.name, "slug": r.slug, "chapter": r.chapter.name, "feel": r.feel, "how": r.how, "also": r.also.split(", "), "with_and_without": r.switch, "claims": r.claims,
                       "page": f"https://{DOMAIN}/recipes/{r.slug}/", "source": f"https://{DOMAIN}/recipes/{r.slug}.tla"})
    for c in book:
        cards = "\n".join([f'  <a class="card" href="{r.slug}/"><img src="../img/recipes/{r.slug}.png" alt="" loading="lazy" width="640" height="360"><b>{r.name}</b><span>{inline(r.feel)}</span><small>{quoted(r.also)}</small></a>' for r in c.recipes])
        sections.append(f'<section id="{c.slug}">\n<h2>{c.name}</h2>\n<p>{inline(c.say)}</p>\n<div class="cards">\n{cards}\n</div>\n</section>')
    write("recipes/recipes.json", json(listed))
    say = f"{len(every)} tricks and mechanics, from coyote time to a deck of cards. Each is a small game: play it with and without, turn its numbers, and change its rules."
    write("recipes/index.html", fill(
        text("web/recipes.html"), count=str(len(every)), say=say, preview=preview("recipes/", f"{len(every)} recipes for games that feel good", say, "img/recipes/as-loud-as-it-was-great.png"),
        switches=str(len([r for r in every if r.switch])), claims=str(len([r for r in every if r.claims])),
        chapters="\n".join([f'  <a href="#{c.slug}">{c.name}</a>' for c in book]), sections="\n".join(sections)))
    return every


def main():
    for name, path in COPIES.items():
        write(name, host.read(path))
    write("notices.txt", "\n\n".join([f"{n}\n\n{text(f'{VENDOR}/{p}')}" for n, p in NOTICES.items()]))
    write("CNAME", DOMAIN + "\n")
    write(".nojekyll", "")
    write("404.html", host.read("web/404.html"))

    write("llms.txt", host.read("docs/llms.txt"))
    playground()
    documentation()
    every = cookbook()
    games, cards = engine.parse(text("web/games.json")), []
    for g in games:
        name, slug, spec, win = g["name"], g["name"].lower(), f"examples/{g['name']}.tla", g.get("win")
        game = Game(spec)
        window = game.window
        data = for_page(game, game.model.spec, window)
        data["screen"] = for_browser()
        data["touch"] = g["touch"]
        data["pointer"] = "MousePosition" in text(f"examples/{name}.tla")   # a finger is the mouse
        data["small"] = config.for_browser(config.read(f"examples/{g.get('small', name + '.cfg')}"))
        if g.get("small"):
            data["check"] = g["small"]
            data["files"][g["small"]] = text(f"examples/{g['small']}")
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
            title=f"{name} in TLA+ · Temporal Game Studio", heading=name,
            preview=preview(f"{slug}/", f"Play {name}", f'{g["say"]} Then change its rules, and go on playing.', f"img/{slug}.gif"), checks=CHECKS, share="", cfg="", kinds="", undo="Undo them all",
            intro="This is the program. Change it, and the game goes on from where it is.",
            more=f'<a href="https://github.com/soasme/TemporalGameStudio/blob/main/examples/{name}.tla">{name}.tla on GitHub</a>',
            name=name, json=json(data).replace("</", "<\\/")))
        write(f"img/{slug}.gif", host.read(f"docs/img/{name}.gif"))
        cards.append(f'  <a href="{slug}/"><img src="img/{slug}.gif" alt="" loading="lazy">'
                     f'<div><b>{name}</b><span>{g["say"]}</span></div></a>')
    links = {k: (f"new/?template={k}", t, WORDS[k]) for k, t in KINDS.items() if k != "stars"}
    for k in links:
        write(f"img/templates/{k}.png", host.read(f"docs/img/templates/{k}.png"))
    write("index.html", fill(
        text("web/index.html"), recipes=str(len(every)), taste="\n".join([f'    <a href="recipes/{r.slug}/"><img src="img/recipes/{r.slug}.png" alt="" loading="lazy">{r.name}</a>' for r in every if r.slug in TASTE]), preview=preview("", "Prototype a game by writing its rules",
                                                "Say what can happen, and play it at once. Change a rule while you play. Then ask: can it be won, can it be broken, can a player get stuck?"), cards="\n".join(cards), kinds="\n".join([f'        <li><a href="{to}">{word}</a></li>' for to, _, word in links.values()]),
        kindcards="\n".join([f'    <a href="{to}"><img src="img/templates/{k}.png" alt="" loading="lazy">{title}</a>' for k, (to, title, _) in links.items()])))
    print("built site/")


main()
