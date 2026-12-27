# TLA⁺ for game makers

TLA⁺ is mathematics that a computer can read, with a few symbols typed in letters. There are no statements that
do things one after another. You say what is true of the state now, and of the state after a tick. This page has
all that most games need, by what you want to say. The [reference](reference.md) has what the studio adds.

## A game, in four definitions

```
---- MODULE Mygame ----        the name of the file, without .tla
EXTENDS Studio                 what it uses
VARIABLES x, lives             what can change
Init == ...                    what is true at the start
Next == ...                    what is true of a tick
Draw == ...                    the picture, a value
====
```

`==` defines: the name on the left stands for what is on the right. A definition comes before what uses it. `\*` begins a
comment, to the end of the line, and `(*` and `*)` go around a long one.

## What becomes of a variable

| To say | Write |
|---|---|
| what `x` is after the tick | `x'` |
| `x` goes up by one | `x' = x + 1` |
| it stays as it is | `UNCHANGED x`, or `x' = x` |
| several stay | `UNCHANGED <<x, y, lives>>` |
| only if | `IF hit THEN lives' = lives - 1 ELSE UNCHANGED lives` |
| the same, shorter | `lives' = IF hit THEN lives - 1 ELSE lives` |
| both this and that | `/\ x' = 1` and below it, in the same column, `/\ y' = 2` |
| any one of a set, by the dice | `food' \in Free` |

Every tick has to say what becomes of *every* variable. If you forget one, the studio tells you which.

`=` never means "put into". `x' = x + 1` is a fact about two numbers. That is why the order of the lines does not matter, and why
you cannot give `x'` one value and then another.

## And, or, not

| | |
|---|---|
| `/\` | and |
| `\/` | or. In `Next`: one or the other happens, and if both can, the dice decide |
| `~` | not |
| `#` | is not equal to |
| `=>` | implies: `a => b` is false only if a is true and b is not |

A list of `/\` or `\/`, one under the other in one column, needs no brackets. The column matters:

```
/\ a
/\ \/ b
   \/ c        a, and either b or c
```

## Numbers

Whole ones only. `+ - *`, `a \div b` for division that rounds down, `a % b` for what is left, `2 ^ 5`, and `< > <= >=`.
`1..9` is the set of numbers from 1 to 9. Mixed signs want brackets: `1 + (i % 2)`.

For halves, count in halves. For a slow drift, count in hundredths of a pixel, and divide when you draw.

## Sets

A set has no order, and nothing twice. For things on a board, or shots in the air, it is often all you need.

| To say | Write |
|---|---|
| these | `{1, 2, 3}`, `{}` |
| is it in there? | `x \in S`, `x \notin S` |
| both together, what is in both, without | `S \cup T`, `S \cap T`, `S \ T` |
| those that... | `{f \in foes : f[2] > 0}` |
| each, changed | `{<<s[1], s[2] - 1>> : s \in shots}` |
| all pairs | `(1..9) \X (1..5)`, or `{<<x, y>> : x \in 1..9, y \in 1..5}` |
| how many | `Cardinality(S)` |
| is there one that..., are all | `\E f \in foes : f = me`, `\A f \in foes : f # me` |
| one of them, always the same | `CHOOSE x \in S : x > 3` |

## Sequences

In order, counted from 1.

| | |
|---|---|
| these | `<<"a", "b">>`, `<<>>` |
| the second | `s[2]` |
| how long | `Len(s)` |
| the first, and the rest | `Head(s)`, `Tail(s)` |
| one more at the end | `Append(s, x)`, and in front `<<x>> \o s` |
| a part | `SubSeq(s, 2, 5)`, of a string too |
| each, changed | `[i \in DOMAIN s \|-> s[i] + 1]` |
| those that... | `SelectSeq(s, LAMBDA x : x > 0)` |

A point is `<<x, y>>`, and `p[1]` its x.

## Records and functions

| | |
|---|---|
| a thing with named parts | `[x \|-> 5, y \|-> 7]`, and `ball.x` |
| the same, but for one part | `[ball EXCEPT !.x = 9]` |
| the same, with what was there as `@` | `[ball EXCEPT !.x = @ + ball.dx]` |
| a value for each of a set | `[c \in Cells \|-> "empty"]`, and `board[c]` |
| the same, but for one | `[board EXCEPT ![c] = "stone"]` |
| what it has values for | `DOMAIN board` |

## Names for a while

`LET a == 5  b == a * 2 IN a + b` names things for one expression. Use it wherever you would work something out twice.

`CASE x < 0 -> "left" [] x > 0 -> "right" [] OTHER -> "here"` picks the first that is so.

An operator can have parameters: `Near(a, b) == Abs(a - b) < 5`. One that uses itself has to be announced: `RECURSIVE Sum(_)`.

## The player, and the dice

`\E keys \in KeysDown({"left", "right"}) : Tick(keys)` says: *there is some set of keys, of these, with which the tick
goes so*. When you play, it is the keys you hold.

Whatever else you leave open is dice: `\E c \in deck : hand' = Append(hand, c)` draws a card. The dice are fair among the
ways that are possible. To load them, make more ways: `\E roll \in 1..6 : ...`.

To a checker, both mean *every* one. That is the whole trick: the same words that make a game
to play make a question to ask.

## Coming from a programming language

- **There is no loop.** A set or a function says it of all at once: `{f(x) : x \in S}`.
- **Nothing is changed in place.** You say what the new value is, from the old.
- **There is no `else if` without an `else`.** An `IF` always has both, as it is a value.
- **A definition without parameters is worked out once**, if it does not look at a variable. Put tables there.
- **`x'` of an operator** is what it will be: `Won'` is whether the game is won after the tick.

To go deeper: Leslie Lamport's [video course](https://lamport.azurewebsites.net/video/videos.html), and
[Learn TLA+](https://learntla.com).
