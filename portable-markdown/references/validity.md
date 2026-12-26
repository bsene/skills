# Validity and errors

`pmd check` reports a code for each problem. The spec's
[invalid samples](https://github.com/portable-markdown/spec/tree/main/samples/invalid) show many of
them, one file per code.

| Code                                        | Fix                                                                     |
| ------------------------------------------- | ----------------------------------------------------------------------- |
| `wrong-value`                               | Find which number is wrong first. `pmd recalc` if it is the result      |
| `bad-formula`                               | Name existing number columns or rows; pair `is` with `for` on rows      |
| `bad-cell`                                  | Exact `decimals`, no separators, no `+`, no markup; dates as ISO        |
| `bad-table`                                 | Pipe at both ends, one cell per column, blank line after the table      |
| `bad-column`                                | One `column` line per column, known attributes, `decimals` 0 to 9       |
| `stale-layout`                              | Review the change, then `pmd record`                                    |
| `bad-layout`, `unsupported-layout`          | Never repair by hand: record again                                      |
| `raw-html`                                  | Use a directive or escape as `\<`                                       |
| `external-image`, `unknown-asset`           | Embed the image and refer to `asset:<id>`                               |
| `bad-base64`                                | Encode again with the standard padded alphabet                          |
| `relative-link`, `unknown-id`               | Use a full URL, or declare `{#id}` in the body                          |
| `duplicate-id`                              | Rename one; comment ids share the body's namespace                      |
| `unused-definition`, `duplicate-definition` | Remove the extra link definition                                        |
| `unclosed-fence`                            | Close the code block                                                    |
| `bad-meta`, `bad-attribute`                 | Real ISO date, valid language tag, no repeated single key               |
| `bad-field`, `bad-form`                     | Unique field names; entries match fields; checks are `yes` or `no`      |
| `bad-comment`                               | `by` present, `at` on a block's first line, `quote` exactly in its text |
| `bad-directive`                             | `:page{of=id}` takes no content                                         |
| `bad-style`                                 | Remove CSS outside the subset                                           |
| `no-font`, `missing-glyph`, `bad-font`      | Embed a static face with that weight, style and characters              |
| `too-deep`                                  | Nest at most 32 levels                                                  |

Do not run `recalc` just to silence `wrong-value`. It trusts the inputs, so a mistyped quantity
becomes a consistent but wrong total.
