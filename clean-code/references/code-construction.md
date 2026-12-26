# Code Construction

Condensed from Steve McConnell, _Code Complete_, 2nd ed. (Microsoft Press, 2004). Use when a review or a change
touches input validation, assertions, long conditional chains, variable scope, loops, debugging, or performance.
Chapter numbers are in brackets. The studies it cites mostly date from the 1970s to the 1990s: treat the figures
as orders of magnitude, not targets.

The book's main claim: managing complexity is the primary technical job in software. Every rule below reduces how
much a reader must hold in mind at once [5].

## Validate at the edge, trust inside [8]

- **Build a barricade.** Choose the interfaces where outside data enters (UI, network, files, other systems).
  Validate and convert there, once. Code behind the barricade receives clean, typed data and does not re-check it.
- The same shape works for a class: public methods check, private methods trust.

| Situation                                        | Use            | Reason                                               |
| ------------------------------------------------ | -------------- | ---------------------------------------------------- |
| Bad data can legitimately arrive                 | Error handling | It is expected; the program must respond             |
| The condition is impossible unless code is wrong | Assertion      | It is a bug; the remedy is to change the source      |
| Long-lived system, many teams                    | Both           | Assert in development, still handle it in production |

- Never put work inside an assertion: `assert(save())` does nothing once assertions are compiled out.
- **Decide correctness or robustness for the whole system, not per function.** Correct means never returning a wrong
  result, even if that means returning none. Robust means keeping the program running, even with a degraded result.
  A payment leans to the first, a video player to the second.

## Replace logic with a table [18]

When a chain of conditions only selects a value or a behavior, put the choices in data. Changing a rule then means
editing a row.

| Access     | Use when                                | Example                                |
| ---------- | --------------------------------------- | -------------------------------------- |
| Direct     | The key is the input itself             | `daysInMonth[month]`                   |
| Indexed    | Keys are sparse, or several share a row | Part number → index → item record      |
| Stair-step | Input falls into ranges                 | Score → grade, weight → shipping price |

```js
const SHIPPING_TIERS = [
  { maxKg: 1, price: 5 },
  { maxKg: 10, price: 12 },
  { maxKg: Infinity, price: 30 },
];
const shippingPrice = (kg) =>
  SHIPPING_TIERS.find((tier) => kg <= tier.maxKg).price;
```

Test the boundaries of a stair-step table: `<` versus `<=`, and the top range. Keep a short, stable `if` as it is.

## Variables [10]

- **Shorten live time**: the distance from first to last use. A long one gives more places to change the value by
  mistake, and makes the function harder to split.
- **One variable, one purpose.** Do not reuse `temp` for two unrelated values.
- **No hidden meanings.** A `pageCount` of `-1` meaning "error" is a number doing a boolean's job. Use an option,
  a result type, or a second variable.

## Conditionals and loops [15, 16, 19]

- Make the normal path easy to see. Guard clauses are one way to do it.
- Use the final `else` or `default` to catch unexpected cases, not as a shortcut for the last known case.
- **Write a hard loop from the inside out**: code the body for one case with literal values, wrap it in the loop, then
  replace the literals with loop variables.
- For any loop, check three cases: the first pass, a middle pass, the last pass. Then check that it always ends.

## Routine size and parameters [7, 19]

- Let cohesion, nesting and decision count set the length. The studies cited do not show that very short routines have
  fewer errors; past about 200 lines the book advises caution.
- About seven parameters is the book's ceiling. Regularly passing more than a few suggests coupling that is too tight.
- The book reads decision counts as 0–5 fine, 6–10 consider simplifying, above 10 split. **This skill's budgets are
  stricter and take precedence** (see [Cyclomatic complexity](../SKILL.md#3-cyclomatic-complexity)).

## Design before code [5, 9]

- Ask "what should this module hide?" It settles many interface questions.
- Sketch a non-trivial routine in plain language first, describing intent rather than syntax. If you cannot write the
  sketch, you do not understand the problem yet.
- Try more than one design while changing your mind is still cheap.

## Debug as an experiment [23]

1. **Stabilize**: make the failure happen reliably, then reduce it to the smallest case.
2. **Hypothesize**: state a cause that explains all the data, including the cases that work.
3. **Test the hypothesis**: design a check that could prove it wrong. Rule out the competing causes.
4. **Fix the cause**, one change at a time. A special case for the failing input is not a fix.
5. **Verify** with the original failure, and add a regression test.
6. **Search for siblings**: the same mistake is often made elsewhere.

**In a review, reading the code gives you a hypothesis, not a proven cause.** Name the suspected cause, then say which
reproduction or logged value would confirm it and which would rule it out. Ask for that evidence before the fix merges,
even when the suspect is a real bug that needs fixing anyway.

One study cited found that more than half of defect corrections were wrong the first time, so a fix deserves as much
review as new code. For why the defect escaped, use [`dantotsu`](../../dantotsu/SKILL.md).

## Combine ways of finding defects [20, 22]

- No single technique is enough. Typical detection rates in the book: unit tests 30%, integration tests 35%,
  informal code review 25%, formal inspection 60%.
- Reviews and tests find different defects, so adding a second technique usually beats doing more of the first.
- Defects cluster: about 80% sit in 20% of the classes or routines. Find those and redesign them instead of patching
  again. For test strategy, use [`testing`](../../testing/SKILL.md).

## Tune last, and measure [25]

1. Get the program correct and easy to change first.
2. Question the requirement, then the design, the algorithm and the I/O. They usually matter more than code details.
3. Profile. A small part of the code takes most of the time, and guesses about which part are unreliable.
4. Change one thing, measure, and **revert it if it did not help**. The book says over half of attempts do not.

## Review checklist

- [ ] Is outside data validated at one identifiable boundary?
- [ ] Do assertions cover only bugs, with no side effects inside?
- [ ] Could a long selection chain be a table, with its boundaries tested?
- [ ] Does each variable have one purpose, a short live time, and no magic value?
- [ ] Does the `default` branch expose unexpected cases?
- [ ] Does a bug fix address a proven cause, and were similar places checked?
- [ ] Does a performance change come with before and after measurements?
