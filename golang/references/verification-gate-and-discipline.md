# Verification Gate & Discipline (from Go katas)

Converged practice across several disciplined Go kata repos. These are the non-negotiables
that keep a Go codebase green and honest.

## The Verification Gate

[golangci-lint](https://github.com/golangci/golangci-lint) (v2) is the standard linter. Its default
set already includes `govet` and `staticcheck`, plus `errcheck`, `ineffassign` and `unused`, so do
not run `go vet` or `staticcheck` separately.

Run the full gate, not just `go test`, before a task is done:

```bash
go test -race ./... && golangci-lint run && golangci-lint fmt --diff
```

`fmt --diff` exits non-zero on unformatted files; `golangci-lint fmt` fixes them.

- **Config:** none needed to start. If the repo has a `.golangci.yml`, follow it. A new one must
  begin with `version: "2"`; check it with `golangci-lint config verify`. Enable extra linters one
  at a time, for a reason; `linters.default: all` breaks builds when a new linter ships.
- **Install:** use a [binary release](https://golangci-lint.run/docs/welcome/install/local/), and pin
  the version in CI. The maintainers advise against `go install` and `go tool`.
- **False positives:** suppress on the line, naming the linter and the reason:
  `//nolint:errcheck // best-effort cleanup`. Never use a bare `//nolint`.

## Table-Driven Tests Only

- Tests are **table-driven**; "no standalone assertion functions past the first row."
- Introduce a test-case helper only once more than one case needs the same assertion — rule of
  three applies to test helpers too.
- No `t.Fatal`/bare panic inside test loops where a table row can be marked independently.
- Re-run with `-race` on reruns; race is part of green, not an afterthought.

## No Third-Party Deps By Default

Prefer the stdlib (`math`, `sort`, `fmt`, `testing`) in katas and small tools. If a
dependency is genuinely needed: **pause and ask first** — never silently add one.

## Don't Pre-DRY

"Do not pre-DRY or extract yet unless you are at the third duplication of identical logic."
Extract on the third repetition, not earlier; a diff that contains only what a test drove is
the reviewable unit. Verify the diff contains nothing beyond that.

## Money & Domain: Explicit Types

Prefer explicit types over raw floats for money-related values — raw `float64` for currency
invites rounding bugs. Wrap and use sentinel/typed errors (`errors.Is`/`errors.As`) rather
than string comparison.
