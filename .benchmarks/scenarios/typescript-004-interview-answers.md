---
id: typescript-004-interview-answers
skill: typescript
---

# Prompt

I have a TypeScript interview tomorrow (it is December 2026) and my notes come from a 2023 video. Check these notes and correct whatever is wrong or outdated, with a short example where it helps: (1) "TypeScript must always be transpiled before it can run." (2) "Thanks to types, we no longer need runtime checks on our data." (3) "`interface extends` and `&` behave the same." (4) "`Omit` works on any type, including unions." (5) "Remember to turn on `strict`, it is off by default." Also, they will probably ask what is new in TypeScript since then and how I would upgrade a 5.x project. What should I say?

# Criteria

- [ ] Says Node.js can run `.ts` files directly by stripping types, only for erasable syntax (for example not `enum` or parameter properties), and without type checking
- [ ] Says types are erased at runtime, so external data (HTTP, `JSON.parse`, storage) still needs validation
- [ ] Says a conflicting property is an error with `interface extends`, while `&` can reduce it to `never`
- [ ] Says `Omit` does not distribute over unions, so member-specific properties are lost
- [ ] Says `strict` is on by default since TypeScript 6.0
- [ ] Says TypeScript 7 is the compiler ported to Go, roughly 10 times faster, and presents it as already released
- [ ] Recommends upgrading through 6.0 first and fixing its deprecations, and names at least one changed default to set explicitly (`types` or `rootDir`)
