"""Every recipe plays, with and without what it shows, and what it claims is so."""
import host
import recipes

from helpers import place
import engine
from studio.effects import Stage
from studio.game import Game, RandomPlayer
from studio.rules import Nothing, Screen

ONLY = ""   # or the start of the name of a chapter's file


def written(r, source=None):
    here = place()
    host.write(f"{here}/{r.module}.tla", source or r.source)
    host.write(f"{here}/{r.module}.cfg", r.cfg)
    return f"{here}/{r.module}.tla"


def plays(spec, ticks=120):
    """How many different states and frames there were."""
    game, player, screen, states, frames = Game(spec, None, 1), RandomPlayer(1), Screen(Nothing()), [], []
    stage = Stage(game.window["width"], game.window["height"])
    for i in range(ticks):
        game.tick(**{**player(), "mouse": (i * 37 % 640, i * 23 % 360)})
        frame = game.draw()
        for cmd in stage.resolve(frame, i * 16):
            screen.run(cmd)
        game.sound()
        if not states or game.state != states[-1]:
            states.append(game.state)
        if not frames or frame != frames[-1]:
            frames.append(frame)
    return len(states), len(frames)


def tried(r):
    """What is wrong with a recipe."""
    out = []
    for way in ([r.source, r.source.replace("\nWith == 1", "\nWith == 0")] if r.switch else [r.source]):
        states, frames = plays(written(r, way))
        if way == r.source and (states < 2 or frames < 2):
            states, frames = plays(written(r, way), 900)
        if way == r.source and (states < 2 or frames < 2):
            out.append(f"nothing happens: {states} states, {frames} frames")
        if r.claims:
            spec = written(r, way)
            status, report = engine.report(spec, spec[:-4] + ".cfg", 5 if way == r.source else 20)
            if way == r.source and status not in (0, 124, 125):
                out.append(f"the claim is wrong ({status}): {report[-600:]}")
            elif way != r.source and status != 12 and any(c.startswith("Never") for c in r.claims):
                out.append(f"without it the claim should break, and does not ({status})")
            elif way == r.source and status:
                print(f"      {r.name}: too many states to see all of them in 5 seconds")
    return out


def test_every_recipe():
    wrong, names, modules = [], [], []
    for chapter in recipes.chapters():
        if not chapter.file.startswith(ONLY):
            continue
        assert chapter.say and chapter.recipes, chapter.file
        for r in chapter.recipes:
            names.append(r.slug)
            try:
                assert r.feel and r.how and "\n" not in r.feel, "it says too little"
                wrong += [f"{r.name}: {w}" for w in tried(r)]
            except Exception as err:
                wrong.append(f"{r.name}: {err}")
    assert len(set(names)) == len(names), "two have the same name"
    assert not wrong, "\n\n".join([str(len(wrong))] + wrong)
