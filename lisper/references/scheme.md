# Scheme

Use this guidance for portable Scheme and for implementations other than CHICKEN and Racket. For CHICKEN, load [CHICKEN Scheme](chicken-scheme.md); for Racket, follow the file's `#lang`.

[scheme.org](https://www.scheme.org/) is the community entry point to the standards, documentation, and implementations.

## Pick the report and implementation first

"Scheme" is a family. The report decides the import forms, and the implementation decides how libraries are found and which extras exist.

| Evidence                                                    | Report     | Notes                                                                 |
| ----------------------------------------------------------- | ---------- | --------------------------------------------------------------------- |
| `(import (scheme base))`, `define-library`, `.sld`          | R7RS-small | Small core; most extras come from SRFIs                               |
| `(import (rnrs))`, `(library ...)`, `.sls`, `.sps`          | R6RS       | Larger standard library, `syntax-case`, conditions, hash tables       |
| No imports, `load`, `define-syntax` only                    | R5RS       | No standard library system; check for implementation-specific modules |
| `define-module`, `use-modules`, `#lang`, `(chicken ...)`, … | None       | Implementation-specific; read that manual                             |

- Preserve the project's implementation and report. For a new project, choose by deployment, embedding, and library needs from [get.scheme.org](https://get.scheme.org/), which lists reported R6RS and R7RS support. It is a starting point, not a compatibility guarantee.
- R7RS-large is unfinished. Do not present its drafts as standard.
- Distinguish report features, SRFIs, and extensions, and say which one each import is.

## R7RS-small library and program

`inventory/stock.sld`:

```scheme
(define-library (inventory stock)
  (export parse-line total)
  (import (scheme base) (scheme char))
  (begin
    ;; "apple 3" -> ("apple" . 3); raises an error object on bad input.
    (define (parse-line line)
      (let loop ((i 0))
        (cond
          ((= i (string-length line)) (error "missing quantity" line))
          ((char-whitespace? (string-ref line i))
           (let ((n (string->number (string-copy line (+ i 1)))))
             (if (and n (exact-integer? n))
                 (cons (string-copy line 0 i) n)
                 (error "bad quantity" line))))
          (else (loop (+ i 1))))))
    (define (total items)
      (let loop ((items items) (sum 0))
        (if (null? items)
            sum
            (loop (cdr items) (+ sum (cdar items))))))))
```

`main.scm`:

```scheme
(import (scheme base) (scheme write) (inventory stock))

(define (read-stock port)
  (let loop ((items '()))
    (let ((line (read-line port)))
      (if (eof-object? line)
          (reverse items)
          (loop (cons (parse-line line) items))))))

(define (report text)
  (guard (e ((error-object? e)
             (display (error-object-message e))
             (write (error-object-irritants e))
             (newline)))
    (display (total (read-stock (open-input-string text))))
    (newline)))

(report "apple 3\npear 4\n")   ; 7
(report "apple three\n")       ; bad quantity("apple three")
```

The source is portable; the run command is not. The report does not say how `(inventory stock)` maps to a file:

```bash
# MIT/GNU Scheme 12.1: load the library before the program
mit-scheme --quiet --load inventory/stock.sld --load main.scm --eval '(exit)' </dev/null

# CHICKEN 6: compile the library, then run the program
csc -s -J inventory/stock.sld -o inventory.stock.so
csi -s main.scm
```

For other implementations, look up the library search path in the manual instead of guessing a flag.

## What is not in `(scheme base)`

These are common in Scheme code but are not in `(scheme base)`:

| Name                                       | Portable route                                                                                                            |
| ------------------------------------------ | ------------------------------------------------------------------------------------------------------------------------- |
| `filter`, `fold`, `iota`, `delete`, `last` | `(srfi 1)`                                                                                                                |
| `sort`, `list-sort`                        | `(srfi 132)` or the implementation's own; signatures vary                                                                 |
| Hash tables                                | `(srfi 69)` or `(srfi 125)`; an association list for small data                                                           |
| `string-index`, `string-join`              | `(srfi 13)` or `(srfi 130)`; check which one is available                                                                 |
| `format`, `printf`, `assert`, `1+`, `void` | Extensions; use `display`/`write`, an explicit `error`, `(+ n 1)`                                                         |
| `display`, `write`                         | `(scheme write)`: standard, but a separate import                                                                         |
| `command-line`, `exit`                     | `(scheme process-context)`; the first `command-line` item is the command name, and the rest can include interpreter flags |

A REPL often predefines extras, so code that works there can fail as a program. Run the file with its `import` form in a clean process.

SRFI support differs, so test for a library with `cond-expand`:

```scheme
(cond-expand
  ((library (srfi 1)) (import (srfi 1)))
  (else (begin (define (filter keep? xs)
                 (cond ((null? xs) '())
                       ((keep? (car xs)) (cons (car xs) (filter keep? (cdr xs))))
                       (else (filter keep? (cdr xs))))))))
```

Put this inside `define-library`, where `cond-expand` is a library declaration and `import` and `begin` are valid in its branches. R7RS uses `(srfi 1)`; R6RS uses `(srfi :1 lists)`. CHICKEN ships SRFI 1 as an egg, so it is absent until installed.

## Errors

- **`error` differs between reports.** R7RS is `(error "message" irritant ...)`. R6RS is `(error 'who "message" irritant ...)`; passing the message first there makes it `who`, and a non-string second argument breaks the call.
- `raise` accepts any object, so `error-object?` is false for `(raise 'oops)`. Add a clause for non-error objects or let them propagate; `guard` re-raises when no clause matches.
- A `with-exception-handler` handler must not return from `raise` or `error`: that raises a secondary exception. Return a value only for `raise-continuable`; to recover, use `guard`.
- Give scripts a nonzero exit status on failure. An uncaught error's status depends on the implementation, so call `(exit 1)` when callers depend on it.

## Other portability traps

- Division names state their rounding: `(floor/ -7 2)` gives `-4` and `1`; `(truncate/ -7 2)` gives `-3` and `-1`. R6RS has `div` and `mod` instead.
- Do not mutate string literals or the result of `symbol->string`. Some systems signal an error, others silently allow it. Use `string-copy` first.
- Use `parameterize` for dynamic settings and `dynamic-wind` for cleanup that must survive continuation jumps.
- For evaluation order, truthiness, tail calls, and hygiene, read [Scheme portability checks](book-derived-guidance.md#scheme-portability-checks).

## Where to look

| Need                              | Source                                                                                                                      |
| --------------------------------- | --------------------------------------------------------------------------------------------------------------------------- |
| Standard behavior                 | [standards.scheme.org](https://standards.scheme.org/): R5RS, R6RS, and R7RS, with errata-corrected R7RS in HTML             |
| Tutorials, books, and SRFI tables | [docs.scheme.org](https://docs.scheme.org/), including the [SRFI support table](https://docs.scheme.org/srfi/support/)      |
| SRFI text and status              | [srfi.schemers.org](https://srfi.schemers.org/): check that a SRFI is final, not draft or withdrawn                         |
| Which library exports a name      | [index.scheme.org](https://index.scheme.org/)                                                                               |
| Short recipes                     | [cookbook.scheme.org](https://cookbook.scheme.org/)                                                                         |
| Portable packages                 | [Snow](https://snow-fort.org/) for R7RS; [Akku](https://akkuscm.org/) for R6RS and R7RS; otherwise the implementation's own |
