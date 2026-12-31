# Subtyping Decisions

When to introduce a subtype, when to inherit, and what to couple to. Use this before adding a
class hierarchy or an interface, and when reviewing one.

## 1. Does data vary, or behavior?

Ask what differs between the proposed subtypes.

| What differs                         | Model it as                                           |
| ------------------------------------ | ----------------------------------------------------- |
| Only values (name, amount, rate)     | One class or type, many **objects**                   |
| The algorithm or the operations used | **Subtypes** (or functions) behind a shared interface |

`Thunderbolt` and `Scratch` that subtract 50 and 25 from health are two objects of one `Attack`
class. `Attack` (subtracts health) and `Heal` (resets health and armor) are two subtypes. Read
the method bodies, not the diagram: overriding a method does not prove behavior varies.

Compare in pairs, not as a group. One sibling with a different algorithm justifies the interface; it
does not justify separate classes for the siblings that share a formula.

Subtypes pay off only where callers use the supertype and dispatch through it. If nobody does,
there is nothing to replace with polymorphism.

### Smell: every object describes what it does not do

```ts
// Each new effect adds a parameter to every attack, plus a conditional inside.
new Attack("scratch", 0.8, 20, 0, true); // 0 = "not poison"

// Each attack lists only the effects it has; a new effect is a new subtype.
new Attack("scratch", 0.8, [new Damage(20), new Contact()]);
```

Trigger: a growing constructor where most call sites pass `0`, `false`, or `null`. Optional
parameters hide this problem; they do not remove it.

Cost of the split: behavior is no longer in one place. If people must compare or balance all the
variants side by side, a data table can be the better design.

## 2. Inherit only when you need both halves

Class inheritance bundles code reuse and subtype polymorphism.

| You need          | Use                                                                 |
| ----------------- | ------------------------------------------------------------------- |
| Code reuse only   | Composition: hold or call the shared object                         |
| Polymorphism only | An interface                                                        |
| Both              | Inheritance is defensible; interface + composition is more flexible |

Review checks: a subclass that only calls inherited helpers and overrides nothing wants
composition. A subclass that overrides everything and never uses the parent's code wants an
interface. A `Backpack` _has_ a list; it is not a list.

## 3. What to depend on, and how it arrives

Two independent choices: is the declared type concrete or abstract, and is the object created
inside or passed in?

|              | Created inside                                                   | Injected                                        |
| ------------ | ---------------------------------------------------------------- | ----------------------------------------------- |
| **Concrete** | Constructor parameters leak upward; type flags stay in the class | Leak gone; type flags remain (`isHuman`)        |
| **Abstract** | Flags move up one level; the class still knows every concretion  | Knows neither construction details nor variants |

Injecting a concrete class is not dependency inversion, and neither is declaring an interface
and then calling `new` on its implementation. Diagnose which half is missing and fix that one.
Construction still happens somewhere: keep it at the composition root.

## 4. Is this abstraction premature?

Separate two things that both get called "abstracting":

- **Solving the general problem** (a layout engine for any number of images): expensive, often
  unneeded. Defer it.
- **Leaving a seam** around one specific solution so it can be swapped: cheap, and reasonable
  when the requirement is uncertain.

Yegor Bugayenko's _Elegant Objects_ goes further: every public method should implement an
interface. Do not apply that as a blanket rule. Add the interface when you can name a plausible
second implementation or the class sits at an I/O boundary. If you cannot name one, you do not
know the abstraction yet, so keep the concrete class. `Move` over `Attack` is good because `Heal`
is obvious; `IAttack` over `Attack` only renames it.

## 5. Downcasting means the signature lies

A parameter typed `Animal` that is cast to `Cat` inside promises to accept any animal and then
fails, or silently does less, for a dog. An `instanceof` guard avoids the crash but keeps the
false promise, and each new subtype needs another edit.

Fix, in order: ask for the type you need; move the behavior onto the supertype; or, for a closed
set of variants, use a discriminated union with an exhaustive switch. Narrowing `unknown` at a
parsing boundary is validation, not this smell.

## 6. Delegation or class inheritance?

Delegation means an object answers from a prototype object for whatever it does not hold itself.
Stein (1987) shows it is not more powerful than inheritance: strict is-a inheritance **between
classes** already is delegation (everything true of the superclass stays true of the subclass,
including later changes). What instances add is the **instance template**: a declared set of
attributes whose values each instance stores for itself.

| Property                 | Class and instance              | Delegation                           |
| ------------------------ | ------------------------------- | ------------------------------------ |
| Incremental definition   | Classes only                    | Any object                           |
| Sharing                  | Methods, class-level attributes | Every attribute, values included     |
| Instances may depend     | No                              | Yes: changing one can affect another |
| Grouping by type (shape) | Required                        | None                                 |

- Need a guaranteed shape and independent state (type checking, indexing) → class or type.
- Need live sharing of state between particular objects, or cheap copies of rapidly changing
  ones → delegation. Say that the dependency is intended; nothing checks the structure.
- Do not expect delegation to reproduce inheritance fully. It can copy a hierarchy's state at one
  moment, but not the template's constraints on how that state may change.

Stein's hybrid lets a type grow instead of adding a class per oddity: guarantee only a
**minimal** shape, let one object carry extra attributes, let similar objects accumulate around
it, and **promote** it to a class once that group needs its own guarantees. In TypeScript, a
structural type gives the minimal shape; promotion is the point to name the wider type.

The paper models single inheritance and single-parent delegation, without cancelling attributes.

## Sources

Lynn Andrea Stein, [Delegation Is Inheritance](https://doi.org/10.1145/38807.38820), OOPSLA '87,
pp. 138-146. The "Need..." choices and the TypeScript mapping in section 6 apply the paper; they
are not quotes from it.

Christopher Okhravi:
[The Only Time You Should Use Polymorphism](https://www.youtube.com/watch?v=YaSMkzmc_sA),
[Nothing Wrong With Procedural Programming?](https://www.youtube.com/watch?v=anbdaVBQT14),
[Only Use Inheritance If You Want Both of These](https://www.youtube.com/watch?v=C3B5IIlt4-0),
[Depend on Abstractions not Concretions](https://www.youtube.com/watch?v=SeN1s65tRHY),
[Always Use Interfaces](https://www.youtube.com/watch?v=TkUhAbbRCAE),
[Premature Abstraction Is Not Premature](https://www.youtube.com/watch?v=SWnIikyd32E),
[Downcasting Is A Code Smell](https://www.youtube.com/watch?v=ECTyHSZUv0c).
The limits on interfaces, data tables, and unions are this skill's own guidance where they differ
from the talks.
