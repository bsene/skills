# TypeScript Interview Prep

Topics from [Typescript Interview Questions and Answers](https://www.youtube.com/watch?v=4pqeoHLf9IU) (Monsterlessons Academy, November 2023), rewritten with original examples and updated to **TypeScript 7.1** (December 2026). It covers questions 1 to 10. Two more files complete the set, using the official docs:

- [Core topics](interview-prep-core.md), questions 11 to 38: special types, objects, generics, classes, enums, DOM, React, tooling.
- [Advanced topics and exercises](interview-prep-advanced.md), questions 39 to 50 and type-level exercises.

Use it to rehearse: answer aloud first, then compare. A strong answer gives the rule, a small example, and one limit or trade-off. Every `typescript` block compiles on its own under default (strict) settings; `@ts-expect-error` marks the lines that must fail.

## Corrections to the video

Answers that were outdated or imprecise. Interviewers use several of these as follow-ups.

| Said in the video                                     | Say in 2026                                                                                                               |
| ----------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------- |
| TypeScript must always be transpiled before it runs   | True for browsers. Node.js runs `.ts` files directly by stripping types, without checking them, if the syntax is erasable |
| Types eliminate runtime `typeof` checks               | Only for calls the compiler can see. Types are erased, so data from HTTP, storage, or `JSON.parse` still needs validation |
| Always annotate everything explicitly                 | Annotate parameters and public APIs; let obvious locals infer. Use `satisfies` to check a value without widening it       |
| Object types need semicolons; commas are wrong        | Both are valid separators. Semicolons are only the formatter's convention                                                 |
| Untyped parameters silently become `any`              | They are an error (`noImplicitAny`) under `strict`, which is on by default since 6.0                                      |
| `extends` and `&` behave the same                     | They differ on conflicts: `interface extends` reports an error, `&` can produce a `never` property                        |
| An interface can only describe plain objects          | It cannot name a primitive or a union, but it can describe functions, arrays, and classes                                 |
| A final `return` can cover the last member of a union | Add a `never` check, or a new member silently falls into the last branch                                                  |

## Questions

### 1. What is the difference between JavaScript and TypeScript?

TypeScript is JavaScript plus a static type system. It reports type errors before the code runs, then the types are erased.

- Type checking and producing JavaScript are separate jobs. Vite, esbuild, and Node.js only strip or transform types, so run `tsc --noEmit` in CI.
- Node.js type stripping rejects syntax that needs generated code: `enum`, parameter properties, and namespaces with runtime code. `erasableSyntaxOnly` (5.8) makes the compiler reject it too.
- Follow-up, "is it sound?": no. `any`, assertions, and mutable array covariance can all make a type lie.

### 2. Does renaming `.js` to `.ts` improve the code?

Partly. You immediately get inference, autocomplete, and errors for unknown members. You also get errors on untyped parameters. For a large codebase, migrate gradually: `allowJs` and `checkJs`, leaf modules first.

### 3. How do you type primitives, objects, and arrays?

```typescript
const title: string = "Intro";
const user: { id: number; name: string } = { id: 1, name: "Ada" };
const ids: number[] = [1, 2]; // same type as Array<number>
const point: [x: number, y: number] = [0, 1]; // tuple: fixed length

// @ts-expect-error: excess property on a fresh object literal
const extra: { id: number } = { id: 1, surname: "L" };

const wider = { id: 1, surname: "L" };
const accepted: { id: number } = wider; // OK: structural typing

export { title, user, ids, point, extra, accepted };
```

Follow-up, "why does the second assignment pass?": compatibility depends on shape. The excess property check is an extra check that applies to fresh literals only.

### 4. What is the difference between explicit and implicit types?

Explicit types are written; implicit types are inferred. `let` widens a literal, `const` keeps it, but the properties of a `const` object still widen because they are mutable.

```typescript
let status = "idle"; // string
const fixed = "idle"; // "idle"
const config = { mode: "dark" }; // { mode: string }
const frozen = { mode: "dark" } as const; // { readonly mode: "dark" }

type Theme = { mode: "dark" | "light" };
const theme = { mode: "dark" } satisfies Theme;
const mode: "dark" = theme.mode; // checked against Theme, still narrow

status = "busy";
// @ts-expect-error: mode was widened to string
const broken: Theme = config;

export { fixed, frozen, mode, broken };
```

Return types: annotate exported functions so a wrong body fails at its source, not in callers. `isolatedDeclarations` (5.5) requires explicit types on exports whose type is not trivially inferable.

### 5. Write `getFullName` and type it correctly

```typescript
export function getFullName(name: string, surname: string): string {
  return `${name} ${surname}`;
}

// @ts-expect-error: a missing argument is a compile error
getFullName("Ada");
```

Follow-up, "two strings are easy to swap": take an object parameter, or brand the types (see [structural typing and branding](../type-system/references/structural-typing-and-branding.md)).

### 6. What is an interface?

A named contract for the shape of an object. It is reusable, can be extended, can be implemented by a class, and disappears at runtime.

```typescript
interface Person {
  name: string;
  greet(): string;
}

class Student implements Person {
  name = "Ada";
  greet(): string {
    return `Hello, ${this.name}`;
  }
}

// @ts-expect-error: greet is missing
class Ghost implements Person {
  name = "Boo";
}

export { Student, Ghost };
```

`implements` only checks the class. It adds no members and does not infer method parameter types.

### 7. What is a type alias?

`type` gives a name to any type: a primitive, union, tuple, function, or mapped type. An alias does not create a distinct type, so `type UserId = string` still accepts any string.

### 8. What is the difference between `type` and `interface`?

| Capability                                       | `interface`          | `type`                           |
| ------------------------------------------------ | -------------------- | -------------------------------- |
| Object shapes; `implements` by a class           | Yes                  | Yes, unless it is a union        |
| Unions, primitives, mapped and conditional types | No                   | Yes                              |
| Composition                                      | `extends`            | `&`                              |
| Conflicting property                             | Error at declaration | Property may become `never`      |
| Declaration merging                              | Yes                  | No, duplicate names are an error |
| Assignable to `Record<string, unknown>`          | No                   | Yes, implicit index signature    |

```typescript
interface Base {
  id: string;
}
// @ts-expect-error: id has an incompatible type
interface Bad extends Base {
  id: number;
}

type Mixed = Base & { id: number };
type MixedId = Mixed["id"]; // never
const isNever: [MixedId] extends [never] ? true : false = true;

type Alias = { id: string };
declare const alias: Alias;
declare const base: Base;
const fromAlias: Record<string, unknown> = alias;
// @ts-expect-error: an interface has no implicit index signature
const fromInterface: Record<string, unknown> = base;

export { isNever, fromAlias, fromInterface };
export type { Bad };
```

Good closing line: "I use `interface` for object contracts that get extended and `type` for everything else, but I follow the codebase's convention." Details in [declarations and style](../type-system/references/declarations-and-style.md).

### 9. What is a union?

A value that may be one of several types. Before narrowing, only operations valid for **every** member are allowed.

```typescript
function formatId(id: string | number): string {
  // @ts-expect-error: toFixed does not exist on string
  id.toFixed(2);
  return typeof id === "string" ? id : id.toFixed(2);
}

// A union return loses the link with the input; a generic keeps it.
function sameUnion(id: string | number): string | number {
  return id;
}
function sameGeneric<T extends string | number>(id: T): T {
  return id;
}

// @ts-expect-error: string | number is not number
const lost: number = sameUnion(1);
const kept: number = sameGeneric(1);

export { formatId, lost, kept };
```

### 10. What is type narrowing?

Control flow analysis reduces a type after a runtime check.

| Check                    | Use for                             | Trap                                                     |
| ------------------------ | ----------------------------------- | -------------------------------------------------------- |
| `typeof`                 | Primitives, functions               | `typeof null === "object"`                               |
| Discriminant (`x.state`) | Unions of objects; the best default | Every member needs the same literal-typed property       |
| `in`                     | Objects without a discriminant      | Breaks when another member later gains the same property |
| `instanceof`             | Classes such as `Date`              | Fails across realms; useless for interfaces              |
| Truthiness               | Removing `null` and `undefined`     | Also removes `0`, `""`, and `NaN`                        |
| Predicate `x is T`       | Reusable checks                     | The compiler trusts the body of an explicit predicate    |

The classic exercise is a network state, with an exhaustiveness check:

```typescript
type NetworkState =
  | { state: "loading" }
  | { state: "failed"; code: number }
  | { state: "success"; response: { title: string } };

export function describe(network: NetworkState): string {
  switch (network.state) {
    case "loading":
      return "Loading";
    case "failed":
      return `Error ${network.code}`;
    case "success":
      return network.response.title;
    default: {
      const unhandled: never = network; // fails to compile if a member is added
      return unhandled;
    }
  }
}
```

Two improvements since the video:

```typescript
// 5.5: simple predicates are inferred
const names = ["Ada", null, "Lin"].filter((name) => name !== null);
const typed: string[] = names;

// 5.4: narrowing survives in closures created after the last assignment
export function later(input: string | number): () => string {
  if (typeof input === "number") input = String(input);
  return () => input.toUpperCase();
}

export { typed };
```

## What changed since the video?

A common senior question: "what is new in TypeScript?"

| Version        | Worth mentioning                                                                                                                            |
| -------------- | ------------------------------------------------------------------------------------------------------------------------------------------- |
| 5.4            | `NoInfer<T>`, narrowing preserved in closures                                                                                               |
| 5.5            | Inferred type predicates, regular expression checking, `isolatedDeclarations`                                                               |
| 5.8            | `erasableSyntaxOnly`, for running TypeScript through type stripping                                                                         |
| 6.0 (Mar 2026) | Transition release. `strict` on by default, `types` defaults to `[]`, `rootDir` to the `tsconfig.json` directory; legacy options deprecated |
| 7.0 (Jul 2026) | Compiler ported to Go, typically 8 to 12 times faster on full builds. Options deprecated in 6.0 become errors. No programmatic API          |
| 7.1 (Dec 2026) | New programmatic API, content mappers for formats such as Vue or Svelte, `es2026` target, import attributes in ambient modules              |

Removed in 7.0: `target: es5`, `baseUrl`, `moduleResolution: node` and `classic`, AMD/UMD/SystemJS output, and `esModuleInterop: false`. Use `nodenext` or `bundler` resolution, and relative `paths`. Full list and upgrade steps: [tsconfig and upgrades](tsconfig-and-upgrades.md).

**"Did version 7 change the language?"** Barely. It is a faithful port, meant to give the same results as 6.0. One type-level exception: template literal inference now splits strings by Unicode code point, not UTF-16 unit.

**"How would you upgrade a 5.x project?"** Go through 6.0, fix its deprecations without leaving `ignoreDeprecations` on, set `types` and `rootDir` explicitly, then move to 7. Check that tools using the compiler API (linters, framework plugins) support the new one; `@typescript/typescript6` lets both versions coexist.

Sources: [6.0](https://devblogs.microsoft.com/typescript/announcing-typescript-6-0/), [7.0](https://devblogs.microsoft.com/typescript/announcing-typescript-7-0/), and [7.1](https://devblogs.microsoft.com/typescript/announcing-typescript-7-1/) announcements; [release notes](https://www.typescriptlang.org/docs/handbook/release-notes/overview.html) for 5.x; [Node.js TypeScript support](https://nodejs.org/api/typescript.html).

## Also expect

| Question                              | Read                                                                                          |
| ------------------------------------- | --------------------------------------------------------------------------------------------- |
| Making invalid states unrepresentable | [Illegal states](../type-system/references/illegal-states-and-exhaustiveness.md)              |
| Branded types                         | [Structural typing and branding](../type-system/references/structural-typing-and-branding.md) |
| Validating external data              | [Zod](../zod/SKILL.md)                                                                        |
| Closures, `this`, event loop          | [Runtime mechanics](js-runtime-mechanics.md)                                                  |

### Drill: rebuild the utility types

Write each one without looking, then explain it.

```typescript
type MyReadonly<T> = { readonly [K in keyof T]: T[K] };
type MyPartial<T> = { [K in keyof T]?: T[K] };
type MyPick<T, K extends keyof T> = { [P in K]: T[P] };
type MyExclude<T, U> = T extends U ? never : T; // distributes over unions
type MyOmit<T, K extends PropertyKey> = MyPick<T, MyExclude<keyof T, K>>;
type MyReturnType<F> = F extends (...args: never[]) => infer R ? R : never;

type User = { id: number; name: string };

const user: MyReadonly<User> = { id: 1, name: "Ada" };
// @ts-expect-error: readonly
user.id = 2;

const patch: MyPartial<User> = {};
const named: MyOmit<User, "id"> = { name: "Ada" };
const result: MyReturnType<(id: number) => string> = "ok";

export { patch, named, result };
```

## Running a mock interview

When the user asks to practise: ask one question at a time, wait for the answer, then grade the rule, the example, and the limit. Ask the listed follow-up before showing the reference answer. Finish with the two weakest topics to review.
