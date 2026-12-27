# Changes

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
