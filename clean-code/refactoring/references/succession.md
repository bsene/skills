# Succession: Ordering a Refactoring into Safe Steps

How to slice a design change so that code compiles and tests pass after every step.
Paraphrased from free posts of Kent Beck's newsletter, linked per section.

## Parallel change (expand, migrate, contract)

[Genie Wants to Leap](https://newsletter.kentbeck.com/p/genie-wants-to-leap). Do not edit
the type in place and chase errors, and do not rewrite a second copy of everything. Let old
and new coexist briefly. Making `Node.key: uint64` generic:

1. Add the type parameter, unused: `Node<T>`. Use `Node<uint64>` everywhere.
2. Add `newKey: T` beside `key`; write both wherever `key` is written.
3. Move readers to `newKey`, one at a time.
4. Stop writing `key`, delete it, rename `newKey` to `key`.

The middle is uglier on purpose. Finish it: an abandoned parallel is worse than either end.

## First one, then many

[Source](https://newsletter.kentbeck.com/p/first-one-then-many). Only one element exists
today, several will later.

- **Trap:** a `List` API whose callers all take the first element. When the second arrives,
  results are silently wrong.
- **Succession:** model one (`getTransaction()`), so API and callers share the same
  assumption. When many becomes real, add the plural accessor wrapping the single value,
  store both, move readers across, delete the singular.
- **Leap** straight to many when you already know what callers should do with several.

## Vertical, then horizontal

[Don't Cross the Beams](https://newsletter.kentbeck.com/p/dont-cross-the-beams)

- **Vertical:** move logic up or down the call stack. Uncertain, so try it on **one** case.
- **Horizontal:** repeat a proven move across siblings. Certain, so go fast and finish.

Prove one, finish all the siblings, and only then go deeper. Ideas that surface midway go
on a list, not into the code.

## One Pile: re-tangle before separating

[Source](https://newsletter.kentbeck.com/p/one-pile). When understanding one concern (say,
is the file always closed?) means reading several small functions, the split is wrong.
Inline them into one, see the concern whole, then separate along a better line, such as
`withFile(path, fn)`. One Pile is a stopover. No better line yet? Leave the pile rather than
force an abstraction.

## Ordinary or revolutionary design?

[The Open/Closed/Open Principle](https://newsletter.kentbeck.com/p/the-openclosedopen-principle)

| Mode          | When                               | Rules                                                                                                               |
| ------------- | ---------------------------------- | ------------------------------------------------------------------------------------------------------------------- |
| Ordinary      | Default; the feature fits          | Small changes at the edge; never make the code worse                                                                |
| Revolutionary | The feature contradicts the design | First gather the assumption that must change into one place, or spike it alone; temporary duplication is acceptable |

Go back to ordinary mode as soon as the feature fits.

## Small notes

- **Refactorings are two-way.** Extract/inline, widen/narrow a parameter, flag/subclass:
  practise both directions
  ([catalog](https://newsletter.kentbeck.com/p/refactoring-catalog)).
- **Reconcile parameter order.** The same parameters travel through several calls in
  different orders: pick one order, fix functions as you meet them, sweep the rest later
  ([source](https://newsletter.kentbeck.com/p/new-tidying-reconcile-parameter-order)).
- **Ask for the distribution, not a limit.** In one codebase Beck measured (JUnit 5),
  function length followed a power law: many short, few long, and the long keep growing.
  Watch the longest ones instead of enforcing a universal maximum
  ([source](https://newsletter.kentbeck.com/p/how-long-should-functions-be)).
- **Settle design arguments with a past change.** Replay a real, painful change against each
  option: fewer places touched, and closer together, is better
  ([source](https://newsletter.kentbeck.com/p/testing-structure-changes)).
