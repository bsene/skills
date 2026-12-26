# Format reference

Condensed from [SPEC.md](https://github.com/portable-markdown/spec/blob/main/SPEC.md) (0.1) and
[LAYOUT.md](https://github.com/portable-markdown/spec/blob/main/LAYOUT.md) (proposed for 0.2).

## Meta

One `key: value` per line. `title`, `date`, `lang` and `subject` appear at most once; `author`
and `keyword` repeat, one value each. Dates are `YYYY-MM-DD`, with an optional time that needs
a zone. Custom keys are allowed.

## Body

[CommonMark 0.31.2](https://spec.commonmark.org/0.31.2/) plus tables, `~~struck~~` text and task
list boxes, with these additions:

| Need                 | Syntax                                        |
| -------------------- | --------------------------------------------- |
| Attributes           | `## Results {#results .wide lang=en}`         |
| Container directive  | `::: note` … `:::`                            |
| Leaf directive       | `:: page-break`                               |
| Inline directive     | `:mark[unaudited]`, `:span[liberté]{lang=fr}` |
| Page number of an id | `:page{of=results}`                           |
| Embedded image       | `![Alt text](asset:logo)`                     |
| Literal marker line  | `\%PMD:end`                                   |

Directive names are open: a style rule with the same name gives them a look.

## Formulas

- On a `column` line, `is` applies to each row without its own formula. A bare name is a column
  in the same row.
- After a row, `{name=vat for=net is="…"}` applies to the columns in `for`. A bare name is a
  row in the same column. `for="net gross"` names two.
- `column@row` names one cell in either place.
- Operators: `+ - * /` and parentheses. Functions: `sum(above)`, `count(above)`, `min(above)`,
  `max(above)`, `abs(x)`, `round(x, n)`. The `above` forms work in row formulas only.
- Arithmetic is exact, then rounded once to the column's `decimals`, halves away from zero.
- An empty input or a division by zero gives no value, and the cell must then be empty.
- No conditions, no reference to the previous row, no tolerance.

## Joined cells

Only inside a `table` directive: `<` joins the cell to its left, `^` the cell above.

```text
::: table {header-columns=1}
| Region | 2025 | <   |
| ^      | Net  | VAT |
|:--|--:|--:|
| North  | 120  | 26  |
:::
```

## Forms

Fields go in the body and answers in the form section, which comes after the assets and layout.

```text
%PMD-0.1
%PMD:meta
title: Sign up
%PMD:body
Name: :field{name=full-name}

:check{name=terms} I accept the terms.

Size: :choice{name=size value=s} small :choice{name=size value=l} large
%PMD:form
full-name: Ada Lovelace
terms: yes
size: l
%PMD:end
```

A check is `yes` or `no`. A choice holds the `value` picked. Text is a single line.

## Comments

```text
%PMD:comments
::: comment {#c1 at=3 quote="every region" by="Sam Lee" date=2026-10-06}
Is this before or after returns?
:::

::: comment {re=c1 by="Jane Doe"}
After returns.
:::
```

`by` is required. `at` is the line a block starts on, counted from 1 after `%PMD:body`, so
editing the body can break it. A reply has `re`, and neither `at` nor `quote`.

## Assets

`%PMD:asset <id> <media-type> <encoding>`, then the content. Use `utf8` for text such as SVG and
`base64` for binaries, which grow by a third.

## Style

A closed subset of CSS. An unknown property, selector or value is an error (`bad-style`).

```css
@font-face {
  font-family: "Noto Serif";
  src: url(asset:serif-regular);
  font-weight: 400;
  font-style: normal;
}
@page {
  size: A4;
  margin: 25mm;
  @bottom-center {
    content: counter(page) " / " counter(pages);
  }
}
body {
  font-family: "Noto Serif";
}
table {
  number-decimal: ",";
  number-group: ".";
}
```

- Embed the regular face, plus bold and italic where used. Headings and `th` are bold by default,
  and faces are never synthesised. Fonts are static TTF or OTF.
- Selectors: type, class, id, compound, descendant. No pseudo-classes, no `!important`.
- No floats, positioned boxes or `display`. Use `margin-inline-start`, not `margin-left`.
- Colours are `#rgb` or `#rrggbb` only.
- Check a font's licence before embedding it, and keep its notice in a CSS comment.
