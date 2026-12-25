# Cost of Change: Coupling, Options, Growth

Why and when to invest in structure. Paraphrased from Kent Beck's 2025-2026 talks, linked per
section. How to slice the change itself: [Succession](succession.md).

## Where the cost comes from

[Software is Grown, Not Assembled](https://www.youtube.com/watch?v=zDzzqfUxJy4), after Yourdon and
Constantine's _Structured Design_:

1. The cost of software is roughly the cost of **changing** it.
2. A few big changes dominate that cost.
3. They are big because one edit forces others, which force more. That propagation is **coupling**.

- Two elements are coupled **with respect to a given change**. "These modules are coupled" means little
  until you name the change that travels between them.
- Decoupling costs too. Weigh the coupling against the work to remove it: make the change easy first,
  or edit the 100 places once.
- To find what matters, look at past changes that were far bigger than they sounded, not at the
  ugliest file.

## Grow, then divide

"Divide and conquer" leaves out the third step: integrate. Before anything runs, you don't know where
the natural seams are, so an early split is a guess that integration tests late and expensively.

- Start with a small whole that works, and keep it working as it grows.
- Split when real changes have shown what moves together. In Beck's B+ tree the modules (get, insert,
  delete, iterate) came after the features and the performance tuning.
- Two decisions in a row resting on unproven assumptions? Reorder the work to get feedback on the
  first one.

This does not excuse a file nobody can work in: a split that eases the next change is due now.

## The pause between two features

[Features vs. Futures](https://www.youtube.com/watch?v=K7Z8Wa83Wgo). Every feature uses up some freedom
to make the next one. Don't add features and options in the same step; alternate, in minutes rather
than in a "refactoring sprint". Pick one:

- What structure would have made that feature easier? What would ease the next one?
- Remove one duplicated constant or rule; rename one thing.
- Add the missing test, or run a coverage, mutation or fuzz tool.
- Ask for two other implementations and compare the trade-offs.
- Ask the agent which file is hardest for it to change, and why.
- Have the unclear part explained until you could explain it yourself.

**Inherited a codebase with no options left?** Keep features coming, since they earn trust, but do two
investments per feature instead of one
([Craft 2026](https://www.youtube.com/watch?v=amQnub3sHIQ)). A personal project can simply restart.

## Asking for the time

"Paying down tech debt" sounds like fixing your own mistake to end up with the same system. Name the
option being bought: _"We expect more payment providers. Two days now makes each one a day instead of a
week."_ Use an estimate you can defend. Small enough pauses need no permission.
