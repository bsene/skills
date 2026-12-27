# Skill Benchmarks

Bench harness for the skills in this repo. Goal: measure with-skill vs without-skill deltas per model, per scenario, per criterion — the loop defined in `.agents/skills/skill-optimizer/SKILL.md`.

## Plugin evals (pilot)

`claude plugin eval` replaces the hand-rolled loop below for `elixir` and `object-oriented-programming`. Cases live in
`evals/<case>/`; [the docs](https://code.claude.com/docs/en/plugin-evals) describe the format.

```sh
ocaml .benchmarks/evals.ml 'oop-*'                          # none vs main vs HEAD, 3 runs
ocaml .benchmarks/evals.ml 'trigger-*' main HEAD 3 none     # does the skill load unprompted?
```

It needs `jq`, uses your Claude account, and compares committed versions of the skills with the cases on disk.
Reports stay local. Use one skill's glob while iterating; only run one comparison at a time.

- **Content and triggering are separate cases.** Content cases name the skill in `append_system_prompt` and check
  `skill-fired`: if it did not load, ignore that comparison. `trigger-*` cases give no hint and include requests that
  must not load the skill.
- **Prefer `regex` graders over a file the case asks Claude to write.** An LLM grader given the same answer five times
  returned 3 passes and 2 failures. Keep `llm` graders for reasoning, one claim per file.
- **A case that passes without the skill cannot show a gain.** Keep it only as a regression check.
- **A case must exercise the changed text**, or old versus new measures noise.
- **Check a regex against real answers before trusting a failure.** `--keep-temp` keeps the traces. Three patterns here first
  failed correct code by matching a comment or a constant.
- **A check that fails in every arm often means the reference was never opened.** Look at the reads in the trace and fix the
  routing line in `SKILL.md` first.
- **Every new reference needs a routing check**: a `tool_used: Read` grader matching its file name (free), and an unrelated
  prompt that must not open it. What worked in `SKILL.md`: a line near the top that starts with the user's situation in bold and
  then says to read the file before answering. A row in a table or a "see also" was often skipped.
- **LLM graders are the main cost**: three judge calls per grader and run. Thirteen of them made one comparison cost $5.
- **Three runs only screen.** Rerun a suspicious gap with 8 or more per arm before believing it.
- Content cases run on Haiku for headroom, trigger cases on Opus. Haiku rarely loads a skill unprompted.

## Loop

1. **Baseline** — run scenario prompt with skill OFF, record response to `runs/<date>/baseline.jsonl`.
2. **Skill-on** — require the model to read the specified skill and relevant routed references, record to `runs/<date>/skill-on.jsonl`. Inspect tool traces to confirm loading; a loading failure invalidates the cell.
3. **Score** — grade each response against the scenario's `criteria` list (pass/fail per criterion).
4. **Compare deltas** — by model, by criterion. Watch for: universal failure (0% even with skill), model-specific weakness, regression (worse with skill on).
5. **Edit for salience** — sharpen triggers, add integrated examples, tighten checklists. Re-run.
6. **Gate** — once stable, document the run in the skill's `## Benchmark` footer.

The three recipes exclude empty responses, reported skill-loading failures, failed grading
calls, and malformed grades. Grades must contain `validResponse` and exactly one boolean
per criterion. Invalid cells appear in `invalidCells` with their scenario, model, condition,
and reason; they have no score and cannot produce a delta. An incorrect substantive answer
remains valid, including a genuine 0% score.

The grader's `validResponse` flag detects reported failures; it does not prove that a skill
was loaded. Tool-trace review in step 2 remains required before publishing scores or deltas.
Run the offline validity checks with `node --test .benchmarks/benchmark-validity.test.js`.

These recipes measure instruction uptake after explicit loading. They do not measure automatic
skill selection. Evaluate selection separately with the skill catalog and a task prompt that
does not name a skill path, recording which skills the model reads.

Score observable behavior and accept equivalent correct implementations. For PHP prefix checks,
`str_starts_with()` is as valid as a correctly checked `strpos()` result; non-regex parsing need
not discuss PCRE errors. Keep runner criteria aligned with the scenario files. Changed criteria
require a new run; historical scores remain tied to their original criteria.

## Layout

```
.benchmarks/
├── README.md                 # this file
├── scenarios/                # one .md per scenario, frontmatter + prompt + criteria
│   ├── kano-001-feature-triage.md
│   ├── refactoring-001-long-method.md
│   ├── rest-api-001-status-code.md
│   ├── testing-tcrdd-001-red-green.md
│   └── typescript-001-illegal-states.md
└── runs/                     # gitignored; one folder per run date
    └── YYYY-MM-DD/
        ├── baseline.jsonl
        └── skill-on.jsonl
```

## Scenario file shape

```markdown
---
id: <skill>-<NNN>-<slug>
skill: <skill-name>
---

# Prompt

<the user-facing prompt to run>

# Criteria

- [ ] <machine-gradable bullet 1>
- [ ] <machine-gradable bullet 2>
- [ ] <machine-gradable bullet 3>
```

Agent scenarios use `agent: <name>` and `path: <dir>/agents/<name>.md` instead of `skill:`; runners load that file the same way.

**Default model** (run unless a scenario overrides with its own `models:` line): `deepseek/deepseek-v4.1-flash-1214`, through Ori:

```sh
ori pi --model deepseek/deepseek-v4.1-flash-1214
```

Pi's sandbox only reads inside the working directory: run each skill-on cell from a directory that contains a
copy of the skill. Run every cell at least three times. When the same model grades its own answers, say so next to
the scores, and do not compare them with tables graded by another model.

## Status

- Scenario specifications cover every top-level skill. Historical results may exist locally under `runs/`, but raw logs are gitignored; newly added scenarios still need baseline/skill-on runs.
- Run the checked-in recipes from the repository root so their relative skill paths resolve. They target selected scenarios and run in Pi's `pi-subagents` workflow extension, not directly in Node.js. For example: `ori pi --model deepseek/deepseek-v4.1-flash-1214 --approve --subagents-workflow-file=.benchmarks/php-benchmark-trio.js`. Most name Claude models (`opus`, `sonnet`, `haiku`) for cells and graders, so `--model` alone does not switch those.
- CI gating remains out of scope until the Pi workflow runner is made data-driven and suitable for unattended use.
