# Total TypeScript: practical type design

Use for type derivation, literal widening, `satisfies`, generic inference, conditional-type debugging, justified `any`/`as never`, object-key iteration, type placement, and slow type checking. These are original examples and condensed guidance informed by Matt Pocock's public [Total TypeScript workshops](https://www.totaltypescript.com/workshops), [articles](https://www.totaltypescript.com/articles), and book; this is not a course transcript.

## Derive types when the relationship is intentional

Use `typeof` to obtain a value's type, `keyof` for its keys, `T[K]` for selected property types, and `T[number]` for array elements. Derive only when changes should propagate: a database row and a public API response may need independent contracts. See [Deriving Types](https://www.totaltypescript.com/books/total-typescript-essentials/deriving-types).

```typescript
const jobStates = ["queued", "running", "finished"] as const;
type JobState = (typeof jobStates)[number];

const jobLabels = {
  queued: "Waiting",
  running: "Working",
  finished: "Done",
} as const;
type LabelKey = keyof typeof jobLabels;
type JobLabel = (typeof jobLabels)[LabelKey];
```

Reuse existing domain types rather than reconstructing them from duplicate constants. For derived function results, use `ReturnType<typeof fn>` and `Awaited<ReturnType<typeof asyncFn>>` when that coupling is wanted.

## Choose annotations, `satisfies`, and `as const` deliberately

| Need                                                                    | Tool                    |
| ----------------------------------------------------------------------- | ----------------------- |
| A variable with a declared contract, including future assignments       | `: T`                   |
| Check a value against a contract while keeping its specific keys        | `satisfies T` (TS 4.9+) |
| Preserve literal values and readonly properties in a literal expression | `as const`              |
| Both literal preservation and a shape check                             | `as const satisfies T`  |

`satisfies` supplies contextual typing; it does not guarantee every property stays a literal. `as const` supplies compile-time readonly types, not runtime freezing. Avoid `as T` to silence a mismatch. Follow the project's public return-type policy. See [Annotations and Assertions](https://www.totaltypescript.com/books/total-typescript-essentials/annotations-and-assertions).

```typescript
type JobOptions = { retries: number; queue: "fast" | "bulk" };

const jobs = {
  email: { retries: 3, queue: "fast" },
  report: { retries: 1, queue: "bulk" },
} satisfies Record<string, JobOptions>;

type JobName = keyof typeof jobs; // "email" | "report"
const queue: "fast" = jobs.email.queue;
jobs.email.retries = 5; // number, not the literal 3
```

## Preserve relationships with generics

Use a union parameter when the output does not depend on the input's type. Use a generic when a relationship must survive the call. Use overloads for a small set of genuinely different call signatures; an implementation signature does not itself prove each overload's promised return type. See [Compare function overloads and generics](https://www.totaltypescript.com/tips/compare-function-overloads-and-generics).

```typescript
function getProperty<T, K extends keyof T>(object: T, key: K): T[K] {
  return object[key];
}

const retries = getProperty(jobs.email, "retries"); // number
const selectedQueue = getProperty(jobs.email, "queue"); // "fast"
// @ts-expect-error: the key must exist on the supplied object
getProperty(jobs.email, "timeout");
```

Do not add a caller-chosen return-only generic to a parser or fetch wrapper unless runtime validation establishes that type. A type argument cannot validate a response.

## Choose which argument drives inference

When one argument defines the allowed values and another must fit them, use `NoInfer<T>` (TS 5.4+) on the dependent argument. Otherwise both arguments can contribute candidates and widen the inferred union. This controls inference, not runtime validation. See [NoInfer](https://www.totaltypescript.com/noinfer).

```typescript
function selectQueue<T extends string>(
  allowed: readonly T[],
  selected: NoInfer<T>,
): T {
  return selected;
}

selectQueue(["fast", "bulk"], "fast");
// @ts-expect-error: selected cannot introduce another allowed value
selectQueue(["fast", "bulk"], "urgent");
```

## Distinguish member filtering from whole-union checks

A conditional on a bare type parameter distributes across union members. Wrap both sides in tuples when the entire union must satisfy the condition. Prefer built-ins such as `Extract` and `Exclude` for filtering. See the workshop's [distributivity lesson](https://www.totaltypescript.com/workshops/type-transformations/conditional-types-and-infer/distributivity-in-conditional-types/solution) and the handbook's [distributive conditional types](https://www.typescriptlang.org/docs/handbook/2/conditional-types.html#distributive-conditional-types).

```typescript
type KeepStrings<T> = T extends string ? T : never;
type OnlyStrings<T> = [T] extends [string] ? T : never;

type Filtered = KeepStrings<"fast" | 42>; // "fast"
type Rejected = OnlyStrings<"fast" | 42>; // never
```

## Preserve literals from the call site

A `const` type parameter (TS 5.0+) infers arguments as if the caller wrote `as const`. Use it when the literal types matter to the result; a mutable array constraint defeats it, so constrain with `readonly`. See [const type parameters](https://www.totaltypescript.com/const-type-parameters).

```typescript
function defineQueues<const T extends readonly string[]>(names: T): T {
  return names;
}

const queues = defineQueues(["fast", "bulk"]);
type QueueName = (typeof queues)[number]; // "fast" | "bulk"
```

## Order properties so inference flows

When one callback's return type feeds another callback's parameter in the same object, TypeScript infers in property order. If a parameter is unexpectedly `unknown`, put the producer first or annotate the parameter; `NoInfer` does not fix it. See [property order matters](https://www.totaltypescript.com/property-order-matters).

```typescript
function runStep<T>(step: {
  load: (id: string) => T;
  save: (value: T) => void;
}): void {
  step.save(step.load("job-1"));
}

runStep({ load: (id) => id.length, save: (n) => n.toFixed() });
// @ts-expect-error: save comes first, so n is unknown
runStep({ save: (n) => n.toFixed(), load: (id) => id.length });
```

## Recognize the few legitimate escape hatches

Default to `unknown`, a generic, or validation. These exceptions stay local and do not leak `any` to callers:

| Case                                                 | Use                           | Why the usual choice fails                                                |
| ---------------------------------------------------- | ----------------------------- | ------------------------------------------------------------------------- |
| Constraint meaning "any function"                    | `(...args: any[]) => unknown` | `unknown[]` rejects functions with narrower parameters                    |
| Calling a union of functions whose pairing you know  | `fn(input as never)`          | Parameters intersect, here to `never`; even `any` is not assignable to it |
| Implementing a generic function's conditional return | One assertion inside the body | The compiler often cannot match a branch to the conditional type          |

Keep the assertion in one small function and test every branch at runtime. Prefer a `switch` or overloads when they express the relationship without an assertion. See [`any` considered harmful, except for these cases](https://www.totaltypescript.com/any-considered-harmful) and [`as never`](https://www.totaltypescript.com/as-never).

```typescript
type AnyFunction = (...args: any[]) => unknown;

function withLog<F extends AnyFunction>(fn: F) {
  return (...args: Parameters<F>): ReturnType<F> => {
    console.log(fn.name);
    return fn(...args) as ReturnType<F>;
  };
}

const formatters = {
  string: (value: string) => value.toUpperCase(),
  number: (value: number) => value.toFixed(2),
};

function format(value: string | number): string {
  const kind = typeof value as "string" | "number";
  return formatters[kind](value as never); // kind is computed from value
}
```

## Iterate object keys honestly

`Object.keys` returns `string[]` because a value can carry more properties than its type declares. Use `Object.entries` when only values matter. To index by key, narrow with a predicate; cast to `(keyof T)[]` only for an object created locally. See [iterating over object keys](https://www.totaltypescript.com/iterate-over-object-keys-in-typescript).

```typescript
function isKey<T extends object>(object: T, key: PropertyKey): key is keyof T {
  return Object.hasOwn(object, key); // unlike `in`, ignores the prototype
}

for (const key of Object.keys(jobs)) {
  if (isKey(jobs, key)) console.log(jobs[key].retries);
}
```

## Avoid `{}` as "empty object"

`{}` accepts every value except `null` and `undefined`, including strings. Use `Record<string, never>` for an object without properties, `object` for any non-primitive, and `T extends {}` only to exclude nullish values from a generic. See [the empty object type](https://www.totaltypescript.com/the-empty-object-type-in-typescript).

## Let simple predicates be inferred

Since TS 5.5, a function that returns a single narrowing expression infers its type predicate, which cannot drift from the body the way a written `x is T` can. `filter(Boolean)` still does not narrow. See [type predicate inference](https://www.totaltypescript.com/type-predicate-inference).

```typescript
const names = ["email", null, "report"].filter((name) => name !== null);
const firstName: string | undefined = names[0]; // names is string[]
```

## Place types near their use

Inline or colocate a type used in one file. When several modules share it, move it to the narrowest common location; when several packages share it, to a shared package. Skip a `Component.types.ts` beside every component. A component should declare the props it needs rather than `Pick` them from a database type: derive only when both sides change for the same reason. See [where to put your types](https://www.totaltypescript.com/where-to-put-your-types-in-application-code) and [deriving vs decoupling](https://www.totaltypescript.com/deriving-vs-decoupling).

## Validate by how much you trust the input

| Input                                                               | Runtime validation                                       |
| ------------------------------------------------------------------- | -------------------------------------------------------- |
| Untrusted: requests, forms, `process.argv`, `localStorage`, sockets | Always                                                   |
| Partly trusted: third-party APIs, other teams' services             | By default, so a changed shape fails at the boundary     |
| Controlled: your own API deployed with its client                   | Optional; a stale browser tab can still call a newer API |

See [when should you use Zod](https://www.totaltypescript.com/when-should-you-use-zod) and the local [Zod guidance](../zod/SKILL.md).

## Measure slow type checking

Run `tsc --extendedDiagnostics` first, then `tsc --generateTrace <dir>` to locate expensive files. Only then replace large intersections with `interface extends`, annotate costly inferred returns, or split project references. See [TypeScript performance](https://www.totaltypescript.com/typescript-performance).

## Check inferred types and rejected calls

Run the project's type checker as well as runtime tests: executing transpiled tests alone does not check inference. Pair valid calls with `@ts-expect-error` cases; the directive fails if the next line stops producing an error, but does not verify a particular diagnostic. See [error suppression directives](https://www.totaltypescript.com/books/total-typescript-essentials/annotations-and-assertions#error-suppression-directives).

Use existing `Expect<Equal<...>>` or `expectTypeOf` helpers for exact type checks when available. Without a helper, bidirectional assignments can check a simple inferred union:

```typescript
function checkJobName(name: JobName): void {
  const expected: "email" | "report" = name;
  void expected;
}

function checkExpectedJobName(name: "email" | "report"): JobName {
  return name;
}

checkJobName("email");
// @ts-expect-error: unknown job name
checkJobName("archive");
// @ts-expect-error: verifies inference did not widen the queue to string
const wrongQueue: "bulk" = selectedQueue;
```
