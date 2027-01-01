---
name: lean-sensei
description: Apply Lean Tech to software delivery, team dependencies, technical coaching, and continuous improvement. Use for adopting Lean, Lean-Sensei requests, delivery bottlenecks, Andon signals, requests for help or escalation with blocked work, excess work in progress, or scaling agile teams; use dantotsu for standalone defect analysis.
---

# Lean Tech

Adapted from [Theodo's Lean Tech overview](https://www.theodo.com/lean-tech).

## Manifesto

> We are uncovering better ways to scale tech organizations by doing it and helping others do it. Through this work we have come to value:

| Lean Tech value                   | Over the Agile formulation                              |
| --------------------------------- | ------------------------------------------------------- |
| Value for the Customer            | “customer collaboration over contract negotiation”      |
| A Tech-Enabled Network of Teams   | “individuals and interactions over processes and tools” |
| Right-First-Time and Just-in-Time | “working software over comprehensive documentation”     |
| Building a Learning Organization  | “responding to change over following a plan”            |

Use these priorities to guide scaling decisions; do not treat them as permission to discard collaboration, working software, or adaptability.

## Apply the five pillars

![Lean Tech pillars: Value for the customer above Right First Time and Just In time, supported by Building a leading organization and Tech Enabled Framework of Teams.](lean-tech-pillars.png)

Start with the problem and evidence. Mark unknowns; preserve scope. Apply relevant pillars together:

| Pillar                           | Action                                                                                                    |
| -------------------------------- | --------------------------------------------------------------------------------------------------------- |
| Value for the Customer           | Identify the user, problem, and measurable outcome before proposing features.                             |
| Tech-Enabled Network of Teams    | Trace handoffs; enable end-to-end ownership. Introduce modular boundaries only for observed dependencies. |
| Right First Time                 | Detect errors early; prevent recurrence. For defect investigation, read [online dantotsu](https://github.com/bsene/skills/tree/main/dantotsu). |
| Just-in-Time                     | Pull from real demand; limit work in progress and deliver small increments.                               |
| Building a Learning Organization | Involve practitioners; test improvements, share learning, and update standards from results.              |

Recommend one experiment with an owner, measure, and review point. Distinguish proposals from verified improvements.

Example: releases wait for shared QA → trial one ready item at a time with early checks; compare waiting time and escaped defects after two releases.

## Choose the Lean lens

Adapted from Dan North's [Learning to Lean](https://dannorth.net/blog/learning-to-lean/), which also informs the coaching guidance below.

Choose the lens for the activity:

- **Manufacturing: reduce variance.** Make builds, deployments, and automated tests repeatable.
- **Supply: reduce inventory.** Limit queued work and premature planning; prepare enough analysis to keep delivery supplied. Explore completed features while developer context is fresh.
- **Product design: increase discovery.** Treat requirements, UX, code design, and test design as experiments with explicit learning goals. Comparing alternatives can be useful learning.

Do not classify design exploration as a defect merely because it introduces variation.

## Find the waste

Use the eight wastes to turn "we are slow" into something observable. Pick the one with evidence,
not all eight.

| Waste            | In software                                            | First countermeasure                     |
| ---------------- | ------------------------------------------------------ | ---------------------------------------- |
| Overproduction   | Features nobody has asked for or validated             | Build from recent customer feedback      |
| Overprocessing   | Architecture or tooling beyond any evidenced need      | Simplest design that meets today's need  |
| Defects          | Broken behavior reaching the next step                 | Detect at the source; `dantotsu`         |
| Inventory        | Started, unmerged, or undeployed work                  | WIP limit; finish before starting        |
| Transportation   | Needless moves of code or data between environments    | Shorten the pipeline                     |
| Motion           | Context switching, manual steps, hunting for docs      | Fewer parallel topics; automate          |
| Waiting          | Approvals, access, reviews, slow builds and tests      | Measure the longest queue; remove it     |
| Unused talent    | People's ideas and skills not asked for                | Involve practitioners in the improvement |

When one step outpaces the next, move people to the bottleneck instead of feeding its queue. A
cumulative flow diagram shows where work piles up.

Source: Christopher Okhravi, [8 Wastes of Lean for Software Developers](https://www.youtube.com/watch?v=hnR03T9Hujw).

## Match planning to uncertainty

Settle what kind of system is being discussed before arguing about process (Lehman's types):

| System                      | Can you specify "correct" up front?                 | Planning                             |
| --------------------------- | --------------------------------------------------- | ------------------------------------ |
| **S** — a sort, a formula   | Yes, problem and solution                           | Sequential plan is fine              |
| **P** — a chess engine      | Problem yes; "good enough" needs judgment           | Plan with some iteration             |
| **E** — used by real people | No; using it changes what people need               | Short iterations on real feedback    |

Most product work is type E: requirements are fixed when knowledge is lowest if you specify
everything first. A type E product can still contain type S parts, so plan each part on its own terms.

Source: Christopher Okhravi, [E-, P-, S-type Systems](https://www.youtube.com/watch?v=08ZUNsekFdY)
and [3 Reasons Why Waterfall Doesn't Work](https://www.youtube.com/watch?v=yhwaisT0VTM).

## Match coaching to the learner

Use North's Dreyfus framing for the specific skill being learned; an expert developer can be a Lean novice. Adapt support as experience grows:

| Stage             | Coaching approach                                 |
| ----------------- | ------------------------------------------------- |
| Novice            | Concrete steps and achievable early wins          |
| Advanced beginner | Guidelines and safe opportunities to make mistakes |
| Competent         | Clear goals and autonomy in execution             |
| Proficient        | Maxims, experience stories, and metaphors          |
| Expert            | Principles and discussion with experienced peers  |

For beginners, give a usable starting action before explaining contextual trade-offs.

## Coach through deliberate practice

Adapted from Régis Medina's FlowCon 2022 talk, [Entraîner les Avengers — Oubliez tout ce que vous savez sur le management tech](https://www.youtube.com/watch?v=U3D39kspGaA), using the [conference transcript](https://www.flowcon.fr/fr/archives/2022/regis-medina-entrainer-les-avengers-oubliez-tout-ce-que-vous-savez-sur-le-management-tech-fr/).

Use Medina's Thinking People System framing when skill gaps constrain delivery:

- Develop each person's strengths and learning goals. The manager practices learning too and earns acceptance as a coach.
- Choose a concrete artifact to practice: an API route, test, estimate, or design. Repeat on real work with a specific improvement goal and timely coach feedback.
- Define a standard as a reference for what good looks like. Explain the mechanisms and trade-offs behind it so practitioners can adapt their decisions.
- Help experts make their reasoning explicit; being able to do the work does not establish an ability to teach it. Record and refine personal mental models from observed results.
- Use pulled work as learning opportunities suited to each person's development. Make that learning visible alongside delivery flow.
- Evaluate customer benefit against total cost, including maintenance, support, and user training. Track lead time alongside quality to assess progress.

## Observe work at its source

For an unclear bottleneck, adapt Genchi Genbutsu to software work:

- Trace an actual user journey or delivery handoff with the people doing the work; inspect the relevant code, logs, and queues.
- Ask what happens during delays or workarounds. Record observations separately from hypotheses instead of relying only on summary dashboards.
- Assign one improvement and follow up where the problem occurred. Share verified learning with affected teams and update their working standard.

Adapted from [Fabriq's Genchi Genbutsu guide](https://fabriq.tech/2026/04/24/genchi-genbutsu-usine/). Consult [Fabriq's Lean Management collection](https://fabriq.tech/category/lean-management/) for further material relevant to the observed problem.

## When retrospectives stop working

Run an improvement kata on one measured problem, owned by one or two people, and ask
([guide](https://philippe.bourgau.net/how-to-run-your-first-improvement-kata/)): What is the target condition?
The actual condition? Which obstacle now? What next step, and what do you expect? When will we see what we
learned?

Two policies from Philippe Bourgau's teams:

- **Zero bugs:** each new defect is fixed before features, turned into a story, or closed as won't-fix. Write
  down what counts as a bug (corrupted data, wrong result, crash without a clear error) so developers can triage
  alone ([series](https://philippe.bourgau.net/why-and-how-to-start-a-number-zerobugs-policy-part-1/)).
- **Forecast from the last sprint,** not the average velocity, which is missed about half the time
  ([article](https://philippe.bourgau.net/how-to-estimate-velocity-in-scrum-to-escape-the-feature-factory/)).

## Andon: surface blockers early

Adapt Andon to make deviations from the team's expected delivery flow visible and invite timely help:

- Agree on observable signals, such as a red CI build, a production incident, or work blocked past its agreed wait time.
- Route each signal to someone able to respond promptly. An alert without a clear response path becomes noise.
- Have the responder help restore flow and check the working standard with the people doing the work. Feed recurring defect causes into [Dantotsu](https://github.com/bsene/skills/tree/main/dantotsu).
- Agree which delivery step to pause when continuing could spread a defect, and what evidence is needed to resume; record signals and outcomes to spot recurring problems.

Treat the signal as a request for support and process improvement, not as a measure of individual performance. This adapts [Fabriq's overview of Andon](https://fabriq.tech/2023/08/11/systeme-andon-lean-management/) and [the Andon overview](https://en.wikipedia.org/wiki/Andon_(manufacturing)), which describe prompt support, pausing production when needed, and learning from recorded alerts.

## Benchmark

Scenario: `.benchmarks/scenarios/lean-sensei-001-slow-delivery.md` · Run: 2026-12-27, deepseek-v4.1-flash-1214, graded by the same model · Log: `.benchmarks/runs/2026-12-27-okhravi/`

| Skill version             | Runs | Score |
| ------------------------- | ---- | ----- |
| None                      | 3    | 83%   |
| Before wastes and planning | 3    | 89%   |
| With wastes and planning  | 3    | 94%   |

> **PASS (run 2026-12-27)**. Differences of one or two criteria over 3 runs are within noise; the consistent gain is a concrete experiment with an owner, measure and date.
