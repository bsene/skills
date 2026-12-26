# tsconfig Defaults and Upgrades (TypeScript 6 and 7)

Checked against TypeScript 7.1.2 (December 2026). Sources: the [6.0](https://devblogs.microsoft.com/typescript/announcing-typescript-6-0/), [7.0](https://devblogs.microsoft.com/typescript/announcing-typescript-7-0/) and [7.1](https://devblogs.microsoft.com/typescript/announcing-typescript-7-1/) announcements, and the [TSConfig reference](https://www.typescriptlang.org/tsconfig/).

Run `npx tsc --version` before giving advice: a 5.x project has different defaults.

## Defaults since 6.0

| Option                         | Default                                               | Before         |
| ------------------------------ | ----------------------------------------------------- | -------------- |
| `strict`                       | `true`                                                | `false`        |
| `module`                       | `esnext`                                              | from `target`  |
| `target`                       | Latest stable ECMAScript year; it moves with upgrades | `es5`          |
| `types`                        | `[]`: list global packages, e.g. `["node", "jest"]`   | All `@types/*` |
| `rootDir`                      | The directory of `tsconfig.json`                      | Inferred       |
| `noUncheckedSideEffectImports` | `true`                                                | `false`        |

Two symptoms explain most upgrade failures:

- "Cannot find name 'process'" or "'describe'": add the package to `types`.
- Output lands in `dist/src/` instead of `dist/`: set `"rootDir": "./src"`.

## Removed in 7.0

Deprecated in 6.0, errors in 7.0. `"ignoreDeprecations": "6.0"` only works in 6.0.

| Removed                                         | Use                                                       |
| ----------------------------------------------- | --------------------------------------------------------- |
| `target: es5`, `downlevelIteration`             | `es2015` or later; another tool if ES5 is truly needed    |
| `moduleResolution: node`, `node10`, `classic`   | `nodenext`, or `bundler`                                  |
| `module: amd`, `umd`, `systemjs`, `none`        | `esnext` or `preserve` with a bundler                     |
| `baseUrl`                                       | `paths` relative to `tsconfig.json`: `"@/*": ["./src/*"]` |
| `outFile`                                       | A bundler                                                 |
| `esModuleInterop: false`, `alwaysStrict: false` | Delete the line; both are always on                       |
| `module Foo {}` for a namespace                 | `namespace Foo {}`. `declare module "pkg"` is still valid |
| `import x from "./x.json" assert { … }`         | `with { type: "json" }`                                   |
| `tsc file.ts` next to a `tsconfig.json`         | `tsc -p .`, or `tsc --ignoreConfig file.ts`               |

## Starting points

Node.js project compiled by `tsc`:

```json
{
  "compilerOptions": {
    "target": "es2024",
    "module": "nodenext",
    "rootDir": "./src",
    "outDir": "./dist",
    "types": ["node"],
    "noUncheckedIndexedAccess": true,
    "verbatimModuleSyntax": true
  },
  "include": ["src"]
}
```

App built by a bundler: `"module": "preserve"`, `"noEmit": true`, and `lib` with `dom`.

Node.js running `.ts` directly: follow the settings in the [Node.js docs](https://nodejs.org/api/typescript.html), including `erasableSyntaxOnly`. Node.js ignores `tsconfig.json` and checks no types, so keep `tsc` in CI.

## Upgrading from 5.x

1. Move to 6.0 and fix every deprecation. Do not leave `ignoreDeprecations` on.
2. Set `types` and `rootDir` explicitly.
3. Turn on `stableTypeOrdering` in 6.0 to see the ordering that 7.0 always uses.
4. Move to 7.x and compare the errors and the emitted `.d.ts` files.

Check tools before step 4. The compiler is now a Go program: 7.0 has no JavaScript API, and 7.1 ships a new, different one (`typescript/sync`, `typescript/async`). A tool written for the old API needs 6.0 beside 7:

```json
{
  "devDependencies": {
    "@typescript/native": "npm:typescript@^7.1.2",
    "typescript": "npm:@typescript/typescript6@^6.0.2"
  }
}
```

`npx tsc` is then 7.x and `npx tsc6` is 6.0. Vue, Svelte, Astro and MDX integrate through 7.1 content mappers, declared under `contentMappers` in `tsconfig.json`. Running them from the command line needs `--runExternalCode`, which executes package code: use it only with trusted packages.

## Behaviour changes in types

- **7.0:** template literal inference splits by Unicode code point, so `"😀a"` gives `"😀"` first, not half of it.
- **7.1:** inside a distributive conditional type, the distributed `T` is no longer related to other parameters constrained by the original `T`. Fix the "is only assignable to the non-distributed" error by dropping the constraint or adding a check.
- **7.1:** ambient modules can match import attributes: `declare module "*" with { type: "text" }`.

## Build speed

`--checkers` (default 4) and `--builders` multiply each other. Lower them on small CI machines, and pin `--checkers` if results differ between machines.
