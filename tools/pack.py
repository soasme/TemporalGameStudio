"""Write what tgstudio carries inside it as modules, for spyc to bundle:

    spy tools/pack.py library FILE...   the modules a game can extend, and the starting games
    spy tools/pack.py player        the page that `tgstudio build --html` fills in

The page is one file that works from a disk or any web site, so the scripts
and the WebAssembly are all inside it.
"""
import sys

DIGITS = b"ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"


def text(path):
    return open(path, encoding="utf-8").read()


def base64(path):
    data = open(path, "rb").read()
    n = len(data)
    data += bytes(-n % 3)
    pairs = [DIGITS[i >> 6:(i >> 6) + 1] + DIGITS[i & 63:(i & 63) + 1] for i in range(4096)]
    out = []
    for i in range(0, len(data), 3):
        out.append(pairs[data[i] << 4 | data[i + 1] >> 4])
        out.append(pairs[(data[i + 1] & 15) << 8 | data[i + 2]])
    s = b"".join(out).decode()
    pad = -n % 3
    return s[:len(s) - pad] + "=" * pad


def without(source, *lines):
    """The source with these lines, each there once, taken out."""
    for line in lines:
        assert source.count(line) == 1, (source.count(line), line)
        source = source.replace(line, "")
    return source


def script(source):
    """Source that can stand in a <script>."""
    return source.replace("</script", "<\\/script").replace("<!--", "<\\!--")


def player():
    vendor = "build/vendor/"
    errors = text("web/errors.js").replace("\nexport ", "\n")
    graph = text("web/graph.js").replace("\nexport ", "\n")
    worker = (without(text(vendor + "manyan/manyan.mjs"), "export default Module;")
              + "\nconst createManyan = Module;\n"
              + errors + graph + without(text("web/spec.js"), 'import createManyan from "./vendor/manyan/manyan.mjs";',
                                 'import { explain } from "./errors.js";', 'import { levels, survey } from "./graph.js";'))
    # A page opened from a disk may only have a classic Worker, not a module.
    worker = worker.replace("import.meta.url", "self.location.href")
    raylib = without(text(vendor + "raylib/raylib_emscripten.js"), "export default Module;")
    wrapper = without(
        text(vendor + "raylib/raylib.js"), "import Module from './raylib_emscripten.js'",
        "import RaylibComponent from './raylib_wc.js'", "export { RaylibComponent, Module }", "export default raylib_run",
        "document.addEventListener('DOMContentLoaded', () => {\n"
        "  window.customElements.define('raylib-game', RaylibComponent)\n})\n")
    wrapper = wrapper.replace("export async function raylib_run", "async function raylib_run") \
                     .replace("export function raylib_run_string", "function raylib_run_string")
    effects = text("web/effects.js").replace("\nexport ", "\n")
    drawing = without(text("web/draw.js"), 'import raylib_run from "./vendor/raylib/raylib.js";',
                      'import { Stage } from "./effects.js";',
                      'import { makeSolids } from "./solids.js";', 'import { decode } from "./sound.js";').replace("\nexport ", "\n")
    solids = text("web/solids.js").replace("\nexport ", "\n")
    sound = text("web/sound.js").replace("\nexport ", "\n")
    runtime = text("web/runtime.js").replace("\nexport ", "\n") + text("web/share.js").replace("\nexport ", "\n")
    main = without(text("web/player.js"), 'import { makeScreen } from "./draw.js";',
                   'import { Input, Kept, Spec, keysOf, tell } from "./runtime.js";', 'import { handOver, packPlay, toPlay, unpack } from "./share.js";',
                   'import { playMusic, playSounds, unlockSound } from "./sound.js";', 'import { explain } from "./errors.js";')
    page = text("web/player.html").replace("{{pad.css}}", text("web/pad.css"), 1)
    for mark, part in (("{{worker}}", script(worker)), ("{{manyan.wasm}}", base64(vendor + "manyan/manyan.wasm")),
                       ("{{raylib.wasm}}", base64(vendor + "raylib/raylib.wasm")),
                       ("{{main}}", script("\n".join([raylib, wrapper, effects, sound, solids, drawing, errors, runtime, main])))):
        page = page.replace(mark, part, 1)
    return page


if sys.argv[1] == "library":
    print(f"MODULES = {({f'{m}.tla': text(f'src/{m}.tla') for m in ('Studio', 'Grid', 'Physics', 'Kit')})!r}")
    # The files of each starting game, by its name: see `tgstudio new --template`.
    starts = {}
    for f in sorted([a.rpartition("/")[2] for a in sys.argv[2:]]):
        starts.setdefault(f.partition(".")[0], {})[f] = text(f"templates/{f}")
    print(f"TEMPLATES = {starts!r}")
    print(f"GUIDE = {text('docs/llms.txt')!r}")   # what tgstudio guide prints
else:
    print(f"PAGE = {player()!r}")
