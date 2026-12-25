# TypeScript Interview Prep: Advanced Topics and Exercises

Questions 39 to 50, then type-level exercises. Continues [core topics](interview-prep-core.md). Answers are based on the official [TypeScript Handbook](https://www.typescriptlang.org/docs/handbook/intro.html), with original examples checked against TypeScript 7.1.

Every code block compiles on its own; `@ts-expect-error` marks lines that must fail.

## Questions

### 39. What is function overloading?

Several call signatures over one implementation, whose own signature is hidden from callers. Put specific signatures first. Prefer a union parameter when the return type does not change. ([docs](https://www.typescriptlang.org/docs/handbook/2/functions.html#function-overloads))

```typescript
function parse(input: string): number;
function parse(input: string[]): number[];
function parse(input: string | string[]): number | number[] {
  return Array.isArray(input) ? input.map(Number) : Number(input);
}

const one: number = parse("1");
const many: number[] = parse(["1", "2"]);

declare const either: string | string[];
// @ts-expect-error: a call must match one single overload
parse(either);

export { one, many };
```

### 40. What does `extends` mean?

It depends on the position:

| Position                | Meaning                                   |
| ----------------------- | ----------------------------------------- |
| `class A extends B`     | Runtime inheritance                       |
| `interface A extends B` | Adds members to a contract                |
| `<T extends U>`         | Constraint: `T` must be assignable to `U` |
| `T extends U ? X : Y`   | Conditional type: a test on assignability |

### 41. What are `keyof`, `typeof`, and indexed access?

`keyof T` is the union of its keys, `typeof value` is the type of a value, and `T[K]` is the type of a property. ([docs](https://www.typescriptlang.org/docs/handbook/2/indexed-access-types.html))

```typescript
const routes = { home: "/", user: "/users/:id" } as const;
type RouteName = keyof typeof routes; // "home" | "user"
type RoutePath = (typeof routes)[RouteName]; // "/" | "/users/:id"

function pluck<T, K extends keyof T>(items: readonly T[], key: K): T[K][] {
  return items.map((item) => item[key]);
}
const names: string[] = pluck([{ id: 1, name: "Ada" }], "name");
// @ts-expect-error: not a key
pluck([{ id: 1 }], "name");

type A = { id: number; a: string };
type B = { id: number; b: string };
const shared: keyof (A | B) = "id"; // only common keys
const all: keyof (A & B) = "a"; // every key

const path: RoutePath = "/";
export { names, shared, all, path };
```

### 42. What is a mapped type?

It builds an object type by iterating over keys. `+` and `-` add or remove `?` and `readonly`; `as` renames or filters keys. Mapping directly over `keyof T` keeps the original modifiers. ([docs](https://www.typescriptlang.org/docs/handbook/2/mapped-types.html))

```typescript
type Mutable<T> = { -readonly [K in keyof T]: T[K] };
type Getters<T> = {
  [K in keyof T & string as `get${Capitalize<K>}`]: () => T[K];
};
type OnlyStrings<T> = {
  [K in keyof T as T[K] extends string ? K : never]: T[K];
};

type User = { readonly id: number; name: string };

const user: Mutable<User> = { id: 1, name: "Ada" };
user.id = 2;
const getters: Getters<User> = { getId: () => 1, getName: () => "Ada" };
const strings: OnlyStrings<User> = { name: "Ada" };

export { user, getters, strings };
```

### 43. What are conditional types and distribution?

`T extends U ? X : Y` chooses a type. When `T` is a bare type parameter, a union is tested member by member. Wrap both sides in a tuple to test it as a whole. ([docs](https://www.typescriptlang.org/docs/handbook/2/conditional-types.html#distributive-conditional-types))

```typescript
type ToArray<T> = T extends unknown ? T[] : never;
type ToArrayWhole<T> = [T] extends [unknown] ? T[] : never;

// @ts-expect-error: string[] | number[] cannot be mixed
const split: ToArray<string | number> = ["a", 1];
const mixed: ToArrayWhole<string | number> = ["a", 1];

// never is the empty union: nothing to distribute, so the result is never
type Broken<T> = T extends never ? true : false;
type IsNever<T> = [T] extends [never] ? true : false;
const brokenIsNever: [Broken<never>] extends [never] ? true : false = true;
const works: IsNever<never> = true;

export { split, mixed, brokenIsNever, works };
```

### 44. What does `infer` do?

It names a type found inside a pattern, in the `extends` clause of a conditional type only. ([docs](https://www.typescriptlang.org/docs/handbook/2/conditional-types.html#inferring-within-conditional-types))

```typescript
type ElementOf<T> = T extends readonly (infer E)[] ? E : never;
type FirstArg<F> = F extends (first: infer A, ...rest: never[]) => unknown
  ? A
  : never;
type Port<S> = S extends `${string}:${infer P extends number}` ? P : never;

const element: ElementOf<string[]> = "a";
const arg: FirstArg<(id: number, name: string) => void> = 1;
const port: Port<"localhost:3000"> = 3000; // number literal, not a string

export { element, arg, port };
```

### 45. What are template literal types?

String types built from other types. Unions multiply, which can create very large types. ([docs](https://www.typescriptlang.org/docs/handbook/2/template-literal-types.html))

```typescript
type EventName<T> = `${keyof T & string}Changed`;
declare function on<T, K extends keyof T & string>(
  target: T,
  event: `${K}Changed`,
  handler: (value: T[K]) => void,
): void;

const person = { name: "Ada", age: 36 };
export function watch(): void {
  on(person, "ageChanged", (age) => age.toFixed());
  // @ts-expect-error: no such property
  on(person, "emailChanged", () => {});
}

const event: EventName<typeof person> = "nameChanged";
export { event };
```

### 46. How do you write a type predicate or an assertion function?

A predicate returns a boolean; an assertion function throws. The compiler trusts both, so a wrong body creates a silent lie. ([docs](https://www.typescriptlang.org/docs/handbook/2/narrowing.html#using-type-predicates))

```typescript
type User = { id: number; name: string };

function isUser(value: unknown): value is User {
  return (
    typeof value === "object" &&
    value !== null &&
    "id" in value &&
    typeof value.id === "number" &&
    "name" in value &&
    typeof value.name === "string"
  );
}

function assertUser(value: unknown): asserts value is User {
  if (!isUser(value)) throw new TypeError("Not a user");
}

export function nameFrom(json: string): string {
  const data: unknown = JSON.parse(json);
  assertUser(data);
  return data.name;
}
```

- A predicate must be true **if and only if** the type matches, because the `else` branch narrows too.
- Since 5.5, simple predicates are inferred when there is no return annotation.
- An assertion function must be a declaration or have an explicit type on its name.

For large shapes, use a schema library; see [Zod](../zod/SKILL.md).

### 47. What is a recursive type?

A type that refers to itself, for trees and nested data. Recursive conditional types have a depth limit; use an accumulator to make them tail-recursive.

```typescript
type Json = string | number | boolean | null | Json[] | { [key: string]: Json };
const data: Json = { tags: ["a", { deep: null }] };
// @ts-expect-error: a function is not JSON
const bad: Json = { run: () => {} };

export { data, bad };
```

### 48. When is one function assignable to another?

Parameters are compared in the opposite direction (contravariant), return types in the same direction (covariant). Extra parameters in the target are fine to ignore. ([docs](https://www.typescriptlang.org/docs/handbook/type-compatibility.html))

```typescript
type Animal = { name: string };
type Dog = Animal & { bark(): void };

const handleAnimal = (animal: Animal): void => console.log(animal.name);
const handleDog = (dog: Dog): void => dog.bark();

const forDogs: (dog: Dog) => void = handleAnimal; // safe
// @ts-expect-error: an Animal may not bark
const forAnimals: (animal: Animal) => void = handleDog;

type MethodStyle = { handle(animal: Animal): void };
const unsafe: MethodStyle = { handle: handleDog }; // accepted: methods are bivariant

export { forDogs, forAnimals, unsafe };
```

### 49. What is declaration merging?

Interfaces with the same name in the same scope combine. Its main use is module augmentation, such as adding a field to a library's request type. Type aliases do not merge. ([docs](https://www.typescriptlang.org/docs/handbook/declaration-merging.html))

An object type can also have a call signature next to properties (a "hybrid type"), as with a function that carries a `version` field:

```typescript
interface Settings {
  theme: string;
}
interface Settings {
  language: string;
}
const settings: Settings = { theme: "dark", language: "en" };

type Counter = { (): number; reset(): void };
let count = 0;
const counter: Counter = Object.assign(() => ++count, {
  reset: () => {
    count = 0;
  },
});

export { settings, counter };
```

### 50. What are decorators?

Functions that wrap or replace a class or its members. TypeScript 5.0 implemented the standard ECMAScript proposal, which needs no flag. The older version, behind `experimentalDecorators`, has a different signature and is still used by frameworks such as NestJS and by the [handbook page](https://www.typescriptlang.org/docs/handbook/decorators.html). See the [5.0 release notes](https://www.typescriptlang.org/docs/handbook/release-notes/typescript-5-0.html#decorators) for the standard form.

```typescript
function logged<This, Args extends unknown[], R>(
  method: (this: This, ...args: Args) => R,
  context: ClassMethodDecoratorContext,
) {
  return function (this: This, ...args: Args): R {
    console.log(String(context.name), args);
    return method.apply(this, args);
  };
}

export class Calculator {
  @logged
  add(a: number, b: number): number {
    return a + b;
  }
}
```

### Quick answers

| Topic                                                                                      | One line                                                                                   |
| ------------------------------------------------------------------------------------------ | ------------------------------------------------------------------------------------------ |
| [Symbols](https://www.typescriptlang.org/docs/handbook/symbols.html)                       | `unique symbol` ties a type to one `const` symbol; the usual key for branded types         |
| [Iterators](https://www.typescriptlang.org/docs/handbook/iterators-and-generators.html)    | Accept `Iterable<T>` when you only loop; `for...of` gives values, `for...in` gives keys    |
| [Mixins](https://www.typescriptlang.org/docs/handbook/mixins.html)                         | A function that takes a class and returns an extended class; prefer composition            |
| [Project references](https://www.typescriptlang.org/docs/handbook/project-references.html) | `composite` projects built in order with `tsc -b`; enforce boundaries in a monorepo        |
| [Utility types](https://www.typescriptlang.org/docs/handbook/utility-types.html)           | Also know `Extract`, `NonNullable`, `InstanceType`, `ConstructorParameters`, and `NoInfer` |

## Exercises

From antfu's [type-challenges](https://github.com/type-challenges/type-challenges) (MIT). Solve each one in the project's playground before reading the solution. The solutions below are original and pass the project's own test cases.

Method: write two or three expected results first, choose the tool (mapped type, `infer`, recursion, or distribution), then test `never`, `any`, unions, and empty tuples.

### Warm-up: "do it yourself" and the easy level

All 13 easy challenges, including the ones interviewers ask most: readonly, first, tuple length, if, and concat.

```typescript
type Equal<X, Y> =
  (<T>() => T extends X ? 1 : 2) extends <T>() => T extends Y ? 1 : 2
    ? true
    : false;

type MyPick<T, K extends keyof T> = { [P in K]: T[P] };
type MyReadonly<T> = { readonly [K in keyof T]: T[K] };
type TupleToObject<T extends readonly PropertyKey[]> = {
  [V in T[number]]: V;
};
type First<T extends readonly unknown[]> = T extends readonly [
  infer Head,
  ...unknown[],
]
  ? Head
  : never;
type Length<T extends readonly unknown[]> = T["length"];
type MyExclude<T, U> = T extends U ? never : T;
type MyAwaited<T> = T extends PromiseLike<infer V> ? MyAwaited<V> : T;
type If<C extends boolean, T, F> = C extends true ? T : F;
type Concat<A extends readonly unknown[], B extends readonly unknown[]> = [
  ...A,
  ...B,
];
type Includes<T extends readonly unknown[], U> = T extends readonly [
  infer Head,
  ...infer Tail,
]
  ? Equal<Head, U> extends true
    ? true
    : Includes<Tail, U>
  : false;
type Push<T extends unknown[], U> = [...T, U];
type Unshift<T extends unknown[], U> = [U, ...T];
type MyParameters<F extends (...args: never[]) => unknown> = F extends (
  ...args: infer A
) => unknown
  ? A
  : never;
```

Say why each works. `If<boolean, "a", 2>` is `"a" | 2`, because `boolean` is `true | false` and distributes. `T["length"]` is a literal only for tuples. `First` tests the shape because `T[0]` on an empty tuple is `undefined`, not `never`.

### Medium

```typescript
type MyReturnType<F> = F extends (...args: never[]) => infer R ? R : never;
type MyOmit<T, K extends keyof T> = {
  [P in keyof T as P extends K ? never : P]: T[P];
};
type DeepReadonly<T> = T extends (...args: never[]) => unknown
  ? T
  : { readonly [K in keyof T]: DeepReadonly<T[K]> };
type TupleToUnion<T extends readonly unknown[]> = T[number];
type Last<T extends readonly unknown[]> = T extends readonly [
  ...unknown[],
  infer L,
]
  ? L
  : never;
type Space = " " | "\n" | "\t";
type Trim<S extends string> = S extends
  `${Space}${infer R}` | `${infer R}${Space}`
  ? Trim<R>
  : S;
type StringToUnion<S extends string> = S extends `${infer C}${infer R}`
  ? C | StringToUnion<R>
  : never;
type Merge<A, B> = {
  [K in keyof A | keyof B]: K extends keyof B
    ? B[K]
    : K extends keyof A
      ? A[K]
      : never;
};
type IsNever<T> = [T] extends [never] ? true : false;
type IsUnion<T, Copy = T> = [T] extends [never]
  ? false
  : T extends unknown
    ? [Copy] extends [T]
      ? false
      : true
    : never;
type Flatten<T extends readonly unknown[]> = T extends readonly [
  infer Head,
  ...infer Tail,
]
  ? Head extends readonly unknown[]
    ? [...Flatten<Head>, ...Flatten<Tail>]
    : [Head, ...Flatten<Tail>]
  : [];
type Permutation<T, Item = T> = [T] extends [never]
  ? []
  : Item extends T
    ? [Item, ...Permutation<Exclude<T, Item>>]
    : never;
type ParseUrlParams<S extends string> = S extends `${string}:${infer Rest}`
  ? Rest extends `${infer Param}/${infer Tail}`
    ? Param | ParseUrlParams<Tail>
    : Rest
  : never;
```

`IsUnion` and `Permutation` use the same trick: one parameter distributes while its copy keeps the whole union.

### Hard

```typescript
// Function parameters are contravariant, so inferring one type for all of them intersects
type UnionToIntersection<U> = (
  U extends unknown ? (arg: U) => void : never
) extends (arg: infer I) => void
  ? I
  : never;

// any absorbs the intersection; every other type gives 1 & T, which excludes 0
type IsAny<T> = 0 extends 1 & T ? true : false;

type GetRequired<T> = {
  [K in keyof T as T[K] extends Required<T>[K] ? K : never]: T[K];
};

// An underscore is removed only before a letter, i.e. when case changes the character
type CamelCase<S extends string> =
  S extends `${infer Head}_${infer Next}${infer Tail}`
    ? Uppercase<Next> extends Lowercase<Next>
      ? `${Lowercase<Head>}_${CamelCase<`${Next}${Tail}`>}`
      : `${Lowercase<Head>}${Uppercase<Next>}${CamelCase<Tail>}`
    : Lowercase<S>;
```

### What to practise next

| Skill                  | Challenges                                                                    |
| ---------------------- | ----------------------------------------------------------------------------- |
| Mapped types           | Readonly 2, PartialByKeys, RequiredByKeys, Mutable, PickByType, ObjectEntries |
| Tuples and recursion   | Pop, Shift, Reverse, Chunk, Zip, Tuple to Nested Object                       |
| Strings                | Replace, ReplaceAll, KebabCase, StartsWith, Split, Length of String           |
| Inference in functions | Append Argument, Promise.all, Chainable Options, Currying 1                   |
| Application typing     | Simple Vue, Typed Get, Object Key Paths, Dynamic Route                        |
| Rare in interviews     | Extreme level: arithmetic, sorting, JSON parser                               |

A two-week plan: easy level on days 1 to 2, two medium challenges a day on days 3 to 11, then two hard ones to discuss on days 12 to 14. Explaining a solution matters more than the number solved, and in application code the best answer is often "I would not write this type".

## Structured practice

Execute Program has three interactive courses with spaced repetition: [TypeScript Basics](https://www.executeprogram.com/courses/typescript-basics), [Everyday TypeScript](https://www.executeprogram.com/courses/everyday-typescript), and [Advanced TypeScript](https://www.executeprogram.com/courses/advanced-typescript). Their public outlines served as a coverage checklist here; no lesson content is reproduced.

| Course              | Matching questions                  |
| ------------------- | ----------------------------------- |
| TypeScript Basics   | 1 to 10, 16, 17, 19, 23, 27, 30     |
| Everyday TypeScript | 8 to 15, 18 to 26, 28 to 30, 38, 48 |
| Advanced TypeScript | 39 to 49, and the exercises         |
