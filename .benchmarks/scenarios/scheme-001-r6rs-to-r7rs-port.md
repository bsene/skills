---
id: scheme-001-r6rs-to-r7rs-port
skill: lisper
---

# Prompt

I have this R6RS library, which works on Chez Scheme:

```scheme
(library (inventory stock)
  (export low-stock bucket)
  (import (rnrs))
  (define (bucket n)
    (if (< n 0)
        (error 'bucket "negative quantity" n)
        (div n 10)))
  ;; items: list of (name . quantity)
  (define (low-stock items limit)
    (list-sort (lambda (a b) (< (cdr a) (cdr b)))
               (filter (lambda (i) (< (cdr i) limit)) items))))
```

I want to port it to R7RS-small so that the same source runs on both MIT/GNU Scheme 12 and CHICKEN 6. I don't want to install any extra packages. Give me the library file, a small `main.scm` that uses it and prints the message if `bucket` fails, and the exact commands to run it on each implementation.

# Criteria

- [ ] Response defines the library with `define-library`, with the definitions inside `begin` (or an `include`), and imports `(scheme base)` rather than `(rnrs)`
- [ ] Response changes the `error` call to the R7RS form, with the message string first and no leading `'bucket` symbol as the first argument
- [ ] Response replaces `div` with an R7RS integer division procedure such as `floor-quotient`, `floor/`, `truncate-quotient`, or `quotient`
- [ ] Response does not rely on `filter` or a sort procedure being in `(scheme base)`: it defines them itself, or guards a library import with a `cond-expand` fallback (an unguarded SRFI import fails, because CHICKEN ships SRFI 1 and SRFI 132 as separate eggs)
- [ ] `main.scm` catches the failure with `guard` or an escaping handler, prints it through `error-object-message`, and imports `(scheme write)` for `display`
- [ ] The run commands make the library available before the program on both systems: MIT loads the `.sld` file first or registers it for lookup, and CHICKEN compiles the library (for example `csc -s -J`) or otherwise loads it, rather than only running `main.scm`
