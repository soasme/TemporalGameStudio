"""Draw the pictures of the reference, and write docs/reference.md and docs/commands.md: make pictures"""
import host

import llms
import reference
from studio.game import Game
from studio.values import flatten
from studio.window import Window

game = Game("docs/api/Pictures.tla")
window = Window(game)
for name in reference.pictures():
    window.frame = [["ClearBackground", "raywhite"]] + flatten(game.model.eval(game.step, f"Pictures.{name}"))
    window.shot(f"docs/api/{name}.png")
    assert window.problem is None, window.problem
host.write("docs/reference.md", reference.reference())
host.write("docs/commands.md", reference.commands())
host.write("docs/llms.txt", llms.llms())
print(f"{len(reference.pictures())} pictures")
