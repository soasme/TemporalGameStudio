"""Sounds, music, and what is kept from one time to the next."""
import engine
import host

from helpers import COUNTER, Recorder, fails, place, write
from studio import cli
from studio.files import text
from studio.game import Game
from studio.rules import Nothing, Screen
from test_loop import SMALL, play


class Player(Recorder):
    """A raylib that notes what it is asked for, and gives streams numbers of their own."""
    streams = 0

    def LoadTune(self, *a):
        self.calls.append(("LoadTune", *a))
        self.streams += 1
        return self.streams

    def IsAudioDeviceReady(self):
        return True


def test_sounds():
    rl = Player()
    s = Screen(rl, place())
    host.write(f"{s.assets}/purr.wav", b"")
    for cmd in (["PlayTone", 440, 90], ["PlayTone", 440, 90], ["PlayToneEx", "sine", 100, 200, 50, 30], ["SetSoundVolume", "purr.wav", 50],
                ["SetSoundPitch", "purr.wav", 200], ["SetSoundPan", "purr.wav", 0], ["PlaySound", "purr.wav"]):
        s.run(cmd)
    assert rl.calls == [("LoadTone", "square", 440, 440, 90, 1), ("PlaySound", 0), ("PlaySound", 0), ("LoadTone", "sine", 100, 200, 50, 0.3), ("PlaySound", 0),
                        ("LoadSound", f"{s.assets}/purr.wav"), ("SetSoundVolume", 0, 0.5), ("SetSoundPitch", 0, 2.0), ("SetSoundPan", 0, 0.0), ("PlaySound", 0)], rl.calls
    for cmd, message in ((["PlaySound", "meow.wav"], "no such file"), (["PlayToneEx", "saw", 1, 1, 1, 1], "is not a wave"), (["PlayTone", 1], "takes 2 arguments")):
        fails(message, s.run, cmd)


def test_music_goes_on_and_fades():
    rl = Player()
    s = Screen(rl)
    tune, other = ["PlayTune", [440, 0], 100, "sine", 40], ["PlayTune", [220], 100, "sine", 100]

    def heard(cmds, seconds=0.0):
        rl.calls = []
        s.music(cmds)
        s.hear(seconds)
        return [c for c in rl.calls if c[0] != "UpdateMusicStream"]
    assert heard([tune]) == [("LoadTune", "440 0", 100, "sine"), ("PlayMusicStream", 1), ("SetMusicVolume", 1, 0.4)]
    assert heard([tune], 0.1) == [("SetMusicVolume", 1, 0.4)], "it goes on, and does not begin again"
    louder = [*tune[:4], 100]
    assert heard([louder], 0.1) == [("SetMusicVolume", 1, 0.6000000000000001)]
    assert [c[0] for c in heard([other], 0.1)] == ["LoadTune", "PlayMusicStream", "SetMusicVolume", "SetMusicVolume"], "one fades as the other plays"
    assert heard([other], 5) == [("StopMusicStream", 1), ("SetMusicVolume", 2, 1)] or [c[0] for c in rl.calls].count("StopMusicStream") == 1
    assert heard([], 5) == [("StopMusicStream", 2)] and s.playing == {}


def test_music_that_is_wrong():
    s = Screen(Player())
    for cmd, message in ((["PlaySong", "x"], "there is no music like this"), (["PlayTune", [], 1, "sine", 1], "expected a sequence of frequencies"),
                         (["PlayTune", [1], 1, "loud", 1], "is not a wave"), (["PlayMusicStream", "x.ogg"], "no such file"), (["SetMusicVolume", "x"], "takes 2 arguments")):
        fails(message, s.music, [cmd])


def test_the_samples():
    """As web/sound.js makes them: see tests/shared.json."""
    import raylib
    for wave, a, b, want in engine.parse(text("tests/shared.json"))["waves"]:
        got = raylib.Synthesize(wave, a, b, len(want))
        assert all(abs(x - y) <= 1 for x, y in zip(got, want)), f"{wave}: {got}"


def test_music_of_a_game():
    spec = write(SMALL + 'Music == IF n < 3 THEN PlayTune(<<440>>, 100, "square", 50) ELSE <<>>')
    _, rl, _ = play(["up"] * 9 + ["F2"] + [""] * 90 + ["F2", "", "F7", ""], spec)
    names = [c[0] for f in rl.drawn for c in f]
    assert names.count("LoadTune") == 1 and names.count("PlayMusicStream") == 1
    assert ("SetMasterVolume", 0.0) in [c for f in rl.drawn for c in f]
    w, _, _ = play(["up"] * 5, write(SMALL + 'Music == IF n = 2 THEN PlayTune(<<>>, 1, "sine", 1) ELSE <<>>'))
    assert w.problem[0] == "Error in Music", w.problem


KEEPING = SMALL.replace("VARIABLE n", "VARIABLES n, best").replace("Init == n = 0", "Init == n = 0 /\\ best = 0") \
    .replace("n' =", "best' = (IF n > best THEN n ELSE best) /\\ n' =") + 'Kept == {"best"}\n'


def test_what_is_kept():
    spec = write(KEEPING + "Few == best < 50", "INVARIANT Few")
    g = Game(spec, kept={"best": 7, "n": 5, "gone": 1})
    assert g.state["best"] == 7 and g.keeping() == {"best": 7}
    g.start()
    assert g.state["best"] == 7, "and after a restart"
    assert Game(spec, kept={"best": 99}).state == {"n": 0, "best": 0}, "not if an invariant says that it cannot be"
    assert Game(spec, kept={"best": "x"}).state["best"] in ("x", 0)
    assert Game(write(SMALL), kept={"best": 7}).keeping() == {}
    fails("Kept is to be a set of the names of variables", Game(write(KEEPING.replace('Kept == {"best"}', 'Kept == {"bets"}'))).keeping)


def test_from_one_time_to_the_next():
    from studio import window
    from test_loop import Script
    store, spec, real = f"{place()}/deep/G.json", write(KEEPING), window.rl
    for want in (4, 4, 8):
        frames = {4: ["up"] * 5 + [""], 8: ["up"] * 9 + [""]}[want] if want == 8 or not host.exists(store) else ["", ""]
        window.rl = Script(frames)
        try:
            window.Window(Game(spec, kept=cli.kept(store)), store).play()
        finally:
            window.rl = real
        assert engine.parse(text(store)) == {"best": want + 1} or engine.parse(text(store)) == {"best": want}, text(store)
    host.write(store, "{ nonsense")
    assert cli.kept(store) == {} == cli.kept(None) == cli.kept("nowhere")
