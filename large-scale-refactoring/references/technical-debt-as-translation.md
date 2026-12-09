# Technical Debt as Broken Translation

Source: Christophe Thibaut, _La Dette Technique_ #1–#9, and Laurent Bossavit, _Habitabilité_,
CodeWorks (<https://www.codeworks.fr/articles>). Summarised; read the originals for the
dialogues.

Use this before pitching a refactoring when the conversation is stuck on "how much debt do
we have?" or "the devs wrote bad code".

## Reframe: translation, not manufacturing

| Manufacturing model (the "software factory")           | Translation model                                                                    |
| ------------------------------------------------------ | ------------------------------------------------------------------------------------ |
| Thinkers design on paper, doers get their hands greasy | Business (create value), Tech (learn), Management (sustain) translate ideas together |
| Debt = how thick the grease is; a code problem         | Debt = code that crystallised **conversations that lost coherence**                  |
| Fix: a cleanup team, a debt metric, more refactoring   | Fix: **realign the shared state of the art** (goals, constraints, standards)         |

Ward Cunningham's original metaphor: a deliberate, temporary shortcut to reach an
intermediate goal, repaid afterwards. Legacy code is code whose conversation stopped;
indebted code is code whose conversation continues through communication barriers.

## Don't trust a debt number

Tool-computed debt ("minutes to fix all code smells") is a pseudo-metric: the effort depends
on tests, reviewers, people, domain knowledge, pairing, deadlines, none of which a static
analyser knows. Code doesn't rot; everything around it changes. Use hotspots and payback
periods (`SKILL.md` §7) instead of a debt total.

## How debt gets created (typical stories)

- A proof of concept goes to production against the consultants' warnings.
- Complexity was underestimated and the overrun risk isn't shared openly, so the team drops
  tests and reviews: less checking precisely because the problem is harder.
- "No refactoring tasks on the board this sprint; you'll have fun after go-live."

Each project started coherent. Preventing misalignment is **management's job first**, not
a tech cleanup chore; a dedicated "debt squad" works after the battle, on the wrong
priorities.

## Debt as a speed lever

The team can lower its standard on purpose for an urgent intermediate goal (e.g. persist to
a flat file to save Friday's demo) **and log the payback task**. Once the business sees
that lever, chronic abuse follows: optimistic estimate → late → over-borrow under pressure
→ interest makes it later → more pressure. Make the deal explicit each time: what you
borrow, what you repay, when (`SKILL.md` §8, "negotiate debt interest up front").

## Practices that prevent misalignment

All are translation practices: Product Owner (translates business ideas; does **not**
decide technical tasks or negotiate story cost), architect, user stories, backlog
refinement, ensemble/pair programming (every idea passes through someone else's hands
before reaching the code), automated tests, refactoring, code review, retrospectives.
Domain-driven patterns help most: ubiquitous language, bounded contexts, hands-on
modellers. Example: a "portfolio" the business talks about but that only exists as a flag
on an accounts table; what the PO says next decides the debt.

## Habitability

Richard Gabriel (_Patterns of Software_): code is a place the team **lives in**, grown
piecemeal like a farm, not an elegant monument. A team with no shared conventions
("everyone names things their own way") has a team problem no rename-refactoring fixes:
agree where things go, then tidy as part of daily life.
