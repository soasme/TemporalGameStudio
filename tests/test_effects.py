"""Smooth, Animation, Burst, Shake and Flash."""
from helpers import fails, write
from studio.effects import Stage, between
from studio.game import Game
from studio.values import flatten


def box(x, color="red"):
    return ["DrawRectangle", x, 0, 10, 10, color]


def test_halfway():
    assert between(0, 100, 0.25) == 25 and between(10, -10, 0.5) == 0
    assert between([0, [10, "a"]], [100, [20, "b"]], 0.5) == [50, [15, "b"]]
    assert between({"x": 0, "y": 8}, {"x": 4, "y": 0}, 0.5) == {"x": 2, "y": 4}
    assert between([1], [1, 2], 0.5) == [1, 2] and between("a", 5, 0.1) == 5 and between(True, False, 0.1) is False
    assert between(3, 9, 0) == 3 and between(3, 9, 1) == 9


def test_gliding():
    s = Stage(100, 100)

    def at(x, now, id_="it", ms=100):
        return s.resolve([["Smooth", id_, ms, [box(x)]]], now)[0][1]
    assert at(0, 0) == 0, "the first time it is where it is"
    assert [at(100, t) for t in (1000, 1050, 1100, 1300)] == [0, 50, 100, 100]
    assert at(0, 2000) == 100 and at(0, 2050) == 50, "and back"
    assert at(50, 2050) == 50 and at(50, 2100) == 50, "turning round halfway, from where it is seen"
    assert at(80, 3000, ms=0) == 50 and at(80, 3001, ms=0) == 80


def test_gliding_is_by_id():
    s = Stage(100, 100)
    pair = lambda a, b: [["Smooth", ["p", 1], 100, [box(a)]], ["Smooth", ["p", 2], 100, [box(b)]]]
    s.resolve(pair(0, 50), 0)
    s.resolve(pair(100, 50), 1000)
    assert [c[1] for c in s.resolve(pair(100, 50), 1050)] == [50, 50]
    s.resolve([], 1100)
    assert [c[1] for c in s.resolve(pair(0, 0), 1101)] == [0, 0], "what was not drawn is forgotten"
    s.resolve([["Smooth", 1, 100, [box(0)]]], 2000)
    assert s.resolve([["Smooth", 1, 100, [box(90), box(5)]]], 2001) == [box(90), box(5)], "no gliding between other shapes"


def test_animation():
    s, a, b = Stage(100, 100), box(1), box(2)
    frame = [["Animation", 100, [[a], [b, b], []]]]
    assert [len(s.resolve(frame, t)) for t in (0, 99, 100, 250, 300)] == [1, 1, 2, 0, 1]
    assert s.resolve([["Animation", 100, []]], 5) == [] and len(s.resolve([["Animation", 0, [[a]]]], 5)) == 1
    s.resolve([["Smooth", 1, 100, [["Animation", 100, [[a], [b]]]]]], 0)   # one within the other


def test_bursts_shakes_and_flashes_end():
    s = Stage(200, 100)
    s.add(["Burst", [50, 60], 7, "gold", 100, 200], 1000)
    s.add(["Shake", 5, 100], 1000)
    s.add(["Flash", [1, 2, 3, 200], 100], 1000)
    start = s.resolve([], 1000)
    assert len(start) == 8 and start[-1] == ["DrawRectangle", 0, 0, 200, 100, [1, 2, 3, 200]]
    assert all(44 <= c[1] <= 50 and 54 <= c[2] <= 60 for c in start[:7]), "they leave from the point"
    later = s.resolve([], 1090)
    assert later[-1][5][3] == 20 and any(c[1:3] != d[1:3] for c, d in zip(start, later))
    far = max(abs(v) for i in range(50) for v in s.offset(1000 + i))
    assert 0 < far <= 5
    assert len(s.resolve([], 1150)) == 7 and s.offset(1150) == (0, 0)
    assert s.resolve([], 1200) == [] and s.bursts == s.shakes == s.flashes == []
    s.add(["Burst", [0, 0], 9999, "red", 1, 100], 0)
    assert len(s.resolve([], 1)) == 200, "there is a limit"
    s.clear()
    assert s.resolve([], 2) == []


def test_effects_that_are_wrong():
    s = Stage(100, 100)
    for cmd, message in ((["Shake", 1], "takes 2 arguments, given 1"), (["Flash", "octarine", 1], "not a colour"),
                         (["Burst", 5, 1, "red", 1, 1], "expected a point"), (["Shake", "a", 1], "expected an integer")):
        fails(message, s.add, cmd, 0)


def test_effects_of_a_game():
    g = Game(write("""VARIABLE n
Init == n = 0
Next == n' = n + 1
Draw == Smooth("it", 100, {DrawRectangle(n * 100, 0, 10, 10, RED)})
Sound == PlayTone(440, 10)
Effects == <<Shake(5, 100), IF n' = 1 THEN Burst(<<50, 60>>, 7, GOLD, 100, 200) ELSE <<>>>>
"""), None, 1)
    assert g.sound() == []
    g.tick()
    assert [c[0] for c in g.sound()] == ["PlayTone", "Shake", "Burst"]
    g.tick()
    assert [c[0] for c in g.sound()] == ["PlayTone", "Shake"]
    only = Game(write("VARIABLE n\nInit == n = 0\nNext == n' = 1\nDraw == <<>>\nEffects == Flash(RED, 5)"))
    only.tick()
    assert only.sound() == [["Flash", "red", 5]]
    assert flatten([]) == []
