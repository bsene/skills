---
name: event-storming
description: >
  Prepare, facilitate and exploit an Event Storming workshop (Big Picture and Design
  Level, Alberto Brandolini's method) to replace big design up front with a rough shared
  design in days: domain events, sorting, storytelling, bounded contexts, core/supporting/
  generic, upstream/downstream, context-map relationships, NFR checks, rewrite vs
  refactor, team boundaries, aggregates as business rules. Triggers: "event storming",
  "big picture workshop", "design-level event storming", "find bounded contexts",
  "context map workshop", "build or buy", "kick off architecture", "domain events
  workshop", "post-its". For story-level rules use `example-mapping`; for the incremental
  path after the vision use `large-scale-refactoring`.
---

# Event Storming

Distilled from Philippe Bourgau's series _Squash BDUF with Event Storming_, _Design-Level
Event Storming_ and _21 more Event Storming tips_ (<https://philippe.bourgau.net/misadventures-with-big-design-up-front/>),
building on Alberto Brandolini's method.

## Why

Big design up front is slow, painful, misses things, over-engineers, and ends in design by
committee or a top-down mandate. Incremental design fixes that but lacks a **shared
vision**, so team members refactor in conflicting directions. Event Storming compresses
months of architecture meetings into a few days of **rough design up front**, then
incremental design takes over.

**Main output: shared understanding** between domain experts and developers ("it's the
developers' understanding, not the experts' knowledge, that becomes software"). Secondary:
problems/quick wins, a glossary, bounded contexts, a target architecture, next actions.

## Pick the format

| Need                                                                | Run                                                                                  |
| ------------------------------------------------------------------- | ------------------------------------------------------------------------------------ |
| Kick off a product, onboard people, agree a functional architecture | **Big Picture** (exploratory, chaotic, 50/50 experts and techies)                    |
| Design inside one (core) bounded context, ready to code tomorrow    | **Design Level** (guided, mechanical steps, after a Big Picture or in a jelled team) |
| Rules and examples of one story                                     | Example Mapping (`example-mapping`), after the Event Storming                        |
| 2D backlog / prioritisation                                         | User Story Mapping / Impact Mapping, faster after Event Storming                     |

## Non-negotiables

1. **Win sponsors and a shared goal first** (private chats with influencers). A session
   where half want a target architecture and half want quick wins gives mixed results.
2. **Stay in domain language.** Sessions that drift into technical discussions go nowhere.
   Don't say "DDD", "bounded context", "aggregate": say functional area, kind of
   relationship, business rule.
3. **Don't Event Storm your legacy.** Model the domain as if starting from scratch; the
   transition path is a later activity. Make the developers' stress explicit (side board
   of refactoring challenges) instead of muting it.
4. **Domain events**: orange, past tense, understood by experts, not system actions
   ("Trade booked", not "Trader books deal" or "row inserted").
5. **Sustainable rhythm**: 2 h morning + 2 h afternoon, 50-minute blocks, break, ROTI every
   2 h, adapt the agenda during breaks. Food. No chairs.
6. **Leave with actions**: last 30 min turn pink problem post-its into tasks, each with an owner.
7. **Rough, not big, design up front**: draft enough to start, build, learn, re-storm.

## Big Picture agenda (summary)

Prepare → energizer → brief (goal, scope, 1–2 use cases, seed event, legend, rules) →
**generate** events (~25 min, stick the seed event mid-board) → **sort** chronologically
(the magic: conflicting views surface) → **actors and external systems** →
**storytelling** (narrator walks left to right) → **reverse storytelling** ("what
triggered this?") → close (outcomes, next steps, ROTI).

Full checklist, legend and facilitation tips: [references/big-picture.md](references/big-picture.md).

## After the Big Picture (architecture follow-ups)

Each one reuses the board, usually the next day:

1. Draw **bounded contexts** with wool string; name them (`-ing` names: ordering, billing).
2. Classify **core ❤ / supporting / generic**: build the core, buy generic, outsource or
   relax rules on supporting. Shrink the core further.
3. Mark **upstream/downstream**: the core must have the upper hand (not legacy, not the big
   customer, not the boss's pet code). Not the same as code dependencies.
4. Pick **relationship patterns** via two stories: a "college-dropout startup" (simple
   patterns) = starting point; a "veteran startup" (advanced patterns) = target.
5. Check **performance NFRs** on 3 critical use cases; unknown → a prototype question.
6. Draft **services** but don't jump to microservices.
7. **Rewrite vs refactor**: map current files onto the target contexts.
8. **Team boundaries** on the target architecture (Conway), people self-organise.

Steps, radars, and the Design-Level agenda: [references/architecture-follow-ups.md](references/architecture-follow-ups.md).

## Capture outputs cheaply

Don't keep the whole board or transcribe it: unreadable in weeks. Extract **single-focus
views**: next actions (pink post-its), domain definitions (wall or living docs), context map,
user stories (around business rules), input/output messages (external systems), plus a
**decisions flip chart** next to the board. Share via a **safari**: re-narrate, then walk
through the views.

## Benchmark

Scenario: `.benchmarks/scenarios/event-storming-001-claims-kickoff.md` · Run: 2026-12-07 · Log: `.benchmarks/runs/2026-12-07/out/event-storming-001-claims-kickoff.*`

| Model      | Without | With | Delta |
| ---------- | ------- | ---- | ----- |
| opus-5.5   | 42%     | 100% | +58%  |
| sonnet-5.5 | 57%     | 100% | +43%  |
| haiku-5.5  | 28%     | 85%  | +57%  |

> **PASS (run 2026-12-07)**. Baselines skip the agenda, the core/supporting/generic follow-up and the action/rhythm close. Open: haiku omits role-play for absent B2B users.
