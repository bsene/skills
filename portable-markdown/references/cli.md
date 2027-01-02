# The `pmd` CLI

The reference implementation is [pmd-rs](https://github.com/portable-markdown/pmd-rs) (Rust, MIT).

## Build

Needs Git and a Rust toolchain through rustup; the repository pins its version. Clone with the
submodule, which holds the spec and samples, and build a fixed commit rather than whatever `main`
holds today. To upgrade, read the diff from this commit first, then change the hash:

```sh
git clone --recurse-submodules https://github.com/portable-markdown/pmd-rs.git
cd pmd-rs
git checkout 764d51909deb469487920152757fa41a2289805b
git submodule update --init --recursive
cargo build --release --locked -p pmd-cli
./target/release/pmd check spec/samples/invoice.pmd
```

Building runs third-party code: get the user's agreement first.

## Commands

| Command                                 | Result                                                               |
| --------------------------------------- | -------------------------------------------------------------------- |
| `pmd check doc.pmd`                     | Validates, and compares the layout section if there is one           |
| `pmd json doc.pmd`                      | Prints the document structure as JSON                                |
| `pmd layout doc.pmd`                    | Prints the computed layout section                                   |
| `pmd record doc.pmd out.pmd`            | Writes the file with its layout recorded                             |
| `pmd recalc doc.pmd out.pmd`            | Rewrites every cell that a formula is about                          |
| `pmd fill form.pmd out.pmd email=a@b.c` | Sets form fields; `email=` empties one                               |
| `pmd compile notes.md out.pmd [style]`  | Converts Markdown; an optional style sheet replaces the built-in one |
| `pmd pdf doc.pmd out.pdf`               | Exports PDF                                                          |
| `pmd svg doc.pmd out-dir`               | Writes `page-001.svg`, `page-002.svg`… into the directory            |

- The output may be the input file. It is replaced only once the new one is whole.
- `recalc` and `fill` record the layout again if the file has a layout section, and write
  nothing if the result would be invalid.
- `pdf` and `svg` refuse a stale layout. Fix it with `pmd record`. `pmd pdf --as-recorded
doc.pmd out.pdf` paints the section without checking it.

Exit codes: `0` success, `1` invalid document, `2` bad usage or an unreadable or unwritable
file. In CI, `pmd check` is enough by itself. Problems go to stderr.

## What `compile` changes

- Front matter becomes meta entries. Without a `title`, the first level 1 heading is used.
- Images with a path are embedded; an image at a URL becomes a link.
- A link to another file keeps only its text.
- HTML is kept as literal text, except comments (dropped), `<br>` (a line break) and named
  `<a>` anchors (ids). Math is kept as text.
- The built-in fonts lack Chinese, Japanese and Korean. Pass a style sheet whose
  `url(<path>)` names a font that has them.

Each change is printed as a `(note)` with its line. Read the notes before delivering the file.
