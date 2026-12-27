# Canon TDD and Test-Suite Composition (Kent Beck)

Paraphrased from free posts of Beck's newsletter; each section links its source.

## Canon TDD

[Canon TDD](https://newsletter.kentbeck.com/p/canon-tdd)

1. List the behaviour variants to cover. Behaviour only, no implementation design yet.
2. Turn **exactly one** item into a runnable test, assertions included.
3. Make it and every earlier test pass. New cases go on the list, not into the code.
4. Optionally refactor.
5. Repeat until the list is empty.

| Mistake                                     | Cost                                                                   |
| ------------------------------------------- | ---------------------------------------------------------------------- |
| Writing every listed test up front          | The first green may invalidate the rest: rework, and no green for ages |
| Pasting the computed value as expected      | Loses the independent double check                                     |
| Refactoring while going green               | Two hats at once                                                       |
| Abstracting at the first duplication        | Duplication is a hint, not an order                                    |
| Refactoring beyond what this session needs  | Avoids the next, scarier test                                          |
| Test without assertions, to please coverage | Cost without discrimination                                            |

Writing the test is **interface** design; refactoring is **implementation** design. TDD
gives fast feedback on both but makes neither decision for you
([TDD Isn't Design](https://newsletter.kentbeck.com/p/tdd-isnt-design)).

**Generalise by reading structure in the constants**, not by adding branches: in
`return 2`, see `2 * 1`, then `n * 1`, then `n * factorial(n - 1)`. While each new
assertion still forces a code change, test and code are coupled
([source](https://newsletter.kentbeck.com/p/why-tdd-doesnt-lead-to-dumb-code)).

**Stuck: the next test only passes by breaking another?** Accept two reds briefly, try a
smaller test, try a larger one, or go back and pick a different order
([source](https://newsletter.kentbeck.com/p/tdd-is-not-hill-climbing)).

## Choose which decision comes first

[Canon TDD, Craft 2025](https://www.youtube.com/watch?v=90VBvjYedWI). Code-first forces three decisions
before any feedback: the API, the expected input/output, and the implementation. Inside a test you can
take them one at a time, in the order that suits what you know:

| You are sure of              | Start with                                                                                     |
| ---------------------------- | ---------------------------------------------------------------------------------------------- |
| The result                   | The assertion, then work backwards to the setup (assert first)                                 |
| How callers should use it    | The call                                                                                       |
| The algorithm, not its place | The logic written inside the test, extracted once its home is clear ("TDD as if you meant it") |

- **A surprising red is not always the code.** By Beck's own estimate, about a third of the time the test
  is wrong. Check both.
- **Property-based tests come later.** Up front they demand a finished implementation. Discover with
  concrete examples, then add properties and fuzzing; shrink any failing sequence into a normal test.
- **Check invariants through a wrapper** with the same API as the data structure: it delegates, then
  verifies the invariants after every operation
  ([session](https://www.youtube.com/watch?v=5vOXlOvN45Q)).

## Learning drill: find the test behind the code

For someone who knows the cycle but freezes on "what do I test?"
([Nicolas, iOS developer, French](https://www.youtube.com/watch?v=9fqRKYjg6l4)):

1. Write the few lines of production code you have in mind.
2. Ask which test would have **forced** those lines, and write it.
3. Delete the production code, watch the test fail, then write the code again.

Start on new, dependency-free code such as a formatter, then add one dependency. Stop using the drill once the test comes
to mind first: it is training, not the workflow.

## When TDD does not fit

[TDD Prerequisites](https://newsletter.kentbeck.com/p/tdd-prerequisites). All four must hold:

- You can work out expected outputs before coding (often false for a simulation, true for its parts).
- You can guess the main cases and discover the others while coding.
- Small tests add up to confidence in the whole; emergent behaviour does not dominate.
- Tests can stay fast, deterministic and decoupled from structure. If not, suspect the design.

Otherwise prototype, discard, then test-drive the predictable parts. While still searching
for a product customers want, ask whether this test buys more validated experiments per
unit of time; once the product is stable, tests pay back for years
([source](https://newsletter.kentbeck.com/p/to-test-or-not-to-test-thats-a-good)).

## Compose tests instead of repeating them

[Composable Tests](https://newsletter.kentbeck.com/p/composable-tests)

- **Copy, paste, extend** leaves test 2 re-asserting everything test 1 proved. Keep the
  setup steps in test 2, drop the repeated assertions. Coverage is unchanged and a failure
  points at one place.
- **N x M variants**: 4 calculations and 5 report formats need 4 + 5 + 1 wiring test, not
  20, _provided_ the two dimensions are really independent in the design.

**After extracting a component**, behaviour is already covered, so new tests are not owed.
Write component-level tests when you are about to reuse or change it. Then system tests
that can only fail when a component test also fails are redundant: keep one proving the
wiring (e.g. a thrown error is handled) and consider deleting the rest
([source](https://newsletter.kentbeck.com/p/additional-testing-after-refactoring)).

## Controllability: concrete or abstract parameters?

[Source](https://newsletter.kentbeck.com/p/abstract-vs-concrete-parameters)

- Tests need little flexibility: pass **concrete** values. `lookup(gender, smoker)` beats
  building a whole `Customer` to read two fields.
- Tests must simulate many situations: pass something **more abstract**. A `Connection`
  object beats `host, port`, because tests can substitute one that times out.

## Order for the first failure, not the last pass

[The Precious Eyeblink](https://newsletter.kentbeck.com/p/the-precious-eyeblink). Attention
starts to drift after roughly 400 ms (a practical threshold, not a constant). Run new tests
first, then recently failed ones, then the rest, and track **time to first failure**
alongside total duration.

Turn the question round: how much confidence fits in **one second**? If a failure nearly always shows up
there, the two-hour suite is no longer the inner loop
([source](https://www.youtube.com/watch?v=0T4PdLWDUJ0)).

## Saff Squeeze: from system failure to minimal test

[Source](https://newsletter.kentbeck.com/p/the-saff-squeeze). Slower than a debugger, but it
ends with a focused regression test:

1. Commit, then copy the failing system-level test. Keep the original.
2. Inline the failing call into the copy.
3. Move or add a failing assertion as early as possible.
4. Run it. If it passes, you overshot: back up.
5. Delete whatever no longer matters. Repeat until nothing more can be inlined.

Fix so that both tests pass, then restore any visibility you widened. The same inlining
exposes multi-object infinite recursion: inline along the repeating stack until one method
visibly calls itself
([source](https://newsletter.kentbeck.com/p/untangling-spaghetti-debugging-non)).
