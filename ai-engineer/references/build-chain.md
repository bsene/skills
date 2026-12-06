# Build chain

`grill → (spec → tickets) → implement → code-review → retro`. Each step has one job
and refuses the neighbours' jobs. Source: [AI Hero skills](https://www.aihero.dev/).

## Grill

- Questions come in **rounds**: each round is the whole frontier (every question whose
  prerequisites are settled). Count rounds, not questions; ~4 rounds is normal.
- Ends when the frontier is empty: no branch unvisited, no unstated assumption.
- Start in a fresh conversation, not on top of an agent-written plan.
- **Working if**: you disagreed at least once, you ended somewhere unexpected, you can
  defend each choice to someone absent.
- 200 questions = scope too large; split it first, grill each piece.
- **Ungrillable** questions (layout, feel, "one form or three pages?") → stop, prototype,
  come back with a one-line answer.
- With a repo: write each resolved term to `GLOSSARY.md` immediately (vocabulary only,
  no implementation notes). Write an ADR only when a decision is hard to reverse,
  surprising without context, and a real trade-off. Most sessions produce zero ADRs.
  Answer from the code whatever the code can answer; ask the human the rest.
- Don't clear after grilling: hand the same window to spec or implement.

## Wayfinder (multi-session planning)

A map of **decision tickets** on the tracker. Each ticket asks a question; its answer
is a decision, never a build slice. Done when nothing is left to decide. Then feed the
map issue to spec, not straight to implement.

## Prototype

Throwaway code that answers one named question. No tests, error handling, abstractions
or persistence. The answer goes into real code; the prototype goes on a branch as evidence.

## Spec

- Only when the build spans several sessions. Single-session: skip to implement.
- Records decisions already made, in the project's nouns. Asks no new questions. A line
  you never said is a defect.
- Sketch **seams** first and confirm them: prefer existing seams, highest possible,
  ideally one.
- Human reads two sections: seams and **out of scope** (refusals are the most useful lines).
- Spec surprises you → the grilling was too shallow.
- Refactor/module work: use implementation- and testing-decision sections; lasting
  architecture goes to ADRs, not the spec.
- Run spec and tickets in the same window (large tracker issues truncate on re-fetch).

## Tickets

- Each ticket: one **vertical slice** (schema + API + UI + tests), demoable alone, sized
  for one fresh context window, with explicit **blocking edges**.
- Present the numbered breakdown and get approval before publishing. Push back on
  over-decomposition (12 tickets for 3 lines) and layer-per-ticket splits.
- Prefactoring tickets go first.
- **Wide refactor exception** (rename/retype with huge blast radius): expand (new beside
  old) → migrate in batches, each blocked by expand → contract once no caller remains.
- Acceptance criteria must fail at the starting commit. Reject criteria already true,
  satisfiable only by another ticket, or merely restating the request.
- No file paths or line numbers in ticket bodies.
- Frontier = tickets whose blockers are closed. Close tickets yourself or nothing unblocks.
- Local tracker layout: `.scratch/<feature>/issues/<NN>-<slug>.md`, one file per ticket
  (a shared file races under parallel agents). GitHub: native sub-issues and
  `--blocked-by`, not "Blocked by" prose.

## Implement

1. Read ticket (+ spec), restate what will be built; never reopen the plan.
2. Red-green at the agreed seams, one slice at a time.
3. Typecheck and single test files often.
4. Full suite once at the end.
5. Review, then commit on the current branch (check the branch first).

One ticket per run; clear between tickets. >100k tokens per ticket is normal; if it
keeps blowing up, split the ticket instead of raising effort. Never run parallel
sessions in one checkout (shared index, HEAD, stash); use worktrees + one integration
branch, and remember `refs/stash` is shared across worktrees.

## TDD rules

- Test names read as capabilities, not internals.
- Anti-patterns: implementation-coupled (breaks on rename, mocks internals, asserts call
  counts), tautological (expected value computed like the code), horizontal (batch of
  tests before any code).
- Skip the loop for config, wiring, glue, plain CRUD: no independent source of truth.
- Browser/E2E tests after the behaviour works, not first.

## Code review

- Needs a fixed point (`main`, a commit, `HEAD~5`); refuse a bad ref or empty diff.
- **Standards**: repo docs (`CODING_STANDARDS.md`, `CONTRIBUTING.md`) override; baseline
  is Fowler's smells (mysterious name, duplicated code, feature envy, data clumps,
  primitive obsession, repeated switches, shotgun surgery, divergent change, speculative
  generality, message chains, middle man, refused bequest), each labelled "possible".
- **Spec**: missing/partial requirements, scope creep, wrong implementation; quote the
  spec line. No spec → say so, don't infer requirements.
- Each axis in its own sub-agent; report worst issue per axis, no blended verdict.
- Sub-agents must not re-invoke review or spawn more agents.
- Skip anything the linter enforces. Every finding carries a citation; verify it.

## Diagnose a hard bug

Gate: no theory until a **tight loop** exists: one named command, already run, red on
this bug. Tight = seconds, deterministic, asserts the exact symptom, runnable without
a human. Loop options, preferred first: failing test at a seam → curl script → CLI +
snapshot diff → headless browser → replayed capture → throwaway harness → property/fuzz
→ `git bisect run` → old-vs-new differential → human-in-the-loop script.

Phases: repro → minimise (every element needed) → 3–5 ranked falsifiable hypotheses
shown before testing → probes one variable at a time, logs tagged `[DEBUG-xxxx]` →
regression test (only at a seam that exercises the real call pattern; else report the
missing seam) + fix → cleanup (tag grep empty, commit names the winning hypothesis).
Flaky bug: raise the reproduction rate (loop, parallelise, stress, sleeps).
Can't build a loop → stop, list attempts, ask for access/artifacts.

## Retro and triage

- **Retro** reads the session log, finds struggles, proposes environment fixes (a check,
  a pointer, a `CODING_STANDARDS.md` rule), most severe first; changes nothing until picked.
- **Triage** only for issues you didn't write: recommend category + state with reasons,
  apply nothing until approved. Self-made tickets are already agent-ready.

## Handoff

Only when work must travel (new harness, directory, colleague, forked side task): one
markdown file in the OS temp dir. Otherwise stay, `/clear`, `/compact`, or use a subagent.
