"""What the pages in docs/ say is so: their code runs, and their links lead somewhere."""
import host

import markdown
from helpers import write
from studio.files import text
from studio.game import Game, RandomPlayer

GUIDE = text("docs/guide.md")


def code(start):
    """The piece of the guide's TLA+ that begins like this."""
    for part in GUIDE.split("```tla\n")[1:]:
        body = part.partition("\n```")[0]
        if body.startswith(start):
            return body
    raise AssertionError(f"the guide has no code that begins with {start}")


def plays(body, extends="", files=None, ticks=50):
    spec = write(body, **(files or {}))
    host.write(spec, text(spec).replace("EXTENDS Studio", "EXTENDS Studio" + extends))
    g, player = Game(spec, None, 1), RandomPlayer(2)
    for _ in range(ticks):
        g.tick(**player())
        assert g.draw() is not None
        g.sound()
    return g


def test_levels():
    g = plays("VARIABLE man\n" + code("Level ==") + "\nNext == \\E keys \\in KeysPressed(DOMAIN Toward) : Walk(keys)", ", Grid")
    assert g.model.eval(g.step, "man \\notin Walls /\\ man \\in Reachable({<<2, 2>>}, CellsWith(Level, {\" \", \"@\", \"*\"}))") is True


def test_tiles():
    start = GUIDE.index("`DrawTiles(") + 1
    call = GUIDE[start:GUIDE.index("`", start)]
    slime = host.read("docs/api/slime.png")
    g = plays("VARIABLE n\nInit == n = 0\nNext == n' = 1\n" + code("Level ==").partition("\n\n")[0] + f"\nDraw == {call}", ", Grid", {"tiles_png": slime})
    assert len(g.draw()) == 28 and g.draw()[0][0] == "DrawTextureRec"


def test_jumping():
    g = plays("VARIABLES man, v\nSolids == {Rectangle(0, 100, 300, 20), Rectangle(100, 60, 20, 40)}\nInit == man = Rectangle(10, 80, 20, 20) /\\ v = 0\n"
              + code("Tick(keys) ==") + '\nNext == \\E keys \\in KeysDown({"left", "right", "up"}) : Tick(keys)\nDraw == {DrawRectangleRec(man, RED)}',
              ", Physics", ticks=0)
    tops = []
    for _ in range(40):
        g.tick(held=["up", "right"])
        tops.append(g.state["man"]["y"])
    assert min(tops) < 50 and g.state["man"]["x"] > 100, "he jumps over the wall"


def test_effects_and_cameras():
    plays('VARIABLES x, y, lives, score\nInit == x = 1 /\\ y = 1 /\\ lives = 3 /\\ score = 0\nNext == x\' = x + 1 /\\ y\' = y /\\ lives\' = lives /\\ score\' = score + 1\n'
          'Walk(n) == DrawPixel(n, n, RED)\n' + code("Draw == <<\n    ClearBackground(BLACK)"))
    g = plays("VARIABLES man, score\nWorldW == 2000\nWorld == {DrawRectangle(5, 5, 9, 9, RED)}\nInit == man = Rectangle(1000, 0, 9, 9) /\\ score = 0\n"
              "Next == UNCHANGED <<man, score>>\n" + code("View(frame) =="))
    assert g.draw()[1] == ["BeginMode2D", {"offset": [0, 0], "target": [680, 0], "rotation": 0, "zoom": 100}]
    g = plays("VARIABLES x, y\nInit == x = 1 /\\ y = 2\nNext == UNCHANGED <<x, y>>\n" + code("Run ==") + "\nDraw == Run", files={"cat_png": host.read("docs/api/slime.png")})
    assert g.draw()[0][0] == "Animation"


def test_the_readme():
    source = text("README.md")
    hello = source.split("```tla\n")[1].partition("\n```")[0]
    spec = write("")
    host.write(spec.replace("G.tla", "Hello.tla"), hello)
    g = Game(spec.replace("G.tla", "Hello.tla"))
    g.tick(held=["right"])
    assert g.state == {"x": 304}


def test_links():
    pages = {"README.md": "", "ROADMAP.md": "", **{f"docs/{f}": "docs/" for f in host.listdir("docs") if f.endswith(".md")}}
    anchors = {p: {markdown.anchor(line.lstrip("# ")) for line in text(p).split("\n") if line.startswith("#")} for p in pages}
    seen = 0

    def follow(target):
        nonlocal seen
        if "://" in target:
            return target
        path, _, at = target.partition("#")
        full = page if not path else pages[page] + path
        while "docs/../" in full:
            full = full.replace("docs/../", "")
        assert host.exists(full) or host.listdir(full), f"{page}: {target}"
        if at:
            assert at in anchors[full], f"{page}: {target}"
        seen += 1
        return target
    for page in pages:
        markdown.html(text(page), follow)
    assert seen > 150, seen


def test_markdown():
    def same(source, want):
        got = markdown.html(source, lambda t: t.upper())
        assert got == want, got
    same("# A `b` <c>", '<h1 id="a-b-c">A <code>b</code> &lt;c&gt;</h1>')
    same("one *two* **three**\nfour", "<p>one <em>two</em> <b>three</b> four</p>")
    same("[a b](x.md) ![p](q.png) x[1]", '<p><a href="X.MD">a b</a> <img src="Q.PNG" alt="p" loading="lazy"> x[1]</p>')
    same("- a\n  b\n- c", "<ul><li>a b</li><li>c</li></ul>")
    same("1. a\n   b\n2. *c*\n\n3 of them", "<ol><li>a b</li><li><em>c</em></li></ol>\n<p>3 of them</p>")
    same("| | x |\n|-|-|\n| `a | b` | <<1>> |", '<div class="scroll"><table><thead><tr><th></th><th>x</th></tr></thead><tbody><tr><td><code>a | b</code></td><td>&lt;&lt;1&gt;&gt;</td></tr></tbody></table></div>')
    same("```sh\na < b\n```", '<pre class="listing sh" tabindex="0">a &lt; b</pre>')
    same("    x\n\n    y", '<pre class="listing" tabindex="0">x\n\ny</pre>')
    same("5 * 3 * 2 \\* c &lt;", "<p>5 * 3 * 2 * c &lt;</p>")


def test_music_and_what_is_kept():
    ogg = b"OggS"
    g = plays('VARIABLES phase, paused\nInit == phase = "menu" /\\ paused = FALSE\nNext == phase\' = "cave" /\\ paused\' = TRUE\nDraw == <<>>\n' + code("Music =="),
              files={"theme_ogg": ogg, "cave_ogg": ogg}, ticks=1)
    assert g.music() == [["PlayMusicStream", "cave.ogg"], ["SetMusicVolume", "cave.ogg", 20]]


def test_in_space():
    g = plays("VARIABLE man\nWalls == {<<1, 1>>, <<2, 3>>}\nInit == man = <<3, 3>>\nNext == UNCHANGED man\n" + code("At(c, up) =="))
    assert [c[0] for c in g.draw()] == ["ClearBackground", "BeginMode3D", "DrawPlane", "DrawCube", "DrawCube", "Smooth", "EndMode3D", "DrawText"]


def test_pictures_without_files():
    g = plays("VARIABLES x, y\nInit == x = 5 /\\ y = 5\nNext == UNCHANGED <<x, y>>\n" + code("Ghost =="))
    assert g.draw()[0][:1] + g.draw()[0][2:5] == ["DrawPixels", 5, 5, 6]
