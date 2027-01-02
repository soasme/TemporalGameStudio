# With an assistant

An AI assistant can write the first version of a game while you are still describing it. What it cannot do by itself is
know whether the game is right. Here it can ask, which is what makes the two go together well: the assistant writes, the checker
answers, and you play.

## How to begin

If your agent supports [Agent Skills](https://agentskills.io), install the `temporal-game-studio` skill from this repository (see [Prototype with an AI agent](../README.md#prototype-with-an-ai-agent) for `npx skills`, Claude Code plugin, and manual install commands). It pairs the studio's TLA⁺ rules with the 20 game design mechanics and 280 playable recipes.

Otherwise, give it [llms.txt](https://temporalgamestudio.julin.ai/llms.txt). That is one page with the language, everything that the studio adds, the mistakes that
are easily made, and two whole games. On your computer, `tgstudio guide` prints the same.

In a chat, paste the page or its address, and say what you want:

> Read https://temporalgamestudio.julin.ai/llms.txt. Write a game for the playground: a lighthouse keeper turns a beam to keep ships off the
> rocks. Give me the spec and the .cfg.

Put the answer into the [playground](https://temporalgamestudio.julin.ai/new/). If there is a mistake, the page shows the line: paste the message back.

An assistant that can run commands does better, since it can hear the answers itself:

> Run `tgstudio guide` and read it. Make the game in mygame/ with `tgstudio new --template shooter mygame`. When `tgstudio check`, `test`
> and `explore` are content, tell me what they said, and I shall play it.

## What to ask it for

- **A claim for each rule.** "Nobody can lose two lives at once" is an invariant. Ask it to write down what must always be so, and to check it. A game
  without claims is only a game that has not been seen to go wrong.
- **What the checker said**, not that it works. The number of states, the shortest win, and the traps are facts that you can compare from one version to the next.
- **A test for whatever you complained about.** "He falls through the lift" becomes a [test](testing.md), and stays mended.
- **Names for its numbers**, on lines of their own. Then you turn them [while you play](prototyping.md#find-the-numbers-that-feel-right), and need not ask.
- **Three variants of the rule**, and `tgstudio compare` or `explore` of each. It is cheap to throw two away.

What is fun, it does not know, and the checker does not either.
