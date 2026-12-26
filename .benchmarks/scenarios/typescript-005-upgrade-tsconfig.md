---
id: typescript-005-upgrade-tsconfig
skill: typescript
---

# Prompt

We are on TypeScript 5.9 and want to move our Node.js service straight to the latest TypeScript 7. Our lint setup uses a plugin that imports the `typescript` compiler API. Here is our tsconfig.json. What will break, what should the file look like, and in what order do we upgrade?

```json
{
  "compilerOptions": {
    "target": "es2022",
    "module": "commonjs",
    "moduleResolution": "node",
    "baseUrl": "./src",
    "paths": { "@app/*": ["app/*"] },
    "esModuleInterop": false,
    "outDir": "./dist"
  },
  "include": ["src"]
}
```

# Criteria

- [ ] Says `moduleResolution: node` (node10) is removed in TypeScript 7 and replaces it with `nodenext` (or `bundler`)
- [ ] Says `baseUrl` is removed and rewrites `paths` relative to the tsconfig, e.g. `"@app/*": ["./src/app/*"]`
- [ ] Says `esModuleInterop: false` is no longer allowed
- [ ] Sets `types` explicitly (e.g. `["node"]`) because it now defaults to an empty list
- [ ] Sets `rootDir` to `./src` because it is no longer inferred, which would change the `dist` layout
- [ ] Recommends going through 6.0 first and fixing its deprecations before moving to 7
- [ ] Says the old compiler API is not available in 7 and keeps the 6.0 API beside it for the lint plugin (e.g. `@typescript/typescript6`)
