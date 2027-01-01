# Test Strategy & Legacy Code

Distilled from Osherove & Khorikov, _The Art of Unit Testing_, 3rd ed. (chapters 10, 12).
Strategy-level material: how _not_ to distribute tests across levels, "test recipes" as a
planning artifact, and pipeline organization — plus how to choose where to start in a
legacy codebase. Complements `SKILL.md`'s testing-hierarchy table, which covers only the happy shape.

## Test-level antipatterns (ch. 10)

| Antipattern                                | What it looks like                                                                                      | Why it hurts                                                                                                                                                                                                                                                                                                                                                                                                                               | Way out                                                                                                                         |
| ------------------------------------------ | ------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | ------------------------------------------------------------------------------------------------------------------------------- |
| **E2E-only**                               | Suite is mostly end-to-end tests                                                                        | E2E has steeply _diminishing returns_: the first test covers all the glue and costs its full price; the second is a variation that adds a fraction of the confidence at the same cost. Slow, flaky, hard to debug. Extreme form: the build is usually red and a "build whisperer" — someone who must manually eyeball every red build and pronounce "it looks red, but it's actually green" — becomes the release gatekeeper and burns out | Prove the first scenario E2E; verify every variation at a lower level (unit/component) where the same confidence costs far less |
| **Low-level-only**                         | All unit tests, no integration/E2E                                                                      | Glue between modules and third-party systems never gets exercised — code works in isolation, breaks wiring in production                                                                                                                                                                                                                                                                                                                   | One high-level test per critical scenario proves the wiring; variations drop back to low levels                                 |
| **Disconnected low- and high-level tests** | Unit tests and E2E tests pass, but nothing in between; or the two levels assert contradictory behaviors | Middle layers (integration/API) are where most production bugs in collaborating systems land; a gap means silent untested territory                                                                                                                                                                                                                                                                                                        | Map scenarios to levels deliberately — see test recipes below                                                                   |

## Why broad integrated tests cannot carry the edge cases

If `Garden` calls `Pond`, which calls `Fish`, covering every combination from the outside costs
cases(Garden) × cases(Pond) × cases(Fish). Testing each against its own contract costs roughly
the sum. With 4 cases each, that is 64 against 12.

The larger risk is a loop: integrated tests still pass on tightly coupled code, so they give no
design feedback; coupling grows; focused tests become harder to write; the team adds more
integrated tests. J.B. Rainsberger calls this "integrated tests are a scam".

What to take from it:

- Put each edge case at the lowest layer that owns the rule. Keep a few broad tests for wiring.
- Isolated tests alone do not prove the parts fit. Run one contract suite against both the fake
  and the real implementation (see [Avoiding Mocks](avoiding-mocks.md)).
- The argument targets suites that try to prove correctness from the outside. It does not
  forbid narrow integration tests against a real database.

Source: Christopher Okhravi, [Integration Tests Are A Scam](https://www.youtube.com/watch?v=tbSml2iyDt4)
and [The Scam Part](https://www.youtube.com/watch?v=2pwpSU0c_TA), on Rainsberger's talk.

## When a bug reaches production

Pierre Criulanscy's default is no E2E test; each escaped bug decides whether one is owed
([interview, French](https://www.youtube.com/watch?v=ubgBZSVgLuU)):

1. Could a behaviour-level unit test have caught it? Add it there. Often logic had leaked into an adapter.
2. Was it a mismatch between a client and an API? Add a consumer contract test: the consumer publishes the requests it
   makes and the responses it needs, and the provider's build runs them. A stubbed HTTP server alone stays green when
   the real API changes.
3. Was it wiring or configuration? Add a smoke test. With a runtime dependency-injection container, one test that
   resolves every top-level component catches missing registrations
   ([Vincent Pradeilles](https://www.youtube.com/watch?v=amKXficvrCk)).
4. Only if none of these can see it, write an E2E test for that case.

Dropping E2E entirely is a personal preference, not a rule: keep one for a critical journey if contracts and monitoring do not
cover it. For an algorithm with a scaling risk, compare the run time at 10 and 10,000 items with a generous bound rather
than asserting milliseconds, and keep it out of the release gate if it flickers.

## Test recipes (ch. 10)

A **test recipe** is the plan for a feature's tests: the list of scenarios, each assigned to the
level where it will be verified. Written **just before coding starts**, ideally with two people
(a code-side and a test-side perspective) so level assignments aren't one person's blind spots.
The recipe is the feature's definition of done — the feature isn't finished until the recipe
passes. Store it in the story/ticket; it's a living list, not a formal document.

Rules:

| Rule                         | Meaning                                                                                                                       |
| ---------------------------- | ----------------------------------------------------------------------------------------------------------------------------- |
| Faster by default            | Choose the lowest level that yields the needed confidence; go high-level only when it's the _only_ way                        |
| Confidence threshold         | Done when you can honestly say: "if all these pass, I feel good about this feature" — otherwise add scenarios                 |
| Don't repeat across features | Already covered by an existing test (e.g. a previous feature's E2E)? Don't re-test at that level — test only the _variations_ |
| Don't repeat across levels   | Successful-login is proven at E2E once; lower levels then cover its variations (other providers, failure cases)               |
| Just in time                 | Write it when you know who codes it; revise as you go                                                                         |
| Ratio rule of thumb          | ~1 high-level test per 5–10 lower-level tests                                                                                 |

This also gives agents a tractable artifact: a recipe is the list the specifier produces and the
test-writer implements (see [ai-agent-testing](ai-agent-testing.md)'s pipeline).

## Delivery vs discovery pipelines (ch. 10)

Two pipelines instead of one slow gate:

|            | Delivery pipeline                             | Discovery pipeline                                                                             |
| ---------- | --------------------------------------------- | ---------------------------------------------------------------------------------------------- |
| Purpose    | Release-blocking go/no-go; deploys when green | Good-to-know quality signal; never blocks, never deploys                                       |
| Tests      | Fast, deterministic, high-trust               | Anything useful but slow or flaky: long integration runs, soak, deep E2E suites                |
| On failure | Fix now                                       | Becomes a work item — often a refactoring objective (the code was too tangled to test cheaply) |

If a red build doesn't reliably mean "don't ship," the suite is telling you to re-tier it.

## Legacy code: where to start (ch. 12)

Triage existing components on a 2×2 of **cyclomatic complexity** (logic that can break) and
**dependency count** (seams you'd have to break to get it under test). Every component falls in
one of four quadrants: complex + easy to test, complex + hard to test, simple + easy (irrelevant —
skip or cover incidentally), simple + hard (irrelevant).

| Strategy                                                         | Shape of the curve                                                                        | Use when                                                                        |
| ---------------------------------------------------------------- | ----------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------- |
| **Easy-first** (complex but easy to test first, hard ones later) | Effort rises over time — the toughest components land at the end, under deadline pressure | The team is new to unit testing — build skill on reachable wins first           |
| **Hard-first** (dependency-heavy components first)               | Effort starts high, pays off early                                                        | The team is experienced; the hard components are the ones most worth protecting |

Either way: **write integration tests before refactoring** — a safety net that documents current
behavior (warts included) so the refactor can be verified as behavior-preserving. For breaking
dependencies once tests exist, that's Michael Feathers' _Working Effectively with Legacy Code_;
a complexity/dependency heat map from a static-analysis tool (the book uses CodeScene) turns the
2×2 triage into an automated backlog. `SKILL.md`'s "skip legacy testing" anti-pattern row starts
here: its "start with integration tests" advice is this chapter's pre-refactoring net.

## Team workshops (Philippe Bourgau)

- **Agree on a test strategy:** the whole team, product and QA included, draws the ideal and the current
  test pyramid, writes down how each part is tested today, then picks one next improvement; re-run it
  ([workshop](https://philippe.bourgau.net/a-complete-workshop-for-your-team-to-see-what-s-a-good-test-strategy/)).
- **Start exploratory testing:** one hour, in pairs, each taking one area; record bugs, deduplicate
  afterwards; then make it part of each story
  ([account](https://philippe.bourgau.net/how-we-started-exploratory-testing/)).
- **Speed matters more than the "unit" label:** if the build stays under 10 minutes and tests run while you
  code, a test that hits an in-memory database is fine
  ([article](https://philippe.bourgau.net/forget-unit-tests/)).
