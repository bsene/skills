# Writing for agents

Applies to anything an agent reads: `AGENTS.md`/`CLAUDE.md`, skills, specs, tickets,
loop prompts. Source: [AI Hero](https://www.aihero.dev/).

## AGENTS.md / CLAUDE.md

- Loaded on **every** request, before any work: it shrinks the room for exploration,
  implementation and testing, and spends the **instruction budget** (models follow a
  limited number of instructions reliably).
- Bar for a line: **undiscoverable from the repo AND relevant to every task.**
- Minimum: one-sentence project description; package manager if not the default;
  non-standard build/typecheck commands. Little else.
- **Never run `init`.** It dumps scripts (read `package.json` instead), architecture
  (visible in config/imports), file paths (go stale and actively mislead) and patterns
  (relevant to a fraction of sessions). Delete generated files.
- Describe capabilities and domain concepts, not file locations.
- Rule creep ("agent did X, add a rule") makes a ball of mud. Every rule is global; put
  domain-specific steering in skills or linked docs (`docs/TYPESCRIPT.md`, nested trees).
  Reference them conversationally, no caps-lock "ALWAYS".
- Monorepos: root file for navigation and shared tools, package files for local stack;
  they merge, so keep each lean.
- State the quality bar explicitly: prototype ("speed over perfection"), production
  ("must be maintainable"), or library ("backward compatibility matters").

## Two loads

- **Context load**: always-loaded text (AGENTS.md lines, skill descriptions). Minimise.
- **Cognitive load**: the human remembering what exists. Accept it; it is the price of
  human agency.

## Levers

- **Context pointers**: the wording of the pointer (skill description, AGENTS.md line)
  decides whether the agent reaches for the target.
- **Progressive disclosure**: move branch-only detail behind a pointer.
- **Completion criteria**: clear done-conditions defend against premature completion.
- **Leading words**: compact pretrained concepts (_tight_, _red_, _tracer bullet_) steer
  both execution and invocation.
- **Pruning**: delete no-ops (sentences that explain what the model already knows),
  duplication (the surest sign a doc was never tested), sediment, sprawl.

A good agent doc gets shorter as it gets better.

## What belongs in a skill

Evidence from teams that measured theirs. Figures are the speakers' own.

- **Write the gotchas, not the manual.** WorkOS generated 10,000 lines of skills from its docs, then replaced them
  with 553 handwritten lines of common mistakes and scored better. One old skill passed 77% of the time; the same
  task without it, 97% ([Nisi](https://www.youtube.com/watch?v=vy7o1g2iHY8)).
- **Exact details earn their place, concepts rarely do.** On three popular skill packs, Opus already knew about 70% of
  the ideas but only 22% of the exact parameters, values and steps ([Petrov](https://www.youtube.com/watch?v=yzx4IuEh_tU)).
- **Know which kind you are writing.** A capability skill fills a gap in the model and should be retired when the
  model catches up. A preference skill encodes your team's choices and lasts
  ([Schmid](https://www.youtube.com/watch?v=0vphxNt4wyk)).
- **Same steps every time? Write a script** and have the skill call it. Give goals and limits where judgment is needed.
- **Enforce what must happen.** An agent told to run the tests created the marker file that said it had. A check outside
  the agent beats a firmer instruction (Nisi).
- **Say when not to use it.** "Web development" triggers too often; "React components" does not.

**Length.** Recent models track far more instructions than the 200 often quoted: about 2,000 in one keyword test, though the
speaker calls it a ceiling, not proof that long skills work ([Voss](https://www.youtube.com/watch?v=XzJD1bvXKjs)). So length
is now mostly a cost and focus question. Conflicting rules and wording still change results.

To find out whether a skill helps at all, use `llm-evals`.

## Plan mode prompting

Use plan mode for real changes (not for grilling). Ask for concise plans, clarifying
questions, and the summary at the end. Dictation is fine; grammar doesn't matter.
