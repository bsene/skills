# AFK loops ("Ralph")

Run the same prompt repeatedly; each iteration the agent picks one task, does it,
commits. Source: [AI Hero](https://www.aihero.dev/).

## One iteration

1. Read the plan (PRD, issues) and the progress file.
2. Choose the next task: risky first, not easiest.
3. Explore, implement **one** task.
4. Run feedback loops (types, lint, tests).
5. Commit; append to progress; emit a completion sigil when the plan is done.

## Rules

- **HITL first** (run once, watch, refine the prompt), then **AFK** with a hard
  iteration cap (≈5–10 small, 30–50 large). Stochastic loops must not be infinite.
- Run in a sandbox (container) with edits auto-accepted; never with merge rights.
- **Small steps**: per-iteration startup cost is real, but big tasks mean rarer feedback
  and context rot. Bias small, especially AFK.
- **Risk order**: architecture, integration points, unknowns (spikes) high and HITL;
  UI polish and quick wins low and AFK. Integrate early, end to end.
- **Tracer bullets** in the prompt: build one thin path end to end, test it, then widen.
- **Quality is explicit** (see writing-for-agents) and the repo must already be clean:
  agents amplify entropy at dozens of commits per hour.
- Feedback loops cost compute, not tokens: typecheck script, unit tests, pre-commit hook
  that blocks bad commits, auto-format staged files, dev-server access for UI checks.
  Agents don't mind retrying, so hooks are high leverage.
- Notify yourself when the loop ends; review the commits when you return.

## Variants

Swap the task source (local PRD, GitHub/Linear issues) or the output (branch + PR per
iteration). Same shape works for coverage, lint-fix, duplication and code-smell loops:
"look at the repo, improve one thing, commit". Tickets published with a
`ready-for-agent` label: exclude the parent spec in the loop prompt or the agent tries
to build the whole spec in one run.
