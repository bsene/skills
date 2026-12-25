# TypeScript Interview Prep: Core Topics

Questions 11 to 38. Continues [interview prep](interview-prep.md); followed by [advanced topics and exercises](interview-prep-advanced.md). Answers are based on the official [TypeScript Handbook](https://www.typescriptlang.org/docs/handbook/intro.html), with original examples checked against TypeScript 7.1.

Every code block compiles on its own under default (strict) settings; `@ts-expect-error` marks lines that must fail.

## Special types

### 11. What is `void`?

The return type of a function whose result should be ignored. It is not the same as `undefined`. ([docs](https://www.typescriptlang.org/docs/handbook/2/functions.html#void))

```typescript
type Listener = () => void;
const listener: Listener = () => 42; // OK: callers ignore the value

function log(): void {
  // @ts-expect-error: a declared void function cannot return a value
  return 42;
}

const copy: number[] = [];
[1, 2].forEach((n) => copy.push(n)); // why the first rule exists: push returns a number

export { listener, log };
```

The point to make: a contextual `void` type accepts any return value, a declared one does not.

### 12. What is `never`?

The type with no values. It appears when a function cannot return (it throws or loops forever) and when narrowing has removed every union member. It is assignable to everything; nothing is assignable to it except `never`. In a union it disappears: `string | never` is `string`. ([docs](https://www.typescriptlang.org/docs/handbook/2/narrowing.html#the-never-type))

Follow-up, "`void` or `never`?": a `void` function finishes; a `never` function does not.

### 13. What is `any`?

An opt-out from type checking. It is assignable both ways (except to `never`) and spreads: any property read from it is also `any`. Acceptable during a migration; otherwise prefer `unknown`. ([docs](https://www.typescriptlang.org/docs/handbook/2/everyday-types.html#any))

### 14. What is `unknown`?

The safe counterpart: it accepts any value, but allows nothing until you narrow it. ([docs](https://www.typescriptlang.org/docs/handbook/2/functions.html#unknown))

```typescript
const loose: any = "text";
const crash = () => loose.missing.deep; // compiles, throws at runtime

function lengthOf(value: unknown): number {
  // @ts-expect-error: value is unknown
  value.length;
  return typeof value === "string" ? value.length : 0;
}

function messageOf(error: unknown): string {
  return error instanceof Error ? error.message : String(error);
}

export { crash, lengthOf, messageOf };
```

Follow-up, "where do you meet it?": `catch` variables under `strict`. Anything can be thrown, and a rejected promise's reason is not typed either.

### 15. What are `object`, `{}`, and `Object`?

`object` is any non-primitive. `{}` is any value except `null` and `undefined`, so it accepts `42`. `Object` is close to `{}` and should not be used, like `String` and `Number`. ([docs](https://www.typescriptlang.org/docs/handbook/declaration-files/do-s-and-don-ts.html))

```typescript
const empty: {} = 42;
// @ts-expect-error: a primitive is not an object
const reference: object = 42;

export { empty, reference };
```

## Inference and assertions

### 16. What is type inference?

The compiler derives a type from an initializer, a return expression, or the context. A callback passed to `map` needs no annotation, because its parameter is contextually typed. ([docs](https://www.typescriptlang.org/docs/handbook/2/everyday-types.html#type-annotations-on-variables))

### 17. What is a literal type?

A type with exactly one value, such as `"GET"` or `404`. Alone it is rarely useful; in a union it models a closed set of options. ([docs](https://www.typescriptlang.org/docs/handbook/2/everyday-types.html#literal-types))

```typescript
type Method = "GET" | "POST";
function send(url: string, method: Method): string {
  return `${method} ${url}`;
}

const request = { url: "/users", method: "GET" };
// @ts-expect-error: method was widened to string
send(request.url, request.method);

const exact = { url: "/users", method: "GET" } as const;
send(exact.url, exact.method);

const squares = [1, 2].map((n) => n ** 2); // n: number, from context

export { squares };
```

### 18. What does `as` do, and why is it risky?

It overrides the compiler without converting or checking anything at runtime. The compiler only rejects assertions between unrelated types, and `as unknown as T` bypasses even that. Prefer a runtime check, or `satisfies`. The non-null `!` has the same problem. ([docs](https://www.typescriptlang.org/docs/handbook/2/everyday-types.html#type-assertions))

```typescript
type Account = { email: string };
const account = JSON.parse("{}") as Account;
const lie: string = account.email; // typed string, undefined at runtime

// @ts-expect-error: string and number do not overlap
const impossible = "1" as number;

export { lie, impossible };
```

This is also the answer to "is TypeScript sound?": no, by design. Other holes are `any`, unchecked index access, and mutable array covariance.

## Objects and collections

### 19. What is an optional property?

`name?: T` may be missing; reading it gives `T | undefined`. That differs from `name: T | undefined`, where the key is required. ([docs](https://www.typescriptlang.org/docs/handbook/2/objects.html#optional-properties))

```typescript
type Profile = { name: string; address?: { city: string } };
type Strict = { nickname: string | undefined };

function cityOf(profile: Profile): string {
  return profile.address?.city ?? "unknown";
}
// @ts-expect-error: the key itself is required
const missing: Strict = {};

export { cityOf, missing };
```

- `?.` stops at `null` or `undefined`; `??` falls back only for those two, unlike `||`, which also replaces `0` and `""`.
- `exactOptionalPropertyTypes` rejects an explicit `undefined` for an optional property. It is not part of `strict`.

### 20. How do you type an object with dynamic keys?

Choose by what you know about the keys:

| Keys                      | Use                                    |
| ------------------------- | -------------------------------------- |
| Known, closed set         | `Record<"a" \| "b", V>`                |
| Known, some may be absent | `Partial<Record<"a" \| "b", V>>`       |
| Unknown strings           | `Record<string, V>` or index signature |
| Changing at runtime       | `Map<K, V>`                            |

### 21. What is an index signature?

`{ [key: string]: V }` says any string key gives a `V`. Declared properties must match `V`. The compiler assumes every key exists unless `noUncheckedIndexedAccess` is on. ([docs](https://www.typescriptlang.org/docs/handbook/2/objects.html#index-signatures))

### 22. What is `Record`?

A mapped type giving every key in a union the same value type. With a closed union it is exhaustive: adding a member breaks each incomplete map. ([docs](https://www.typescriptlang.org/docs/handbook/utility-types.html#recordkeys-type))

```typescript
interface Scores {
  [player: string]: number;
}
const scores: Scores = { ada: 3 };
const absent: number = scores.nobody; // typed number, undefined at runtime

type Role = "admin" | "guest";
const labels: Record<Role, string> = { admin: "Admin", guest: "Guest" };
// @ts-expect-error: guest is missing
const partial: Record<Role, string> = { admin: "Admin" };

export { absent, labels, partial };
```

### 23. What is a tuple?

An array type with a fixed length and a type per position. It can have labels, optional elements, and rest elements. Tuples are mutable by default, and `push` is not blocked, so prefer `readonly`. ([docs](https://www.typescriptlang.org/docs/handbook/2/objects.html#tuple-types))

```typescript
type Entry = readonly [key: string, value: number, note?: string];
const entry: Entry = ["age", 36];
const [key, value] = entry; // string, number
// @ts-expect-error: no element at index 3
entry[3];
// @ts-expect-error: push does not exist on a readonly tuple
entry.push("x");

type Row = [id: number, ...tags: string[]];
const row: Row = [1, "a", "b"];

const inferred = [1, "a"]; // (string | number)[], not a tuple

export { key, value, row, inferred };
```

### 24. What does `readonly` do?

It blocks writes to a property at compile time. It is shallow and has no runtime effect; `Object.freeze` acts at runtime but is shallow too. Mutable and readonly object properties are mutually assignable, so an alias can still change the value. Arrays are stricter: `readonly T[]` is not assignable to `T[]`. ([docs](https://www.typescriptlang.org/docs/handbook/2/objects.html#readonly-properties))

```typescript
type Home = { readonly owner: { name: string } };
const home: Home = { owner: { name: "Ada" } };
home.owner.name = "Lin"; // allowed: shallow
// @ts-expect-error: the property itself is readonly
home.owner = { name: "Bob" };

const alias: { owner: { name: string } } = home; // allowed
alias.owner = { name: "Bob" }; // changes home as well

const list: readonly number[] = [1, 2];
// @ts-expect-error: cannot give a readonly array to mutable code
const mutable: number[] = list;

export { mutable };
```

### 25. What are `Partial` and `Required`?

`Partial<T>` makes every property optional; `Required<T>` makes every property mandatory. Both are shallow. `Partial` suits update functions, and `Required` suits options after defaults are applied. ([docs](https://www.typescriptlang.org/docs/handbook/utility-types.html))

### 26. What are `Pick` and `Omit`?

`Pick<T, K>` keeps the listed keys; `Omit<T, K>` removes them. ([docs](https://www.typescriptlang.org/docs/handbook/utility-types.html#picktype-keys))

```typescript
type User = { id: number; name: string; email?: string };

function update(user: User, patch: Partial<Omit<User, "id">>): User {
  return { ...user, ...patch };
}
update({ id: 1, name: "Ada" }, { name: "Lin" });
// @ts-expect-error: id cannot be patched
update({ id: 1, name: "Ada" }, { id: 2 });

type Preview = Pick<User, "id" | "name">;
const preview: Preview = { id: 1, name: "Ada" };
const full: Required<User> = { id: 1, name: "Ada", email: "ada@example.com" };

type Typo = Omit<User, "nmae">; // no error: Omit does not check its keys
const typo: Typo = { id: 1, name: "Ada" };

type Shape = { kind: "a"; x: number } | { kind: "b"; y: number };
const lossy: Omit<Shape, "kind"> = { x: 1 };
// @ts-expect-error: only common keys survive, so x can no longer be read
lossy.x;

export { preview, full, typo, lossy };
```

Good follow-ups to volunteer: `Omit` accepts unknown keys, and it does not distribute over unions.

## Functions, classes, and enums

### 27. What are generics?

Type parameters that keep a relationship between inputs and output. Constrain them with `extends`, give defaults with `=`. ([docs](https://www.typescriptlang.org/docs/handbook/2/generics.html))

```typescript
function first<T>(items: readonly T[]): T | undefined {
  return items[0];
}
const n = first([1, 2]); // number | undefined

function longest<T extends { length: number }>(a: T, b: T): T {
  return a.length >= b.length ? a : b;
}
longest("ab", "abc");
// @ts-expect-error: number has no length
longest(1, 2);

interface Page<T = unknown> {
  items: T[];
  next?: string;
}
async function loadAll<T>(load: () => Promise<Page<T>>): Promise<T[]> {
  return (await load()).items;
}

export { n, loadAll };
```

Follow-up, "when not to use one?": when the parameter appears only once in the signature. It links nothing, so a plain type or `unknown` is clearer.

### 28. How do you work with classes?

A class creates both a value and an instance type. TypeScript adds visibility, `readonly`, `abstract`, `implements`, and `override`. ([docs](https://www.typescriptlang.org/docs/handbook/2/classes.html))

```typescript
abstract class Shape {
  static count = 0;
  readonly name: string;
  #secret = 1; // JavaScript private: enforced at runtime
  private hint = 2; // TypeScript private: erased
  protected constructor(name: string) {
    this.name = name;
    Shape.count += this.#secret;
  }
  abstract area(): number;
  describe(): string {
    return `${this.name}: ${this.area()}`;
  }
}

class Square extends Shape {
  readonly side: number;
  constructor(side: number) {
    super("square");
    this.side = side;
  }
  override area(): number {
    return this.side ** 2;
  }
}

const square = new Square(2);
// @ts-expect-error: private
square.hint;
square["hint"]; // allowed: bracket access is an escape hatch
// @ts-expect-error: an abstract class cannot be instantiated
new Shape("x");

export { square };
```

- Classes are compared structurally, except that `private`, `protected`, or `#private` members make them effectively nominal.
- A detached method loses `this`. Use an arrow function property (one copy per instance, no `super`) or a `this` parameter.
- Parameter properties (`constructor(private x: number)`) are short, but type stripping rejects them.

### 29. What is an enum?

A named set of constants, and one of the few TypeScript features that produces runtime code. ([docs](https://www.typescriptlang.org/docs/handbook/enums.html))

```typescript
enum Level {
  Low,
  High,
}
const label: string = Level[0]; // reverse mapping, numeric enums only
// @ts-expect-error: 9 is not a member
const invalid: Level = 9;

enum Color {
  Red = "RED",
}
// @ts-expect-error: string enums do not accept the raw string
const red: Color = "RED";

// The erasable alternative
const Status = { Active: "active", Closed: "closed" } as const;
type Status = (typeof Status)[keyof typeof Status];
const status: Status = "active"; // raw values are accepted

export { label, invalid, red, status };
```

Recommended answer: use a union of literals, or an `as const` object when you need runtime values. Avoid `const enum` in published packages.

### 30. How do you type functions as values, promises, and async code?

```typescript
type Predicate<T> = (item: T) => boolean;
function keep<T>(items: T[], test: Predicate<T>): T[] {
  return items.filter(test);
}

async function loadUser(id: number): Promise<{ id: number }> {
  return { id };
}
type Loaded = Awaited<ReturnType<typeof loadUser>>; // { id: number }
type Args = Parameters<typeof loadUser>; // [id: number]

async function both(): Promise<[Loaded, string]> {
  return Promise.all([loadUser(1), Promise.resolve("ok")]);
}

const callArgs: Args = [1];
export { keep, both, callArgs };
```

An `async` function always returns a `Promise`. A callback may ignore parameters it does not need, so do not mark callback parameters optional for that reason. ([docs](https://www.typescriptlang.org/docs/handbook/2/functions.html))

## Platform

### 31. How do you work with the DOM?

`lib.dom.d.ts` types the browser API. Lookups can return `null`, and the element type is known only when the selector is a tag name. ([docs](https://www.typescriptlang.org/docs/handbook/dom-manipulation.html))

```typescript
const byTag = document.querySelector("input"); // HTMLInputElement | null
const byClass = document.querySelector(".email"); // Element | null

// @ts-expect-error: Element has no value, and it may be null
byClass.value;

if (byClass instanceof HTMLInputElement) {
  byClass.value = "checked at runtime";
}

byTag?.addEventListener("input", (event) => {
  // @ts-expect-error: target is EventTarget | null
  event.target.value;
  if (event.currentTarget instanceof HTMLInputElement) {
    console.log(event.currentTarget.value);
  }
});

export {};
```

`querySelector<HTMLInputElement>(".email")` also compiles, but it is an unchecked assertion. Prefer `instanceof`.

### 32. How do you use TypeScript with React?

Type the props, let state infer when the initial value is enough, and type events by element. Checked with React 19 types. ([docs](https://react.dev/learn/typescript))

```tsx
import { useRef, useState } from "react";
import type { ChangeEvent, ComponentProps, ReactNode } from "react";

type User = { id: number; name: string };

type FieldProps = ComponentProps<"input"> & { label: ReactNode };
function Field({ label, ...input }: FieldProps) {
  return (
    <label>
      {label} <input {...input} />
    </label>
  );
}

// Generic component: item and render stay linked
type ListProps<T> = {
  items: readonly T[];
  getKey: (item: T) => string | number;
  render: (item: T) => ReactNode;
};
function List<T>({ items, getKey, render }: ListProps<T>) {
  return (
    <ul>
      {items.map((item) => (
        <li key={getKey(item)}>{render(item)}</li>
      ))}
    </ul>
  );
}

export function Search({ users }: { users: User[] }) {
  const [query, setQuery] = useState(""); // string
  const [selected, setSelected] = useState<User | null>(null); // annotation needed
  const input = useRef<HTMLInputElement>(null);

  function onChange(event: ChangeEvent<HTMLInputElement>) {
    setQuery(event.currentTarget.value);
  }

  return (
    <>
      <Field label="Search" ref={input} value={query} onChange={onChange} />
      <button onClick={() => input.current?.focus()}>Focus</button>
      <List
        items={users.filter((user) => user.name.includes(query))}
        getKey={(user) => user.id}
        render={(user) => (
          <button onClick={() => setSelected(user)}>{user.name}</button>
        )}
      />
      {selected?.name}
    </>
  );
}
```

Follow-ups: model variant props as a discriminated union instead of many optional booleans. In React 19, `ref` is a normal prop and `useRef` requires an argument. `React.FC` is optional and does not support generic components well.

## Tooling

### 33. What is `tsconfig.json`?

It marks a project root and sets which files are included and how they are checked and emitted. `exclude` only filters `include`; an excluded file is still loaded if something imports it. Use `extends` to share a base. ([docs](https://www.typescriptlang.org/docs/handbook/tsconfig-json.html))

A sound Node.js library setup for 7.x:

```json
{
  "compilerOptions": {
    "target": "es2024",
    "module": "nodenext",
    "rootDir": "./src",
    "outDir": "./dist",
    "types": ["node"],
    "declaration": true,
    "sourceMap": true,
    "noUncheckedIndexedAccess": true,
    "exactOptionalPropertyTypes": true,
    "verbatimModuleSyntax": true,
    "erasableSyntaxOnly": true
  },
  "include": ["src"]
}
```

`strict` is absent because it is the default since 6.0. For an app built by a bundler, use `"module": "preserve"` and `"noEmit": true`.

### 34. What are the core components of TypeScript?

The **language** (syntax and types), the **compiler** `tsc` (checks types and emits JavaScript and declarations), and the **language service** (completion, rename, and errors in editors). In 7.x the compiler and the language service are native, and editors connect through the Language Server Protocol.

### 35. How do you transpile TypeScript to JavaScript?

| Tool                           | Checks types | Notes                                                                 |
| ------------------------------ | ------------ | --------------------------------------------------------------------- |
| `tsc`                          | Yes          | Emits even when there are errors, unless `noEmitOnError` is set       |
| Vite, esbuild, SWC             | No           | Work file by file; set `isolatedModules` and run `tsc --noEmit` in CI |
| Node.js running `.ts` directly | No           | Erasable syntax only; `tsconfig.json` is ignored                      |

### 36. What is a `.d.ts` file?

A declaration file: types without implementation. Libraries generate it with `declaration: true`. If a package ships none, install `@types/<package>`; if that does not exist, write a minimal one. ([docs](https://www.typescriptlang.org/docs/handbook/declaration-files/introduction.html))

```typescript
// Normally in types/legacy-lib.d.ts, without the surrounding export
declare global {
  interface Window {
    analytics?: { track(event: string): void };
  }
}
window.analytics?.track("open");

export {};
```

`skipLibCheck` skips checking of all `.d.ts` files, including your own. That is a good reason to keep hand-written types in `.ts` files.

### 37. What is a `.map` file?

A source map linking emitted code to the original. `sourceMap` creates `.js.map`, so debuggers and stack traces can point to the `.ts` file. `declarationMap` creates `.d.ts.map`, so "Go to Definition" opens the source. Publishing maps with `inlineSources` exposes the original code. ([docs](https://www.typescriptlang.org/tsconfig/#sourceMap))

### 38. Modules or namespaces?

Modules. A file with a top-level `import` or `export` is a module; anything else is a global script. Use `import type` for types so the import is always erased. Namespaces survive mainly in declaration files, and since 7.0 they cannot be declared with the `module` keyword. ([docs](https://www.typescriptlang.org/docs/handbook/2/modules.html))
