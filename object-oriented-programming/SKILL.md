---
name: object-oriented-programming
description: >
  Review and write OOP code in TypeScript/Node.js/NestJS: SOLID, GoF patterns, Tell Don't Ask, Object Calisthenics, class-shape smells. Use for code review, refactoring, or new class/service design.
  TRIGGER when: static-only class; single public method; setters required before valid; data-only class; getters used to decide externally; GoF pattern names; SOLID/god class/coupling; primitive obsession, Law of Demeter; "should this be a class or a function?".
  DO NOT USE for pure FP code, non-OOP languages (Go, Rust, C, OCaml), architecture layering (ports-adapters-architecture), or type-level questions (typescript).
---

# Object Oriented Programming

One skill covering the full OOP review/design lens: whether something should be a class at all, SOLID, GoF
patterns, Tell Don't Ask, and Object Calisthenics. Don't recite theory — point at the specific line, name the
violation, propose the concrete refactor.

**Core rule:** Use a class only when it creates multiple instances with their own state. Otherwise prefer
functions, object literals, or types. — [Dave Thomas](https://pragdave.me/thoughts/active/2024-09-26-stateless-object-isnt-an-object.html)

## Step 0 — Should this even be a class?

Before applying any other rule, run new or reviewed code through this first:

1. Does it hold instance state (remembers things between method calls)? → No: skip to utility-object check.
2. Will it be instantiated more than once with different state? → No: continue below, it's probably not a class.
3. Is it a collection of static methods? → convert to standalone functions / `const X = {...} as const`.
4. Does it have exactly one public method (`perform`/`call`/`execute`/`run`)? → convert to a function.
5. Is it invalid immediately after construction (needs setters before use)? → take all required args at once.
6. Is it named after a design pattern (Decorator/Factory/Strategy/Command)? → consider composition/functions/HOFs.
7. Is it a pure data class (constructor + properties, no behavior)? → use a `type`/`interface` + object literal.
8. None of the above? → ✅ legitimately a class. Now apply SOLID, Tell Don't Ask, and (optionally) Calisthenics below.

Full decision tree + walkthrough: `references/refactoring-checklist.md`
Anti-pattern catalog with before/after code for each numbered item above: `references/anti-patterns.md`

## SOLID — quick reference

| Principle | Rule                                              | Signal it's violated                                                       | Fix                                                                                    |
| --------- | ------------------------------------------------- | -------------------------------------------------------------------------- | -------------------------------------------------------------------------------------- |
| **SRP**   | One reason to change                              | Class handles auth, hashing, and persistence                               | Split into `Validator` / `Hasher` / `Repository`                                       |
| **OCP**   | Extend via subclass; don't modify proven code     | Adding a new format requires editing the existing formatter                | Add a subclass without touching the base                                               |
| **LSP**   | Subtypes substitutable without surprising callers | `instanceof` checks in calling code; subclass throws "not supported"       | Split into separate interfaces instead of one class hierarchy that only partially fits |
| **ISP**   | Many focused interfaces over one fat one          | Read-only client forced to implement write methods                         | Slice the fat interface by capability                                                  |
| **DIP**   | Depend on abstractions, not concretions           | A service directly instantiates a concrete client (`new SendgridClient()`) | Inject an interface/abstract transport instead                                         |

Full annotated TypeScript examples for all five: `references/solid.md`

## Before adding a subtype or interface

1. Compare subtypes **in pairs**: same formula with different literals → merge that pair into one class or
   factory taking the values, even when a third sibling needs its own algorithm and stays separate.
2. Inherit only when you need both code reuse and polymorphism. Reuse alone → composition;
   polymorphism alone → interface.
3. Depend on an abstraction **and** inject it; either one alone leaves flags or construction details behind.
4. Add an interface when you can name a second implementation or it guards I/O. Otherwise wait.
5. Downcasting a parameter means its declared type is wrong.

Reasoning, smells, and exceptions: `references/subtyping-decisions.md`

## Design patterns — quick selector

| Problem                                          | Pattern                                                               |
| ------------------------------------------------ | --------------------------------------------------------------------- |
| One shared instance (DB, config, logger)         | **Singleton** (exception to the core rule; prefer DI-scoped instance) |
| Swap algorithms at runtime                       | **Strategy**                                                          |
| Create families of related objects               | **Abstract Factory**                                                  |
| Create objects without naming the concrete class | **Factory**                                                           |
| Construct complex objects step-by-step           | **Builder**                                                           |
| Pair a type and utility object under one name    | **Companion Object**                                                  |
| Notify subscribers on state change               | **Observer**                                                          |
| Add cross-cutting behavior non-invasively        | **Decorator**                                                         |
| Intercept/validate/log property access           | **Proxy**                                                             |
| Share behavior across unrelated classes          | **Mixin**                                                             |
| Reuse instances to reduce memory                 | **Flyweight**                                                         |
| Decouple via a central hub                       | **Mediator**                                                          |
| Fit an object to an interface you already have   | **Adapter**                                                           |
| Simplify access to a complicated subsystem       | **Facade**                                                            |
| Treat a tree and its leaves the same way         | **Composite**                                                         |
| Vary two dimensions without multiplying classes  | **Bridge**                                                            |
| Store, queue, or undo an action                  | **Command**                                                           |
| Change behavior as mode changes                  | **State**                                                             |
| Replace null checks for a normal "nothing to do" | **Null Object**                                                       |

When answering a pattern question, cover: what it is (1 sentence), when to use / not use, a minimal runnable
TypeScript example, trade-offs, and any TS-specific caveat (e.g. standard vs `experimentalDecorators`).

Full pattern examples + trade-offs (Factory, Strategy, Abstract Factory, Builder, Mixins, Decorators, Generics,
open recursion, delegation, structural polymorphism, simulating `final`): `references/patterns.md`
Look-alike patterns (Adapter/Facade/Proxy/Decorator/Composite/Bridge, Strategy/State/Command/Null Object):
`references/telling-patterns-apart.md`

## Tell, Don't Ask

Don't let callers query an object's state and decide externally — move the decision into the object. Red flags:
getter chains used to make a decision, `if (obj.getX() > obj.getLimit())` outside the class, `get` then `set` in
sequence from the caller. Legitimate exceptions: DTOs, value objects, serialization/persistence boundaries, and
query methods that genuinely transform data for the caller — don't be a "getter eradicator."
A class named `XxxManager` is a common place to find this.

Law of Demeter (call chains, mock-driven design): `references/law-of-demeter.md`
Full guide, refactor steps, and review checklist: `references/tell-dont-ask.md`

## Object Calisthenics (stricter pass)

Once class-shape, SOLID, and Tell Don't Ask are clean, Jeff Bay's 9 rules (one indent level per method, no
`else`, wrap primitives, first-class collections, one dot per line, no abbreviations, small entities, ≤2 instance
variables, no bare getters/setters) push further. Apply as a lens during deliberate refactor passes or when the
user explicitly wants a more disciplined review — not as a default blocking gate.

Full rule-by-rule checklist with TS/NestJS examples and gotchas: `references/object-calisthenics.md`

## Testing implications

| Pattern            | Setup            | Testing            |
| ------------------ | ---------------- | ------------------ |
| Pure functions     | Pass args        | Isolated, no mocks |
| Stateful classes   | Factories, mocks | Tangled            |
| Inheritance chains | Heavy fixtures   | Nightmare          |

## Reference files

- `references/refactoring-checklist.md` — class-vs-function decision tree
- `references/anti-patterns.md` — 9 anti-patterns with TS before/after fixes
- `references/solid.md` — SOLID, annotated TypeScript examples
- `references/patterns.md` — GoF + modern TS pattern catalog with trade-offs
- `references/subtyping-decisions.md` — data vs behavior variation, inheritance criteria, injection, premature abstraction, downcasting, delegation vs inheritance
- `references/telling-patterns-apart.md` — distinguishing look-alike GoF patterns, with a composed example
- `references/tell-dont-ask.md` — encapsulation deep dive
- `references/object-calisthenics.md` — Jeff Bay's 9 rules, NestJS/DDD-flavored
- `references/design-by-contract.md` — pre/postconditions, invariants, precise LSP rules, variance, command-query separation
- `references/responsibility-driven-design.md` — role stereotypes, control styles, finding responsibilities

---

## Benchmark

Scenario: `.benchmarks/scenarios/solid-001-god-class.md` · Run: 2026-08-31 · Log: `.benchmarks/runs/2026-08-31/solid-001-god-class.json`

| Model             | Without | With | Delta |
| ----------------- | ------- | ---- | ----- |
| claude-opus-4-8   | 100%    | 100% | +0%   |
| claude-sonnet-4-6 | 83%     | 100% | +17%  |
| claude-haiku-4-5  | 100%    | 100% | +0%   |

> **SOFT PASS (run 2026-08-31)**. Sonnet +17; opus/haiku at ceiling on god-class decomposition. Gate per `.agents/skills/skill-optimizer/rules/release-gates.md`.

Scenario: `.benchmarks/scenarios/oop-001-subtyping-review.md` · Run: 2026-12-27, deepseek-v4.1-flash-1214, graded by the same model · Log: `.benchmarks/runs/2026-12-27-okhravi/`

| Skill version                | Runs | Score |
| ---------------------------- | ---- | ----- |
| None                         | 3    | 72%   |
| Before subtyping decisions   | 3    | 83%   |
| With subtyping decisions     | 6    | 97%   |

> **PASS (run 2026-12-27)**. The first draft scored 83%: answers judged the subtypes as a group, so the rule now says to compare them in pairs. It was tuned on this scenario. God-class scenario unchanged at 94%.

Scenario: `.benchmarks/scenarios/oop-002-delegation-or-class.md` · Run: 2026-12-31, deepseek-v4.1-flash-1214, graded by the same model · Log: `.benchmarks/runs/2026-12-31-stein/`

| Skill version              | Runs | Score |
| -------------------------- | ---- | ----- |
| None                       | 3    | 44%   |
| Before delegation section  | 8    | 65%   |
| With delegation section    | 8    | 79%   |

> **Gain, partial uptake (run 2026-12-31)**. The new section was read in all 8 runs, but only 3 of 8 answers qualified "delegation is more powerful", and 3 of 8 noted the missing shape guarantee (0 of 8 before). The scenario was written after the section. Subtyping and god-class scenarios: 94% before and after (3 runs each).
