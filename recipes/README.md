# Recipes

These are the recipes of <https://temporalgamestudio.julin.ai/recipes/>, where each can be played. A file is a chapter:

- [Forgiveness](01-forgiveness.md): Judge what the player meant, and not the tick in which they said it.
- [Moving](02-moving.md): It should be fun to go about in an empty room, before there is a level.
- [Answering](03-answering.md): What happens between the finger and the screen is where trust is won or lost.
- [Impact](04-impact.md): Every contact should say how hard it was.
- [Life in things](05-life.md): Plain shapes that move well are better than fine ones that do not.
- [Camera](06-camera.md): The best camera is the one that nobody speaks of.
- [Sound](07-sound.md): Half of the feeling, and most games get it in their last week. Here it is one line.
- [Fair fights](08-fights.md): Nobody remembers the numbers of a fight. Everybody remembers whether it was fair.
- [Teaching](09-teaching.md): The level is the manual, and nobody reads the other one.
- [Mastery](10-mastery.md): Hands learn when the rules are honest, the next try is quick, and there is room above.
- [Reward](11-reward.md): Give people a reason to say "once more", and never a trap.
- [Screens](12-screens.md): Take away whatever stands between wanting to play and playing.
- [For everybody](13-everybody.md): Comfort is good feel for those whom the first version forgot.
- [Worlds that go on](14-worlds.md): Simple rules on squares, and more comes out than was put in.
- [Turns, cards and dice](15-turns.md): Nobody is in a hurry, and so every choice counts.
- [Three dimensions](16-space.md): The same rules, with one number more, and a camera that has to be told where to stand.
- [Making it good](17-prototyping.md): How to find out by the evening whether the idea is any good.

## Write one

````markdown
## Coyote time
You can still jump for a moment after you ran off the edge.

How it is done, with the numbers to begin with.

Also: late jump, grace time.

```tla
With == 1
Late == 6      \* ticks after the edge in which a jump still counts
VARIABLES ...
Init == ...
Next == ...
Draw == ...
NeverTwice == ...
```
````

- The first line says what the player feels, and the paragraph how it is made. `Also` has the names that people look for.
- The program is the inside of a module. `EXTENDS Kit` is added, and a window of 640 by 360 at 60 ticks, unless it has a `Window`.
- `With == 1` on a line of its own makes the switch: with 0, the trick is not there.
- Each number on a line of its own gets a slider.
- What begins with `Always` or `Never` is a claim, and is checked. A `Never` has to hold with the trick and break without it. `Small` keeps the checker's world small.
- `make covers ONLY=coyote-time` makes its picture. If the moment is dull, say a better one in [covers.json](covers.json).
- `make test-native ONLY=recipes` plays and checks all of them.

The idea of a catalogue of feel, with each trick shown with and without, is from [Second Nature](https://github.com/threepointone/second-nature) by Sunil Pai
(MIT), which has 139 patterns. These are written anew, words and programs both, and go on to mechanics that it does not have.

Eight further mechanic recipes (`Together they are more`, `Each beats one, and fears one`, `One tank for two needs`, `Better luck from behind`, `Less room each minute`, `Nearly there`, `Across the gap`, and `Rules that meet`) and the search tags on twelve existing recipes come from the 20 game design mechanics by Gogna (`@gognaa`), as transcribed in [game-mechanics-skill](https://github.com/luisMDev/game-mechanics-skill). All specs and claims are written anew as playable, model-checked TLA⁺.
