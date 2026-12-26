---
name: portable-markdown
description: >
  Write, validate, convert and review Portable Markdown (PMD, `.pmd`) files: one UTF-8 text file holding Markdown, CSS, embedded fonts and images, form values and a fixed page layout, with table formulas a checker verifies.

  TRIGGER when: user mentions Portable Markdown, PMD documents, a `.pmd` file starting with `%PMD-0.1`, pmd-rs, the `pmd` CLI (check, compile, record, recalc, fill, pdf, svg), `%PMD:` sections, self-checking invoices or tables, or a text-based alternative to PDF.
  DO NOT USE when: the question is about GitHub Markdown syntax (use `markdown`), the PMD static code analyzer for Java, or PDF work that does not involve `.pmd`.
---

# Portable Markdown (PMD)

A `.pmd` file carries its text, style, fonts, images and page layout. A program reads the
content without extraction, and a checker confirms the numbers and the pages.

**Draft format.** The container and body are 0.1; style and layout are proposed for 0.2.
Anything may change before 1.0, so check the
[spec](https://github.com/portable-markdown/spec) before relying on a detail, and do not
recommend PMD as the only copy of a contract or an archive. Send a PDF to readers with no
PMD viewer and keep the `.pmd` as the source.

## Workflow

1. **Start from Markdown** if there is any: `pmd compile notes.md notes.pmd`. It embeds the
   fonts and images. Hand-write a file only for what Markdown lacks: typed tables, formulas,
   forms, comments.
2. **Edit** the body, form or style as text. Never hand-edit `%PMD:layout`.
3. **Recalculate** if an input number changed: `pmd recalc doc.pmd doc.pmd`.
4. **Check**: `pmd check doc.pmd`. Fix every reported code; see
   [Validity and errors](references/validity.md).
5. **Record** the layout if the pages must be verifiable: `pmd record doc.pmd doc.pmd`.
6. **Export**: `pmd pdf doc.pmd doc.pdf`.

If the `pmd` binary is missing, say the file is unchecked. Do not claim it is valid from
reading it. Install and all commands: [CLI](references/cli.md).

## Smallest valid file

```text
%PMD-0.1
%PMD:meta
title: Hello
%PMD:body
# Hello

A single paragraph.
%PMD:end
```

LF line ends, no BOM, and a newline after `%PMD:end`. Sections must keep this order:
`meta`, `body`, `style`, `asset`…, `layout`, `form`, `comments`, `signature`, `end`.
Only `meta`, `body` and `end` are required.

This file passes `check` but has no font. Laying out pages needs a `style` section that sets
`font-family` and embeds every face used: there are no system or fallback fonts.

## What "self-checking" means

| Claim in the file                  | Confirmed by | Error when false |
| ---------------------------------- | ------------ | ---------------- |
| A cell equals its `is` formula     | `pmd check`  | `wrong-value`    |
| `%PMD:layout` matches the document | `pmd check`  | `stale-layout`   |

It proves the file is **consistent, not authentic**. Anyone can change a price, recalculate
and record again, and the file still passes. The signature section is reserved and not
interpreted in 0.1, so use an external signature when tampering matters.

## Checked table

```text
::: table {#lines header-columns=1}
:: column {name=item}
:: column {name=qty type=number}
:: column {name=price type=number decimals=2 unit=EUR}
:: column {name=net type=number decimals=2 unit=EUR is="qty * price"}

| Item | Qty | Unit price | Net |
|:--|--:|--:|--:|
| Paper, A4 | 12 | 4.50 | 54.00 |
| Toner | 20 | 61.90 | 1238.00 |
| Subtotal | | | 1292.00 | {name=subtotal for=net is="sum(above)"}
| VAT 22% | | | 284.24 | {name=vat for=net is="round(subtotal * 0.22, 2)"}
| Total | | | 1576.24 | {for=net is="subtotal + vat"}

Order lines, in euros.
:::
```

- Write plain numbers with exactly `decimals` digits: `1238.00`, never `1,238.00` or `1238`.
  Separators on the page are a style matter (`number-group`, `number-decimal`).
- Every cell holds its number. The formula is a claim about it, not a replacement for it.
- `sum(above)` stops at the nearest row above that has a formula, so a total cannot use it
  to add lines that sit above a subtotal. Name the rows instead.

Formula grammar, joined cells, forms, comments and style:
[Format reference](references/format.md).

## Traps when coming from GitHub Markdown

- Raw HTML is invalid, `<br>` and comments included. Write `\<` for a literal `<`.
- Images must be embedded and named `asset:<id>`. Remote and relative images are invalid.
- Links need a scheme (`https:`, `mailto:`) or an `#id` declared in the body. Heading ids are
  explicit, `## Results {#results}`; none are generated.
- Table rows need a pipe at both ends and exactly one cell per column.
- Code fences must be closed, and unused link definitions are errors.
- Footnotes, math and `> [!NOTE]` alerts have no syntax. Use a `::: note` directive.

`pmd compile` handles several of these when it converts; the list applies to files you write.

## Reviewing a received file

1. Run `pmd check`. Success on a file with a layout section says that the section is the
   layout of the document.
2. Read the **body**, never `%PMD:layout`, for what the document says. A stale or forged
   layout can show text that the body does not contain.
3. Treat `--as-recorded` output as unverified: it skips that comparison.
4. Check that the formulas are the right ones. A wrong rate with a matching result passes.

## Benchmark

Scenario: `.benchmarks/scenarios/portable-markdown-001-checked-invoice.md` · Run: 2026-12-26, mean of 3 runs, graded by the same model · Log: `.benchmarks/runs/2026-12-26-pmd-and-c4-merge/out/portable-markdown-001-checked-invoice.*`

| Model                    | Without            | With | Delta |
| ------------------------ | ------------------ | ---- | ----- |
| deepseek-v4.1-flash-1214 | 10% (2 valid runs) | 100% | +90%  |

> **PASS (run 2026-12-26)**. The real `pmd check` accepts all three files written with the skill and none written without it.
