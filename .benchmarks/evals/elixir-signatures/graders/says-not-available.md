---
type: llm
---

PASS if the answer tells the user that Elixir 1.20 has no type signature syntax for the compiler to check yet (it infers types), and that `@spec` is not checked by the compiler.
FAIL if it claims the 1.20 compiler checks callers against `@spec` or against signatures, or does not address this.
