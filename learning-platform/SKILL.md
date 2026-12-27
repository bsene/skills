---
name: learning-platform
description: >
  Design and build interactive learning platforms, especially for programming: lesson formats,
  exercises with automated feedback, prerequisite graphs, spaced-repetition reviews, in-browser or
  sandboxed code execution, interactive screencasts, mentoring, progress and pricing. Uses lessons
  from Execute Program, Codecademy, Exercism, Scrimba and Docstring. Use when planning, building or
  reviewing a course site, coding tutor, exercise runner, kata or quiz app, or e-learning MVP.
  Not for writing a tutorial or docs page (repo-docs), LLM quality evals (llm-evals), or general
  API and test design.
---

# Learning Platform

Build the smallest thing that makes a learner **produce an answer, get useful feedback, and still
remember it later**. Video hosting, badges and dashboards are secondary to that loop.

```text
explain briefly -> learner produces -> run and check -> feedback -> schedule review -> unlock next
```

## Start here

1. **Name the learner and the outcome.** "Working JS developers can read and write regexes" is
   usable; "learn to code" is not. Beginners and professionals need different products.
2. **Pick one core loop** from the table. Each platform below is good at one thing. Copying all five
   gives you five half-built products.
3. **Ship one complete course** through that loop before building authoring tools or a catalog.
   Scrimba spent most of 2017 as a general recording tool with little traction; its first full
   course then tripled its users in a week.
4. **Measure learning**, not only activity (see [Measure](#measure)).

## Choose the core loop

| If the main problem is…                   | Loop                                             | Learn from          | Main cost                                   |
| ----------------------------------------- | ------------------------------------------------ | ------------------- | ------------------------------------------- |
| Professionals forget syntax and APIs      | Tiny executable prompts + scheduled reviews      | **Execute Program** | Careful authoring; weak for broad design    |
| Beginners need a guided path and momentum | Lesson, quiz, project in a browser workspace     | **Codecademy**      | Content volume; learners can follow blindly |
| Learners want fluency and idiomatic style | Exercises with tests, analysis, then mentors     | **Exercism**        | A toolchain per language; mentor supply     |
| Teaching depends on watching someone code | Recorded editor events the learner can take over | **Scrimba**         | A custom player and recorder                |
| Learners quit when stuck alone            | Video + exercises + live group mentoring         | **Docstring**       | Human time grows with learners              |

How each one works, its trade-offs and sources: [platform-teardowns.md](references/platform-teardowns.md).

If two loops seem necessary, make one the core and add the other as a thin layer: for example,
exercises as the core with one weekly group session.

## MVP scope

| Build now                                              | Defer until learners ask or data shows the need |
| ------------------------------------------------------ | ----------------------------------------------- |
| 1 course, 10-20 short lessons, content as files in Git | Authoring UI, multi-course catalog              |
| 1 exercise type, checked automatically                 | Many exercise types                             |
| Hand-written hints for the common wrong answers        | AI tutor                                        |
| Prerequisite links between lessons                     | Adaptive learning paths                         |
| Review queue, if retention is the promise              | Tuned forgetting models                         |
| Progress saved per learner                             | XP, levels, badges, streaks                     |
| A way to ask a human                                   | Forum, mentor marketplace                       |

Validate the content before the platform: run the first lessons with five learners using a plain
page and an existing playground, and watch where they stall.

## Design rules

1. **Production before explanation runs long.** A few sentences, then the learner writes or predicts
   something. Execute Program lessons take about five minutes.
2. **One new idea per lesson.** Declare prerequisites as data. An exercise that needs an untaught
   concept is a content bug.
3. **Separate learning from practice.** Learning exercises introduce one concept with scaffolding;
   practice exercises combine known concepts without prompting.
4. **Forgive typos, not misunderstanding.** Syntax errors and retries must not count as forgetting.
5. **Feedback has tiers.** Test result first, then a targeted hint, then an explanation, then the
   solution, then a human. Let learners reach the solution; record that they did.
6. **Recommend, rarely lock.** Default to a guided order and offer a way out, as Exercism does with
   its practice mode.
7. **Every sample is executed in CI.** A wrong example costs more trust than a missing one.
8. **Progress means retention.** If "complete" fires after one pass, learners leave before reviews
   do their work.

Data model, prerequisite graph and tested scheduler:
[practice-and-review.md](references/practice-and-review.md).

## Running learner code

Choose the cheapest option that supports the subject:

| Subject                             | Run it in                                             | Watch out for                                      |
| ----------------------------------- | ----------------------------------------------------- | -------------------------------------------------- |
| JS, regex, HTML/CSS                 | Browser: worker or sandboxed iframe on another origin | Infinite loops: terminate the worker               |
| Python basics, SQL                  | Browser: WebAssembly (Pyodide, SQLite)                | Download size, missing packages, interrupts        |
| Node servers, npm, bundlers         | WebContainers                                         | Commercial licence, cross-origin isolation headers |
| Compiled languages, trusted grading | Server: one throwaway sandbox per run                 | Cost, abuse, cold starts                           |

Results produced in the browser can be forged. That is fine for practice; re-run on the server for
anything that grants a certificate, ranking or money. Never run learner code in your web server's
process, or in a container that has network access, secrets or the Docker socket.

Limits, result format, feedback pipeline: [code-execution.md](references/code-execution.md).

Interactive screencasts (record events, seek, let the learner fork the code):
[interactive-screencasts.md](references/interactive-screencasts.md).

## AI features

Use AI after deterministic checks, never as the only judge of code that tests can check. Give it the
exercise, the learner's code and the failing test. Ask for the next hint, not the solution.
Codecademy generated quiz explanations with AI at scale and added thumbs up/down to catch bad ones.
Evaluate tutors for wrong explanations and leaked solutions; see the `llm-evals` skill.

## Measure

| Question             | Metric                                                             |
| -------------------- | ------------------------------------------------------------------ |
| Do they remember?    | Success on first attempt at reviews 1 week and 1 month later       |
| Can they transfer?   | Pass rate on a new problem that uses the concept, with no scaffold |
| Where do they stall? | Per exercise: attempts, "show solution" rate, exits                |
| Is content broken?   | Correct answers rejected; learner reports per 1,000 attempts       |
| Does it hold them?   | Return in week 2; share finishing the _first_ module               |

Lesson completions, time on site and streaks do not show learning. An exercise almost everyone passes
at once may be too easy; one with many exits needs a hint or an earlier lesson.

## Before launch

- [ ] Keyboard-only use works, including leaving the code editor (Tab must not trap focus)
- [ ] Results are announced to screen readers and not shown by color alone; videos have captions
- [ ] Work is saved automatically; a refresh or crash loses nothing
- [ ] An infinite loop, huge output and a fork bomb each end with a clear message
- [ ] Learners can export or delete their data; extra rules checked if minors use it
- [ ] Certificates state what was assessed, not just that pages were opened
- [ ] Content is yours or licensed: study other platforms' mechanics, do not copy their lessons

## Reviewing an existing platform

Take one real lesson and walk the loop as a learner: when do they first produce something, what do
they see after a wrong answer, what happens a week later? Report the weakest link first, with the
exact screen or exercise, and propose one change with a metric. Do not list missing features.

## Benchmark

Scenario: `.benchmarks/scenarios/learning-platform-001-sql-mvp.md` · Run: 2026-12-27, mean of 3 runs, graded by the same model · Log: `.benchmarks/runs/2026-12-27-learning-platform/`

| Model                    | Without | With | Delta |
| ------------------------ | ------- | ---- | ----- |
| deepseek-v4.1-flash-1214 | 79%     | 100% | +21%  |

> **PASS (run 2026-12-27)**. Baselines most often count typos as forgetting and skip testing lessons with real learners.
