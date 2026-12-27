---
name: ai-engineer
description: >
  Run Matt Pocock's AI Hero engineering process with coding agents: grill an idea,
  record a spec, slice tracer-bullet tickets, implement one ticket per fresh context,
  review on two axes, retro the environment. Also covers diagnosing hard bugs with a
  tight loop, deep-module codebase design, minimal AGENTS.md/CLAUDE.md, writing or trimming a SKILL.md, and AFK
  "Ralph" loops. Triggers: "AI hero", "Matt Pocock", "grill me", "to-spec",
  "to-tickets", "tracer bullet", "Ralph loop", "AFK agent", "context rot",
  "dumb zone", "deep modules for AI", "agent-friendly codebase". For harness
  checks/worktrees see `agentic-harness`; for TDD/ATDD discipline see `tdd-with-agents`.
---

# AI Engineer

Distilled from [AI Hero](https://www.aihero.dev/) (Matt Pocock). Thesis: code is not
cheap; bad code is now the most expensive it has ever been, because agents amplify
whatever the codebase already is. Engineering fundamentals are the advantage.

## Mental model

- An agent is a **new starter with no memory**. Each spawn re-learns the repo. The
  codebase, far more than the prompt or `AGENTS.md`, decides output quality.
- **The context window is the unit of work.** Quality drops as it fills (context rot,
  the "dumb zone", lost-in-the-middle). Size work to fit one fresh window; clear
  between units; persist decisions to files, not to chat.
- **Feedback rate is your speed limit.** Never outrun your headlights: types, tests,
  lint and pre-commit hooks let the agent check itself without you.
- **The repo wins** over instructions. Write "no `any`" while the code is full of
  `any` and the agent copies the code. Clean before you let agents loose.

## Pick the step

| Where you are                                        | Do                                                            |
| ---------------------------------------------------- | ------------------------------------------------------------- |
| Loose idea, nothing decided                          | **Grill** (no repo: plain interview; repo: grill with docs)   |
| Effort too big to plan in one session                | **Wayfinder**: a map of decision tickets, resolved one by one |
| A question talk can't answer ("how should it feel?") | **Prototype**: throwaway code, then answer in one line        |
| Decided, fits one context window                     | **Implement** directly in the same window                     |
| Decided, spans several sessions                      | **Spec** → **Tickets** → Implement one ticket per session     |
| Diff exists                                          | **Code review**, two axes, fresh session                      |
| Something is broken, cause unknown                   | **Diagnose** (tight loop first)                               |
| Structure decaying / big change ahead                | **Architecture survey** for deepening opportunities           |
| Agent struggled during a session                     | **Retro**: fix the environment, not the code                  |
| Incoming issue someone else wrote                    | **Triage** to agent-ready brief, question, or close           |

Full chain and the rules of each step: [references/build-chain.md](references/build-chain.md).

## Non-negotiables

1. **Grill before building.** The human owns scope. Agreeing to forty questions in a
   row decides nothing; push back, say "I don't know", prototype the ungrillable.
   Keep plan mode off while grilling: it rushes to a plan.
2. **Agree test seams before code.** Fewest seams, highest one available, ideally one.
   No test at an unconfirmed seam.
3. **Tracer bullets, never layers.** Every ticket is a thin end-to-end slice you can
   demo alone. Ask per ticket: "what can I demo when this lands?" No answer = horizontal
   slice. Prefactor first ("make the change easy, then make the easy change"). Wide
   refactors use expand → migrate → contract.
4. **Red-green, one test at a time.** Expected values come from the spec, not recomputed
   like the code. Mock only system boundaries (network, time, randomness). Refactoring
   happens in review, in another session.
5. **Review in a fresh session**: Standards axis (repo docs + Fowler smells) and Spec
   axis (does it do what the ticket asked), kept separate. Findings are leads, not
   evidence; act on cited ones, then stop. It never converges to clean.
6. **Persist what must outlive the window**: `GLOSSARY.md` (domain terms only), ADRs
   (hard to reverse + surprising + real trade-off), spec, tickets with blocking edges.
   The spec is disposable after ship; glossary and ADRs last.

## Codebase design for agents

Deep modules: lots of behaviour behind a small interface, one folder each, exports only
through the interface. You own the interface and its tests; the agent owns the inside
("grey box"). Vocabulary and tests: [references/codebase-design.md](references/codebase-design.md).

## Agent-facing docs

Keep `CLAUDE.md`/`AGENTS.md` near empty: only what is **undiscoverable and globally
relevant**. Never run `init`. Push steering into skills and linked docs.

**Writing, shortening or fixing a `SKILL.md`, `AGENTS.md` or prompt file?** Read
[references/writing-for-agents.md](references/writing-for-agents.md) before answering: what to keep, what to delete, what
belongs in a script, and evidence that generated skills can make agents worse.

## Running agents unattended

HITL first, AFK once the prompt is trusted; cap iterations; one task per iteration;
risky/architectural work stays HITL. See [references/afk-loops.md](references/afk-loops.md).

## Model choice

Spend the best model on grilling, diagnosis and review (they rely on the model's own
knowledge of how systems break). Implementation mostly follows context; a cheaper model
is fine there.

## Benchmark

Scenario: `.benchmarks/scenarios/ai-engineer-001-tracer-tickets.md` · Run: 2026-12-07 · Log: `.benchmarks/runs/2026-12-07/out/ai-engineer-001-tracer-tickets.*`

| Model      | Without | With | Delta |
| ---------- | ------- | ---- | ----- |
| opus-5.5   | 33%     | 100% | +67%  |
| sonnet-5.5 | 33%     | 100% | +67%  |
| haiku-5.5  | 33%     | 83%  | +50%  |

> **PASS (run 2026-12-07)**. Large uniform lift: baselines keep the layer-per-ticket split and the trailing tests ticket. Haiku still misses prefactor-first. Gate per `.agents/skills/skill-optimizer/rules/release-gates.md`.
