# Practice and Review

## Content as data

Keep content in Git, reviewed like code. IDs are permanent: learner history points at them.

```yaml
id: regex-repetition
teaches: [repetition]
requires: [literals, boundaries]
items:
  - id: regex-repetition-plus
    prompt: "/^ca+t$/.test('caaat')"
    expect: "true"
    review: true
    hints:
      "false": "`+` means one or more of the previous character."
```

CI should fail when:

- an `expect` value does not match what the runtime returns;
- a prerequisite is unknown, or the graph has a cycle;
- the reference solution fails its tests, or the starter code passes them;
- an existing ID disappears.

If an edit changes what an item tests, give it a new ID. Fixing a typo keeps the old one.

## Prerequisite graph

Record what a lesson **teaches** and **requires**. A lesson is available when every required concept has
been learned. Keep the graph shallow and offer several available lessons at once, so one hard lesson
does not stop everything.

Decide what "learned" means before writing the unlock rule:

| Rule                         | Effect                                                    |
| ---------------------------- | --------------------------------------------------------- |
| Lesson passed                | Fast; later lessons may rest on forgotten material        |
| Passed and reviewed once     | Safer; needs other available lessons to fill the wait     |
| Always open, order suggested | Best for experienced learners; show missing prerequisites |

## Review scheduler

Start with fixed levels. They are easy to explain and debug, and good enough until you have real
review data. These delays and the halving rule are Execute Program's published ones; the rest is a
minimal design to adapt.

```ts
const DAY = 86_400_000;
const DELAY_DAYS = [1, 2, 7, 21, 60]; // level 0 is only reached by giving up

type Review = { level: number; dueAt: number; done: boolean };
type Outcome = "solved" | "gaveUp";

export const firstReview = (now: number): Review => ({
  level: 1,
  dueAt: now + DELAY_DAYS[1] * DAY,
  done: false,
});

export function review(item: Review, outcome: Outcome, now: number): Review {
  if (item.done || now < item.dueAt) return item; // early practice changes nothing
  const level =
    outcome === "solved" ? item.level + 1 : Math.floor(item.level / 2);
  if (level >= DELAY_DAYS.length) return { ...item, done: true };
  return { level, dueAt: now + DELAY_DAYS[level] * DAY, done: false };
}
```

Check that it holds: four on-time successes finish an item after 90 days (2 + 7 + 21 + 60), and giving
up at level 4 returns it to level 2.

Rules around the scheduler:

- **Only "give up" is a failure.** Log wrong attempts to improve hints and find bad grading, but do not
  shrink the interval if the learner then solves it.
- **Cap the daily queue** and show the most overdue items first. After a long absence, offer a short
  catch-up session, never a queue of 300.
- **Mix lessons** in one session, so the title does not give the answer away.
- **Let learners practice early.** It should not change the schedule.
- **Aim for about nine in ten correct.** Lower is discouraging; near 100% means reviews come too soon.
- **Store every attempt** (item, version, answer, outcome, time). You need it to change the schedule later.
- Inject the clock and test with synthetic learners: perfect, forgetful, absent for three months.

Vocabulary-style content needs denser schedules, because items do not reinforce each other. Move to a
fitted model such as [FSRS](https://github.com/open-spaced-repetition) only with enough review history to
show it does better.

## Writing exercises

| Stage        | Task                                        | Scaffolding  |
| ------------ | ------------------------------------------- | ------------ |
| **Predict**  | What does this print?                       | Full code    |
| **Modify**   | Change one behavior                         | Working code |
| **Complete** | Fill in the key line                        | Most of it   |
| **Write**    | Solve from a specification                  | Signature    |
| **Transfer** | Same concept in a new situation, days later | None         |

- The task states inputs, outputs and one example. It should not hide a puzzle in the wording.
- Test order follows the order a learner would solve it; show the first failure prominently.
- Write tests against behavior. Accept any correct solution, not the author's.
- Collect common wrong answers and write a hint for each. Ten good hints beat a general one.
- Watch three learners attempt it before publishing.

**Open-ended practice.** For learners past the basics, add katas: 30 to 60 minutes, repeated, no pressure, often
with no single right answer. The goal is what they learn, not the solution, so ask for a second approach or a short
reflection instead of only pass/fail. Dave Thomas's [CodeKata](http://codekata.com/) has 21, for example
Karate Chop (one binary search, five techniques), Data Munging (find what two programs share) and Business Rules.
Link to them; do not copy the text without permission.

Sources: [Execute Program](https://www.executeprogram.com/spaced-repetition),
[Exercism concept exercises](https://github.com/exercism/docs/blob/main/building/product/concept-exercises.md),
[Codecademy practice](https://www.codecademy.com/resources/blog/behind-the-build-smart-practice/).
Scheduler code, exercise stages and CI rules are this skill's own guidance.
