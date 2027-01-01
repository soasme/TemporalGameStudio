# Changes

## 0.3.0

- The program is now called `tgstudio`.
- `make install` also links `tstudio` to it, so that scripts made for 0.2.0 keep working.
- The docs start with downloading `tgstudio`.
- The playground finds the games and best scores that 0.2.0 saved in the browser.

## 0.2.0 (27 December 2026)

- `tstudio` can be downloaded, for Linux and macOS on x86-64 and arm64, from
  [the releases](https://github.com/soasme/TemporalGameStudio/releases).
- [272 recipes](https://temporalgamestudio.julin.ai/recipes/) in 17 chapters: what makes a game feel good, and whole mechanics. Each is a small game to play, with its
  numbers to turn. 72 have a switch for with and without, and 41 make a claim that the checker tries to break. The idea of such a catalogue is from
  [Second Nature](https://github.com/threepointone/second-nature) by Sunil Pai.
- `Kit`, a fourth module: pictures of a hero, foes and things, backdrops, easing, angles and other small helpers, so that a first version has something to look at.
- `DrawText(<<"score", n>>, ...)` puts several things after one another, with a space between.
- `Reachable` of Grid no longer runs out of memory in a wide open space.
- On a phone, keys that are single letters get their buttons also where they are defined elsewhere, as in `Keys == {"z", "x"}`.

## 0.1.0 (27 December 2026)

The first release. A game is one TLA⁺ module: a state, what a tick may do, and a picture that is a value. raylib draws it, and
[Manyan](https://github.com/soasme/manyan) plays it and checks it.

**Prototype**

- A playground that needs nothing installed, and works on phones: templates for a dozen kinds of games, sliders for the numbers of
  a game while you play it, and everything you write kept in the browser.
- `tstudio run` with reload on saving, rewinding, stepping, hints, and F8 to turn numbers.
- `DrawPixels`: pictures that are written in the spec. 2D and 3D, sprites, sound, music, effects, gamepads and touch, with raylib's names.
- Links that open a game for a player, and come back with what the player did.
- `llms.txt`, and `tstudio guide`: all that an AI assistant needs to have read.

**Ask**

- `check` every possible play, `solve` for the shortest win, `explore` for traps, dead ends and rules that never matter.
- `compare`: the same game with other numbers, side by side.
- `levels`: search thousands of random levels for those that are as hard as you like.
- `test`: plays, loaded dice, snapshots, coverage, and questions to the checker, in one small language.

**Ship**

- `build` makes one program, or with `--html` one web page.

Known limits: Windows has no build yet. macOS, Safari, real phones and gamepads have not been tried by us. The program for Linux needs
glibc 2.38 or newer (Ubuntu 24.04, Debian 13, Fedora 39); elsewhere, build it from the source.
