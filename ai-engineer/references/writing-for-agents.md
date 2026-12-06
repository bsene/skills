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

## Plan mode prompting

Use plan mode for real changes (not for grilling). Ask for concise plans, clarifying
questions, and the summary at the end. Dictation is fine; grammar doesn't matter.
