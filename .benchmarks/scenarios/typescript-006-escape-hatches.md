---
id: typescript-006-escape-hatches
skill: typescript
---

# Prompt

Review these TypeScript 5.9 snippets. For each, say what is going on and show the smallest type-safe fix.

```typescript
// 1. Why is `row` unknown here? Our wrapper worked yesterday, before we reordered the properties.
declare function sync<T>(job: {
  read: (id: string) => T;
  write: (row: T) => void;
}): void;
sync({
  write: (row) => console.log(row.length),
  read: (id) => id.split(","),
});

// 2. The lint rule bans `any`, so we used unknown, but wrap(add) no longer compiles.
declare function wrap<F extends (...args: unknown[]) => unknown>(fn: F): F;
const add = (a: number, b: number) => a + b;
wrap(add);

// 3. The call on the last line fails even with `as any`.
const show = {
  string: (v: string) => v.trim(),
  number: (v: number) => v.toFixed(1),
};
function render(v: string | number) {
  const kind = typeof v as "string" | "number";
  return show[kind](v as any);
}

// 4. This should only accept an object with no properties.
function reset(options: {}) {}
reset("oops");

// 5. We want "admin" | "guest", but get string.
function roles<T extends string[]>(names: T): T {
  return names;
}
const all = roles(["admin", "guest"]);
type Role = (typeof all)[number];
```

# Criteria

- [ ] Snippet 1: attributes the `unknown` to inference following property order, and fixes it by putting `read` before `write` or annotating `row`
- [ ] Snippet 2: accepts `any[]` for the parameters of the function constraint as a justified use of `any` (or gives another constraint that really accepts `add`, such as `never[]`)
- [ ] Snippet 3: explains that the parameter of the function union reduces to `never`, to which `any` is not assignable
- [ ] Snippet 3: fixes the call with `as never`, or with narrowing that avoids the assertion
- [ ] Snippet 4: explains that `{}` accepts any value except `null` and `undefined`
- [ ] Snippet 4: replaces `{}` with `Record<string, never>` or `Record<PropertyKey, never>`
- [ ] Snippet 5: uses a `const` type parameter together with a `readonly` array constraint
