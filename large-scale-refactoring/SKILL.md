---
name: large-scale-refactoring
description: >
  Get a large-scale refactoring sponsored by the business and deliver it incrementally
  alongside features: build trust, find refactoring time, baby steps, team coordination,
  bubble context / strangler / feature toggles, warning signals, payback-period business
  case, refactoring bandwidth. Triggers: "the business won't give us time to refactor",
  "pitch a refactoring", "technical debt business case", "rewrite vs refactor", "big-bang
  rewrite", "strangler", "how do we refactor while shipping features". For the step-by-step
  dependency graph see `mikado-method`; for code smells see `clean-code`.
---

# Large-Scale Refactoring

Distilled from Philippe Bourgau's 15-post series _How to get sponsorship for a large-scale
refactoring_ (<https://philippe.bourgau.net/how-to-convince-your-business-to-sponsor-a-large-scale-refactoring/>).

## Why the business says no

- **Code mess is invisible** to non-developers, and slow, late, fire-fighting teams may be
  all they have ever known: improving code looks like pure cost.
- **They have been burnt**: a "one year to clean up" mandate that took two, delivered no
  value and new bugs. A large refactoring pitch sounds like a **tunnel** (unknown cost,
  features blocked, no exit if priorities change).
- Juniors without a track record pitch it worst, and are the likeliest to start a
  submarine latest-framework rewrite.

Sponsorship = **trust** × **a credible incremental path** × **numbers**. Fix them in that order.

If the debate is stuck on "how much debt" or "who wrote bad code", reframe it first: [references/technical-debt-as-translation.md](references/technical-debt-as-translation.md).

## Non-negotiables

1. **No big-bang, no submarine.** Every step keeps the system releasable; never hide the
   work by padding estimates (estimating time to do the job well is fine; hiding a
   refactoring is not, and you alone carry the failure).
2. **Prove incrementality before asking.** Refactor continuously in daily work first; it
   funds most of the work and proves you can deliver step by step.
3. **Present an opportunity or a danger, never a chore.** Talk business consequences, not
   technology.
4. **Back it with a payback period.** If the numbers argue against it, drop it: credibility
   is the asset.
5. **Do not abuse granted trust.** One misguided refactoring can end the partnership.

## 1. Earn trust ("badass developer")

Credible to the business: delivery track record, understands business constraints, ships
refactorings alongside features, says no when needed, trains others.

| Never                                                      | Always                                                        |
| ---------------------------------------------------------- | ------------------------------------------------------------- |
| Résumé-driven tech in production (experiment on slack)     | Steer decisions by business interest, no technical jargon     |
| Over-engineering / gold plating                            | Candor: say when you disagree or don't understand             |
| Features without agreed value                              | Strong opinions, weakly held; admit when you don't know       |
| Tunnel: hide when stuck (raise the alarm, backtrack early) | Say no to low-value work; challenge with open questions/risks |
| Break the build / deploy, then leave                       |                                                               |

## 2. Find the time without asking

- **Yesterday's weather**: plan next iteration from the _worst_ recent velocity; the slack
  that appears when things go well goes to refactoring.
- **Boy Scout rule**: leave every file a little better; team-agreed conventions and a
  static analyser define "better".
- **Refactoring inside feature work**: prefactor the code a story touches, as part of the story.

## 3. Work in baby steps

- Test, commit, integrate, ideally deploy every small change. Learn it in team TDD dojos;
  add a "revert if red for more than 2 minutes" constraint with continuous testing and
  automated refactorings only.
- Test too hard to pass? Stash it, refactor to make it easy, unstash: the **Mikado
  Method** (`mikado-method` skill).
- A step can be paused at any commit; the refactoring survives interruptions.
- Commit the refactoring (behavior unchanged) apart from the feature that pulled it.
  Refactoring is usually pulled by the gap between the current model and the one the
  next feature needs (one teacher per class → small groups).
- No tests and no seams? Golden Master first (functional logs diffed after each step,
  see `testing`), then Mikado or Strangler.

## 4. Coordinate the team

Without coordination, slack-time refactorings collide (same code, different directions)
and too many run at once (slow, high bus factor, can't refocus on an urgent one).

- A shared **design vision**: a sketch, a metaphor, a design-level Event Storming. Not a
  big design up front; refine as you go.
- **Mikado graphs on the wall**: everyone sees the frontier; boy-scout edits push the
  files on the graph in the agreed direction.
- **Metrics** to follow progress; limit concurrent large refactorings.

## 5. Pick an incremental pattern

Intermediate "Frankenstein" states (old and new coexisting) cost effort but are safer,
can stop at any point, and deliver value early.

| Pattern                   | When                                                    | How                                                                                     | Watch out                                                                                     |
| ------------------------- | ------------------------------------------------------- | --------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------- |
| **Talk to domain expert** | Code full of domain knowledge, expert available         | Remodel from the expert, not by replicating twisted legacy logic                        | Behaviour changes → integration surprises; experts are rare                                   |
| **Bubble context**        | You own the internals                                   | New clean namespace; rewrite a piece there; legacy delegates to it; repeat              | Need good delegation points and understanding of the old piece                                |
| **Strangler**             | Same interface for old and new                          | Wrap legacy; reimplement calls one by one in the wrapper; delegate the rest; delete old | Maintaining both + wrapper; stateful code; steps only as small as interface calls             |
| **Feature toggle**        | No path to ship increments to all users (e.g. NFR cost) | Runtime switch; beta testers get the new version                                        | Two versions long-term, switches, duplicated pipeline; use branch by abstraction, few toggles |

Toggles are painful; long-lived branches are worse.

**A coding agent is doing the migration, or left it half done?** Read [agent migrations](references/agent-migrations.md)
before answering: ban the old pattern with a CI rule and a shrinking ignore list, give the agent a throwaway migration
skill, and turn each shortcut it takes into another rule.

**Not sure where to start?** Build a
[Quality View](https://philippe.bourgau.net/a-quality-view-workshop-to-discuss-technical-excellence/) with the
team: modules as boxes sized by code, annotated with quality, tests, recent bugs and who can work on them.
Product people then mark the modules upcoming features touch, and everyone dot-votes the hotspots.

## 6. Pitch it

- **Opportunity**: a past refactoring here or in the industry and its business effect;
  the usual winning argument is a credible cut in the cost of bugs and new features.
- **Danger** (people work harder to avoid a loss than to gain): metaphors that land (one
  team pitched hand-written locks → actors as "handling all your email by phone"),
  technical debt as a contagious disease, recognised authorities' debt/productivity data,
  a debt simulation game, a well-chosen joke.
- Frame time and authority when presenting; keep it short.

## 7. Make the business case

1. **Define the refactoring** precisely first (small design session). Disagreeing
   estimates = under-designed.
2. **Refactoring cost** (one-off): team estimate in person-hours, ×2 safety margin.
3. **Non-refactoring cost** (per iteration): time on bugs/support caused by this code
   (ticket data or a few days of tracking) + productivity loss (estimate next
   iteration's tasks twice: as-is, and as if refactored; the difference).
4. **Payback period** = refactoring cost ÷ non-refactoring cost per period.
5. Too long? Compare with **product life expectancy** (assume it lives as long as it has
   lived), **split** into sub-steps that pay back sooner, re-check sampling, convert to
   money (wages, image cost of bugs, opportunity cost of features), or use a past
   similar refactoring as reference. Still bad → pick another improvement.
6. **Reference figures** (`meveillard`): 3 devs × 2 years of spaghetti → rescue costs
   ~€100K (1 person, 1 year) to ~€460K (2 people, 2 years), up to 10× the initial
   build on legacy, versus €10-20K for a modularity study before the first line. The
   worst refactoring is the one restarted two years later (Wegerich): fix the module
   boundaries, not only the code (`the-architect` modularity reference).

## 8. Act as business partners, and stay there

- **Negotiate debt interest up front**: "8 points in half the time for the trade show →
  OK, plus 2 points of cleanup in each of the next 4 sprints."
- **Decentralised decision rules**, agreed once, used without escalation ("if we can cut
  a minute off the build in under 16 h of work, do it").
- **Permanent refactoring bandwidth** as people, not percentages: "3 of 7 devs on
  technical work at any time". Easy to measure, no task switching, they can swarm on an
  emergency.
- **Spend it on high-ROI code**: hotspot analysis (change frequency × complexity), team
  `FIXME` + vote marks on painful code, degradation metrics. Trust built by one team
  dies when practices aren't handed over to newcomers.

## Benchmark

Scenario: `.benchmarks/scenarios/large-scale-refactoring-001-rewrite-pitch.md` · Run: 2026-12-07 · Log: `.benchmarks/runs/2026-12-07/out/large-scale-refactoring-001-rewrite-pitch.*`

| Model      | Without | With | Delta |
| ---------- | ------- | ---- | ----- |
| opus-5.5   | 83%     | 100% | +17%  |
| sonnet-5.5 | 83%     | 100% | +17%  |
| haiku-5.5  | 66%     | 100% | +34%  |

> **PASS (run 2026-12-07)**. Small lift; every baseline misses the payback-period business case.
