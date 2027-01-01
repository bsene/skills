# Teaching TDD and Refactoring to a Team

Learning hours and ensemble are summarised from [sammancoaching.org](https://sammancoaching.org/) (Samman Technical Coaching Society,
[CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/)). Method book: Emily Bache,
[Technical Agile Coaching with the Samman Method](https://leanpub.com/techagilecoach).

Two parts: **Learning Hours** teach a skill on exercises; **Ensemble Working** applies it with the coach
in the team's production code.

## Learning Hour

About an hour, one specific learning goal, usually shaped by Sharon Bowman's
[4C model](https://sammancoaching.org/activities/4C_model.html):

| Step              | Do                                                                                                             |
| ----------------- | -------------------------------------------------------------------------------------------------------------- |
| Connect           | Short warm-up: link to what people already know and want to learn; build safety                                |
| Concept           | Explain interactively, often with a coding demo; avoid pure lecture                                            |
| Concrete practice | Hands-on, often a [kata](https://sammancoaching.org/kata_descriptions/); narrow it with rules or starting code |
| Conclusions       | Reserve time to reflect and make an action plan                                                                |

Ready-made material: [learning hours](https://sammancoaching.org/learning_hours/) (for example
[test design](https://sammancoaching.org/learning_hours/test_design.html)) and the
[code smells and refactorings reference](https://sammancoaching.org/reference/).
Katas: timebox 30-60 minutes, use TDD, reflect, restart from scratch next time.

## Ensemble Working

Whole team, same task, same time, one computer ([definition](https://sammancoaching.org/reference/ensemble_definition.html)).

- Roles: **typing** (keyboard), **talking** (states goal and direction), **supporting** (review, questions, ideas).
- Rotate every 3-10 minutes so everyone takes each role.
- A facilitator helps teams new to it.

## With coding agents

The Society's [statement on agentic AI](https://sammancoaching.org/society/agentic_ai.html) (October 2026):
ensemble tends to break down with AI tooling (delay, communication overload), katas are too small to
challenge, and TDD changes when the agent writes code and tests. Practices are still experimental.
For trusting agent-written tests, see [ai-agent-testing.md](ai-agent-testing.md).

## Team burnt by bad TDD, or stuck on legacy code

From Philippe Bourgau's [XP Coaching Blog](https://philippe.bourgau.net/).

Do not sell TDD; fix the team's pains
([article](https://philippe.bourgau.net/how-to-coach-a-team-that-has-been-burnt-by-bad-tdd/)):

1. Observe first: pain-gathering workshop, one-to-ones, a few hours pairing with each member.
2. Plan around the worst pains, without programming where possible (e.g. a test strategy workshop).
3. Pitch pain, then fix, then extra benefits; offer a trial session if they hesitate.
4. Start with TDD katas, then mix pain-fixing katas with mob sessions on production code.

For legacy code, teach one technique that ships a feature
([Gilded Rose walkthrough](https://philippe.bourgau.net/initiate-your-team-to-tdd-for-legacy-code-with-the-gilded-rose-kata/)):

1. Refactor in a pair or mob, as little as possible, to add an extension point (a temporary Golden Master helps).
2. Build the feature with TDD behind that extension point, then plug it in.
3. Check the whole system with whatever tests exist; repeat if it fails.
4. Close with a mini-retro: what did you do, learn, still find puzzling, decide? Mostly listen.

## Coach's communication

Coach by example: the team copies how you collaborate. Worth practicing: facilitation, non-violent
communication, and code review comments as observation, feeling, need, suggestion (the author keeps
ownership). More techniques:
[The Secrets of Tech Coaching](https://philippe.bourgau.net/the-secrets-of-tech-coaching-better-communication-skill/).

## Run a team coding dojo (randori)

2 hours every 2 weeks, one computer, TDD
([guide](https://philippe.bourgau.net/how-to-start-a-team-coding-dojo-randori-today/)):

- 5 min intro (last retro's decisions), 5 min pick a problem, ~100 min coding, 10 min retro: what did we
  do, learn, still find puzzling, decide?
- Pairs rotate every 5 minutes. Start with an easy kata (Roman Numerals); skip error handling.
- "TDD doesn't work in real life": listen, take long debates offline, explain that the dojo is deliberate
  practice, then mob on real code early
  ([article](https://philippe.bourgau.net/how-to-handle-tdd-does-not-work-in-real-life-during-code-katas/)).

## Team habits

- **Coding standards:** not a brainstorm. Agree in mob sessions on real code, or asynchronously: chat, then a
  PR adding the rule
  ([article](https://philippe.bourgau.net/3-good-and-bad-ways-to-write-team-coding-standards-and-conventions/)).
- **Code reviews:** review others first, or ask for reviews of your code; start with low-tech tools; try it as
  a retro experiment ([article](https://philippe.bourgau.net/how-to-get-your-team-to-do-code-reviews/)).
- **Mob rules:** a code retreat of one-hour experiments, then a retro to agree
  ([article](https://philippe.bourgau.net/how-to-help-a-team-to-find-their-preferred-mob-programming-rules/)).

## When the team resists

Pair on their work to see their context, wait for a problem they feel, propose a 1-2 week measurable
experiment, bring a former coachee
([7 tricks](https://philippe.bourgau.net/7-tricks-to-influence-a-team-resisting-to-change/)). Work with
volunteer teams only; one laggard is fine, spend your time on the others; leaving is an option
([laggards](https://philippe.bourgau.net/5-technical-agile-coaching-tips-to-fight-exhaustion-from-laggards/)).
To make change stick, train enthusiasts as part-time coaches
([article](https://philippe.bourgau.net/how-to-make-change-stick-by-training-part-time-technical-agile-coaches/)).
