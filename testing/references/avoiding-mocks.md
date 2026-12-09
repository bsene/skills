# Avoiding Mocks: a Technique Ladder

Distilled from Philippe Bourgau's eight-post series _How to avoid mocks_
(<https://philippe.bourgau.net/careless-mocking-considered-harmful/>). Complements
[Mocks & Fragility](mocks-and-fragility.md), which decides _what_ to mock once a mock is
justified; this file is the set of moves that make the mock unnecessary.

## Why it matters: mock hell

**Mock hell**: so many mocks that refactoring becomes slow or painful. Symptoms:

- test setup grows longer than the test, mostly mock wiring;
- unit tests green while the system is broken, so the end-to-end suite runs more and more;
- mock setup must be kept in step with the real classes;
- a one-test-file-per-class mapping, so moving code means moving tests.

The chain to avoid: painful mocks → tests ignored or deleted → coverage falls → legacy
code (Feathers: code without tests). **Excessive mocking produces legacy code.**

## The ladder: cheapest first

| Scale        | Technique                     | Removes the mock because…                                                                                  |
| ------------ | ----------------------------- | ---------------------------------------------------------------------------------------------------------- |
| Code         | **Immutable value objects**   | No side effects → set up by construction, assert by equality; I/O shrinks into a thin imperative shell     |
| Code         | **Test data builders**        | Defaults + only the fields the test cares about; real data becomes cheaper than a one-line stub            |
| Code         | **Custom assertion matchers** | State checks live in one named matcher instead of a mock expectation; refactoring touches the matcher only |
| Architecture | **Hexagonal core**            | Core domain depends on nothing; its tests are fast and mock-free; doubles gather at the edges              |
| Architecture | **In-memory fakes**           | One full-fledged fake per wrapped third party, installed once for the whole suite                          |
| Last resort  | **Spy / proxy doubles**       | Calls the real thing and records calls; no duplicated behaviour                                            |

### Immutable value objects

- Cannot change after construction, depend only on other values, perform no I/O.
- Mutable state makes setup intricate (many objects collaborate to reach a state), which is
  the moment people reach for a mock.
- Payoff in tests: assert with `==`, call methods any number of times, fewer validity tests.
- Selling it to a team works best right after a shared-mutable-state bug.

### Test data builders

- Object Mother (`createTicket(a, b, c, d…)`) collapses under variations: every new case
  adds a parameter; with immutable data you cannot patch afterwards, so a stub looks easier.
- A builder gives defaults and lets each test state only what matters:
  `aTicket().createdAt(t0).withComment(at: t1).build()`.
- Cheap data → one assertion per test → better names, faster diagnosis, and more varied
  inputs across small tests (coverage goes up).
- When a new rule breaks a test, find a _real_ situation that satisfies it (e.g. update the
  ticket after the comment) instead of stubbing the clock or the getter.

### Custom assertion matchers

- The honest stop-gap when there is no time to refactor to a functional style.
- Inline state assertions duplicate code and break encapsulation; a mock duplicates
  production behaviour and cuts execution. A named matcher (`expect(analytics).toHaveRecordedOrder(order)`)
  factorises the intimacy into one place and gives custom failure messages.
- Later redesign (tell-don't-ask, publish/subscribe) usually changes only the matcher.

### Hexagonal core

- In a large legacy system each developer mocks "wherever it is easiest" → _n_ divergent
  copies of the same dependency's behaviour → refactoring nightmare.
- Isolate the core domain (dependency injection, observers, adapters); wire at startup or in
  the controller. Core tests: fast, no database, no third party, no mock.
- The remaining doubles concentrate in the thin wiring layer. See `the-architect`
  ([testing through ports](../../the-architect/references/testing-through-ports.md)).

### In-memory fakes

- Replace per-test stubs/mocks with one fake installed globally (like a mailer's `:test`
  delivery mode).
- **Always wrap the third party** behind a minimal interface you own: small to fake, and
  testable for real.
- Run the **same contract tests** against the fake and the real wrapper (sandbox); the real
  run is slow but third parties change rarely, and it detects their drift early.
- A test-only query on the wrapper (`searchTweets`) is acceptable to assert on the fake.
- Reuse as much real code as possible: instead of faking an ORM, run it on SQLite.

## When a mock is still the right tool

- A **generic delegation wrapper** (e.g. exception translation reused across services).
- Injecting a hand-written fake through a framework hook, so production code keeps a plain
  constant and the framework undoes the injection.
- A **cache**: its whole contract is "the expensive call happens once", which state checks
  cannot see.
- **Legacy seams** (Feathers): a mock is a fine first step. Inject at points a target
  design names, so it can become a fake later, and plan the replacement.

Even then, **prefer a spy or proxy**: it runs the real code and records calls, so nothing
is duplicated. Mocking frameworks make mocking so easy they often do more harm than good.

## Review checklist

- [ ] Can the code under test be a value object (no I/O) so the test needs no double?
- [ ] Is a stub standing in for awkward data setup? → builder.
- [ ] Is a mock expectation standing in for a state check? → matcher.
- [ ] Is the same dependency doubled differently across tests? → one wrapper + one fake.
- [ ] Does the fake pass the same contract tests as the real wrapper?
- [ ] For each remaining mock: is it one of the four legitimate cases, and could it be a spy?
