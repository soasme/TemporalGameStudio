"""TLA+ values, as text, as JSON, and as frames."""
import engine

from helpers import fails, write
from studio.game import Game
from studio.values import flatten, fmt, items, json, quote, show

ALL = [0, -7, True, False, "", 'a "b" \\ c\n\t', [], [1, [2, "x"]], {"a": 1, "b": {"c": [True]}}, {"#set": []},
       {"#set": [{"#set": []}, {"#set": ["y"]}]}, {"#map": [[0, "zero"], [5, "five"]]}, {"#map": [[[1, 2], 3]]}]


def test_json_goes_there_and_back():
    for v in ALL:
        assert engine.parse(json(v)) == v, json(v)
    assert json(None) == "null" and json((1, 2)) == "[1,2]"


def test_text_is_tla():
    """What fmt writes, manyan reads as the same value."""
    g = Game(write("VARIABLE n\nInit == n = 0\nNext == n' = n\nDraw == <<>>"))
    for v in ALL:
        back = g.model.eval(g.step, fmt(v))
        assert fmt(back) == fmt(v), f"{fmt(v)} came back as {fmt(back)}"


def test_what_is_evaluated_has_lists_for_sequences():
    g = Game(write("VARIABLE n\nInit == n = 0\nNext == n' = n\nDraw == <<>>"))
    for text, v in (("[i \\in 1..3 |-> [j \\in 1..2 |-> i * j]]", [[1, 2], [2, 4], [3, 6]]), ("[i \\in 0..1 |-> <<i>>]", {"#map": [[0, [0]], [1, [1]]]}),
                    ("(2 :> \"b\") @@ (1 :> \"a\")", ["a", "b"]), ("[i \\in {2, 3} |-> [j \\in 1..1 |-> TRUE]]", {"#map": [[2, [True]], [3, [True]]]}),
                    ("[a |-> [i \\in 1..1 |-> \"1\"]]", {"a": ["1"]}), ("{[i \\in 1..2 |-> -i]}", {"#set": [[-1, -2]]})):
        assert g.model.eval(g.step, text) == v, text


def test_the_text_of_each_kind():
    for v, text in ((True, "TRUE"), (-3, "-3"), ('"', '"\\""'), ([1, "a"], '<<1, "a">>'), ({"a": 1, "b": []}, "[a |-> 1, b |-> <<>>]"),
                    ({"#set": [1, 2]}, "{1, 2}"), ({"#map": [[0, 1], [7, 2]]}, "(0 :> 1 @@ 7 :> 2)"), ({"#tla": "Red"}, "Red")):
        assert fmt(v) == text, fmt(v)
    assert quote("a\\b") == '"a\\\\b"'
    assert show({"x": 1, "y": [2]}) == "/\\ x = 1\n/\\ y = <<2>>"


def test_a_function_from_one_to_n_is_a_sequence():
    assert items({"#map": [[2, "b"], [1, "a"]]}) == ["a", "b"]
    assert items({"#map": []}) == [] == items([])
    for v in ({"#map": [[0, "a"], [1, "b"]]}, {"#map": [[1, "a"], [3, "c"]]}, {"#map": [["1", "a"]]}, {"a": 1}, {"#set": [1]}, 5, "s"):
        assert items(v) is None, v


def test_frames_within_frames():
    a, b = ["DrawFPS", 1, 2], ["DrawFPS", 3, 4]
    assert flatten([]) == flatten({"#set": []}) == flatten([[], [[]]]) == []
    assert flatten(a) == [a]
    assert flatten([a, [[b]], {"#set": [a]}]) == [a, b, a]
    assert flatten({"#map": [[2, b], [1, a]]}) == [a, b], "in the order of the indices"
    assert flatten(["Smooth", 1, 50, [a, [b]]]) == [["Smooth", 1, 50, [a, b]]]
    assert flatten(["Animation", 9, [a, [a, b], []]]) == [["Animation", 9, [[a], [a, b], []]]]
    for bad in (7, True, {"x": 1}, [a, 3], ["Smooth", 1, "x", a], ["Animation", 5, {"#set": [a]}]):
        fails("not a frame", flatten, bad)
