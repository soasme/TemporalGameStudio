"""Reading .cfg files, and finding what a game is made of."""
import host

from helpers import COUNTER, fails, write
from studio import cli, config
from studio.files import extends, keys_in, of_game
from studio.game import KEYS


def test_play_cfg_wins_and_shares_invariants():
    spec = write("", 'CONSTANTS N = 2 \\* small\n S = {"a", b, -1}\n (* a\n comment *) T <- U\nINVARIANTS A B')
    host.write(spec[:-4] + ".play.cfg", "CONSTANT N = 100")
    cfg = config.for_play(spec)
    assert cfg["constants"] == {"N": 100} and cfg["invariants"] == ["A", "B"]
    small = config.read(spec[:-4] + ".cfg")
    assert small["constants"]["S"] == frozenset({"a", "b", -1}) and small["replace"] == {"T": "U"}


def test_what_a_game_is_made_of():
    assert extends("---- MODULE M ----\nEXTENDS A, B,\n   C\nVARIABLE x") == ["A", "B", "C"]
    spec = write(COUNTER + 'Pic == Sprite("cat.png", 0, 0, 100)')
    host.write(spec[:-5] + "cat.png", b"\n\0png")
    files = of_game(spec)
    assert sorted(files) == ["G.cfg", "G.tla", "cat.png"]
    assert keys_in(["[left |-> 1, x |-> 2]", '"r" \\in "space"'], KEYS) == ["left", "space", "r"]
    assert cli.unpack(cli.archive(files, "G")) == ("G", files)
    assert cli.base64(b"\0\1\2\377") == "AAEC/w=="


def test_configurations():
    def read(source):
        spec = write("", source)
        return config.read(spec[:-4] + ".cfg")
    cfg = read('CONSTANT A = -3 B = "x y" C = TRUE D = d\nE <- Big\nINIT I NEXT N VIEW V\nINVARIANT One\nINVARIANTS Two Three\n'
               "SYMMETRY Perms\nCHECK_DEADLOCK FALSE")
    assert cfg["constants"] == {"A": -3, "B": "x y", "C": True, "D": "d"} and type(cfg["constants"]["D"]) is config.ModelValue
    assert cfg["replace"] == {"E": "Big"} and cfg["invariants"] == ["One", "Two", "Three"]
    assert (cfg["init"], cfg["next"], cfg["view"]) == (["I"], ["N"], ["V"])
    empty = read("")
    assert empty["init"] == ["Init"] and empty["next"] == ["Next"] and empty["constants"] == {}
    assert read("CONSTANT S = {{1}, {}}")["constants"]["S"] == frozenset({frozenset({1}), frozenset()})
    for source, message in (("CONSTANT A 3", "expected  A = value"), ("CONSTANT A = {1, 2", "never closed"), ("CONSTANT A =", "expected"),
                            ("Hello", "expected a section"), ("CONSTANT A = ;", "unexpected ';'")):
        fails(message, read, source)


def test_modules_beside_the_game():
    """A game may be of several modules, each found where the game is."""
    spec = write('Draw == Text("tab")', Tools_tla='---- MODULE Tools ----\nEXTENDS More\nText(s) == DrawText(s, 0, 0, 10, RED)\n====',
                 More_tla='---- MODULE More ----\nEXTENDS Studio\nPicture == "tree.png"\n====', tree_png=b"PNG")
    source = host.read(spec).decode().replace("EXTENDS Studio", "EXTENDS Studio, Tools\nVARIABLE n\nInit == n = 0\nNext == n' = n")
    host.write(spec, source)
    assert sorted(of_game(spec)) == ["G.cfg", "G.tla", "More.tla", "Tools.tla", "tree.png"]
    from studio.game import Game
    assert Game(spec).draw() == [["DrawText", "tab", 0, 0, 10, "red"]]


def test_an_archive_keeps_every_byte():
    files = {"a.tla": b"\0\1\377\n\r", "empty": b"", "long": bytes(range(256)) * 9}
    assert cli.unpack(cli.archive(files, "Name")) == ("Name", files)
