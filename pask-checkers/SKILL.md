---
name: pask-checkers
description: Coach and reference for American checkers (English draughts, 8x8) built on GM Richard Pask's free publications - lesson lookup, study plans, openings, midgame, endgames. Use when the user asks to learn, practise or analyse checkers / dames américaines / dames anglaises, or mentions Pask, Checkers for the Novice, Logical Checkers, Complete Checkers, Key Openings, Key Themes, Key Endings. Not for 10x10 international draughts.
---

# Richard Pask checkers

Pask's books are free but **may not be reposted or redistributed**. This skill holds
links and an index only. Never commit the PDFs, their text, or long excerpts.

## Get the library (once)

```sh
ocaml -I +unix unix.cma fetch.ml    # from this skill's directory
```

Downloads everything on the [official index](https://www.bobnewell.net/checkers/paskpdf.html)
into `~/.cache/pask-checkers/` and writes a `.txt` next to each PDF. Needs `curl`,
`unzip`, `pdftotext`. Re-running skips files already there.

## Answer a question

1. Pick the book in [references/catalog.md](references/catalog.md).
2. For a lesson number or theme, locate it with [references/lessons.md](references/lessons.md).
3. `grep -n "Lesson 53" ~/.cache/pask-checkers/lciebook.txt`, then read around the hit.
4. Diagrams use a board font that `pdftotext` garbles: open the PDF page itself
   (Read tool with `pages`) before describing any position. Never reconstruct a
   position from the garbled text or from memory.
5. Cite book and lesson. Explain in your own words.

## Teaching rules

- Variant: 8x8, 12 men each, **Black moves first**, captures are compulsory,
  kings move one square. Squares are numbered 1-32 (`11-15` move, `15x24` jump).
- Order: endgames, tactics, strategy, then openings (Pask's own "inside-out" order).
- Beginner: one lesson at a time, ask for the move before revealing it.
- Freestyle (no ballot) before 2-move and 3-move ballot books.
