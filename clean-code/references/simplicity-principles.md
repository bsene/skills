# Simplicity Principles (c2 wiki)

Distilled from the c2 wiki pages CodeSmell, OnceAndOnlyOnce, RuleOfThree, YouArentGonnaNeedIt, DoTheSimplestThingThatCouldPossiblyWork and SimpleDesign.

| Principle                 | Rule                                                                                                                                                 | Apply when                              |
| ------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------- |
| Code smell                | A smell is a hint, not a verdict: use it to track down the real problem (term from Kent Beck, popularised in Beck and Fowler's "Bad Smells in Code") | Something feels wrong but no test fails |
| Once and only once (OAOO) | Each piece of behaviour is declared in exactly one place; duplication is among the strongest smells                                                  | You are about to copy a block           |
| Rule of three             | Tolerate the first copy; extract on the third use. Reuse costs about 3x the effort of use, so pay it only with evidence                              | Deciding whether to extract             |
| YAGNI                     | Build what you need now, never what you foresee. Speculative code costs time, pollutes the design with guesses, and usually turns out wrong          | Tempted to add a hook, option or layer  |
| Simplest thing            | Try the simplest approach, then look at it and evaluate. Originally advice for when you are unsure, not a command                                    | Unsure how to start                     |

## Working rules

- Use OAOO as a refactoring goal, not a license to couple: removing duplication across unrelated modules adds coupling and can cost more than it saves.
- OAOO is hard in practice. Duplicated knowledge (a rule, a format) matters more than duplicated characters.
- YAGNI is not "no flexibility". It means do not over-engineer for a guessed future; keep code easy to change.
- Do not be so greedy about "simplest today" that tomorrow's simplest thing becomes a pile of epicycles (patch on patch). Refactor when the shape stops fitting.
- Speculation also overrides the customer's priorities and forces you to solve several problems at once.
- **Cheap code generation does not retire YAGNI.** The rule was never about typing effort. Building early costs twice: you commit before knowing what is needed, and you delay what pays now. Both hold even when the guess is right, and an agent makes the mistake easier to commit ([Beck](https://newsletter.kentbeck.com/p/the-cost-yagni-was-never-about)).
- YAGNI is about timing, not avoiding complexity. When the need is present and real, spend the complexity there ([Beck](https://newsletter.kentbeck.com/p/what-if-you-are-going-to-need-it)).

## Quick checks

1. Is this extraction the third occurrence? If not, leave it.
2. Does the abstraction have more than one caller today? If not, inline it.
3. Does a test or story need this option? If not, delete it.

Sources: https://wiki.c2.com/?CodeSmell, ?OnceAndOnlyOnce, ?RuleOfThree, ?YouArentGonnaNeedIt, ?DoTheSimplestThingThatCouldPossiblyWork, ?SimpleDesign

## Simplicity as a practice (Dave Thomas)

From the author of _Simplicity_ and co-author of _The Pragmatic Programmer_
([GOTO Book Club, 2025](https://www.youtube.com/watch?v=qbtbh7dIUgo)). Simplicity is acquired through feedback
on your own work, not applied from a list.

- **Orient, step, learn**: before starting, state where you are, where you want to be, and how you will know
  you got there. Take the smallest step, then ask what it taught you. Works for a function or a project.
- **Break ties by reversibility.** When options deliver roughly the same value, take the one that makes future
  change easier. He calls it the only rule of design; most other principles are ways to codify it
  ([Agile is Dead, 2014](https://pragdave.me/thoughts/active/2014-03-04-time-to-kill-agile.html)).
- **Minimal means intentional, not small.** Use only what the idea needs, with a reason for each part. Do not
  start a project by choosing tools, frameworks and libraries
  ([2023](https://pragdave.me/thoughts/active/2023-10-05-minimalism.html)).
- **Test a practice by stopping it.** Suspend it for a month, decide beforehand what you will measure, then
  keep, change or drop it. A team working exactly as it did a year ago is not adapting.
- **Write things down as you go** (an engineering daybook): it is feedback now and memory later.
- **A dependency is a time bomb.** Do not import thousands of lines for one short function you could write.
  Do not rewrite a database either: weigh the size of the need against the size of the import.
  Audit what you do import, as you would generated code
  ([Risk-First, 2026](https://www.youtube.com/watch?v=C8BsnRS6yRk)).
- **DRY is about ideas, not lines.** Two identical functions that express different things stay separate;
  merge them only if they express the same knowledge
  ([Tech Cafe, 2026](https://www.youtube.com/watch?v=gfBeOlwVQDk)).
- **Ask why until a person appears.** DRY → one source of truth → change lands in one place → someone can
  change this later. That last answer is the value; the rest are tactics you may trade away
  ([GOTO Copenhagen 2026](https://www.youtube.com/watch?v=qIHmC_hohSY)).

## Information, mechanism and change (Rich Hickey)

From [In Context](https://www.youtube.com/watch?v=P5eO7BNyJao) (Clojure/Conj 2026), unless noted.

- **Separate information from mechanism.** A hash table is a mechanism: you invent it, so you define every rule.
  An order or a medical record is information: a fact about a world you do not control. Fixed shapes suit the first;
  the second keeps changing. Do not build a new class for each new piece of information.
- **Correct has two meanings**: consistent with itself, and true to the outside world. Compilers check the first. Users
  pay for the second: right query, right database, right party, right time.
- **Expect to be wrong.** Large systems that last can bend without breaking, and let you see what they are doing while
  they run.
- **Take what you need, let the rest flow.** Rejecting unknown fields makes every producer a potential breakage.
- **Breaking callers is bad even when a tool automates the fix.** Try hard to grow by addition first.
- **Refuse good ideas too.** A design that accepts every good idea stops making sense as a whole
  ([Clojure documentary](https://www.youtube.com/watch?v=Y24vK_QDLFg), a colleague of Hickey).
- **Say the idea out loud to someone who asks questions.** Explaining forces you to own it. Works best with
  trust, and right after sleeping on the problem
  ([documentary Q&A](https://www.youtube.com/watch?v=hc112UhpHow)).

Hickey speaks for people writing information systems, and says so: for compilers, drivers and other mechanisms, he
considers static types a good fit.
