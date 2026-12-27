"""The studio's tests, on the engine it runs on: make test

    make test                          all of them
    make test ONLY=effects             those with this in the name of the test or its file

Set DISPLAY (or use xvfb-run) to test the window too.
"""
import sys

import host

import test_branches
import test_cli
import test_docs
import test_effects
import test_errors
import test_examples
import test_files
import test_game
import test_guide
import test_harness
import test_library
import test_loop
import test_pictures
import test_recipes
import test_rules
import test_shared
import test_sound
import test_tutorial
import test_values
import test_window
from helpers import TMP

MODULES = {"values": test_values, "files": test_files, "errors": test_errors, "game": test_game, "rules": test_rules,
           "effects": test_effects, "shared": test_shared, "library": test_library, "harness": test_harness, "branches": test_branches, "loop": test_loop, "sound": test_sound, "cli": test_cli,
           "window": test_window, "pictures": test_pictures, "tutorial": test_tutorial, "guide": test_guide, "docs": test_docs, "recipes": test_recipes, "examples": test_examples}


def remove(path):
    try:
        names = host.listdir(path)
    except OSError:
        return host.remove(path)
    for name in names:
        remove(f"{path}/{name}")
    host.remove(path)


def main():
    wanted, passed, failed = (sys.argv[1:] or [""])[0], 0, 0
    for file, module in MODULES.items():
        if getattr(module, "NEEDS_DISPLAY", False) and not host.display():
            print(f"skipped {file}: there is no display")
            continue
        for name in dir(module):
            if not name.startswith("test_") or wanted not in f"{file} {name}":
                continue
            clock = host.clock()
            try:
                getattr(module, name)()
                passed += 1
                print(f"ok    {file}: {name[5:].replace('_', ' ')}  ({host.clock() - clock:.1f} s)")
            except Exception as err:
                failed += 1
                line = err.__traceback__
                while line.tb_next:
                    line = line.tb_next
                print(f"FAIL  {file}: {name}: line {line.tb_lineno}: {type(err).__name__}: {err}")
    remove(TMP)
    print(f"{passed} passed, {failed} failed")
    sys.exit(1 if failed else 0)


main()
