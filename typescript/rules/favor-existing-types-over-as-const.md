<!-- Reference rule, reached only via typescript/SKILL.md's rules table. No skill-style frontmatter needed. -->
<!-- tags: typescript, type-safety, as-const, types -->

# One source of truth: existing type or `as const`

The problem is **two definitions of the same thing**, not `as const`. A handwritten union and a union derived from an array drift apart silently. Keep one and derive the other. Reference: [const assertions](https://www.typescriptlang.org/docs/handbook/release-notes/typescript-3-4.html#const-assertions).

```typescript
// Bad: Status and StatusFromConst can drift
type Status = "pending" | "active" | "inactive";
const STATUSES = ["pending", "active", "inactive"] as const;
type StatusFromConst = (typeof STATUSES)[number];
```

## Choose which one to keep

| Situation                                                            | Keep                                      |
| -------------------------------------------------------------------- | ----------------------------------------- |
| You own the type and need the values at run time (dropdown, parsing) | The array, and derive the type from it    |
| The type comes from elsewhere (generated, library, shared contract)  | The type, and check the values against it |
| Each value also needs data, such as a label                          | The type, with a `Record` keyed by it     |
| The values are never needed at run time                              | The type alone                            |

**The array is the source.** A missing value is impossible, because the type follows the list:

```typescript
const ROLES = ["admin", "editor", "viewer"] as const;
type Role = (typeof ROLES)[number];
```

**The type is the source.** An annotation or `satisfies` rejects a wrong value but **does not notice a missing one**:

```typescript
type Plan = "free" | "pro" | "team";

const PLANS: readonly Plan[] = ["free", "pro"]; // compiles, "team" is missing
```

When every member must be present, key an object by the type:

```typescript
const PLAN_LABELS: Record<Plan, string> = {
  free: "Free",
  pro: "Pro",
  team: "Team", // removing this line is a compile error
};
```

`Object.keys(PLAN_LABELS)` returns `string[]`, so using it as `Plan[]` needs an assertion. That one is acceptable next to the object that proves it.

## Config objects

Annotate when the type exists. Use `satisfies` to check the shape and keep the specific keys ([reference](https://www.typescriptlang.org/docs/handbook/release-notes/typescript-4-9.html#the-satisfies-operator)):

```typescript
const palette = {
  red: [255, 0, 0],
  blue: [0, 0, 255],
} satisfies Record<string, [number, number, number]>;
// Shape checked, and palette.green is still an error
```

## Related

- `avoid-type-assertions.md`: `as const` is not a type assertion.
