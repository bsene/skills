# Repository Guidelines

Coding-agent skill library: each top-level directory is one skill (`SKILL.md` + optional `references/`).

## Landmines

- **Two skill locations.** Top-level dirs are skills authored here. `.agents/skills/` holds externally installed skills (tracked in `skills-lock.json`); `.pi/skills/` and `.claude/skills/` are symlinks into it. Edit the real dir under `.agents/skills/`, never through a symlink target elsewhere, and keep `skills-lock.json` hashes intact when syncing.
- `typescript` exists in both places; check which copy you are editing and keep them in sync.
- Commit hooks live in `.githooks/` but are not active until `git config core.hooksPath .githooks`. Enforce one-line Conventional Commits and no `Co-authored-by` even if the hook is off.
- **Public repo: nothing private gets pushed.** Only content already publicly available on the internet. No absolute home paths (`/Users/...`), real emails, tokens, local-only files (`.claude/settings.local.json`, `.env`, keys), client/prospect names, vault notes, scraped profiles, or personal sales/coaching material. Use placeholders (`your@email.com`, `<handle>`, relative paths). `.githooks/pre-commit` and `.githooks/pre-push` block these patterns plus every regex in `.git/info/private-terms` (local, never pushed); never bypass them with `--no-verify`, fix the commit instead.
- Update `README.md` whenever a skill is added, removed, or materially changed.

## Commands

- `git diff --check` — whitespace errors before committing.
- `sh .githooks/pre-push.test.sh` — run after changing `.githooks/pre-push`; add a sample for every false alarm.
- `npx prettier --check "**/*.md"` — Markdown formatting.
- `node --test .benchmarks/benchmark-validity.test.js` — offline benchmark validity; live recipes need Pi (see `.benchmarks/README.md`). Include benchmark results in PRs.
- After committing a skill branch: run the live benchmark for the changed skill (`.benchmarks/README.md`), then merge the branch directly into `main` locally.
- No unit-test suite: validate by checking links, frontmatter, and that every command/example in a skill actually works.

## Conventions

- Keep `SKILL.md` focused; push detail to `references/<descriptive-name>.md` and link it.
- Skill dir and frontmatter `name`: short, lowercase, hyphenated.
- Tooling and helper executables are **OCaml** (dune project under `.pi/`, e.g. `.pi/c2fetch`), never Python. Fetch/scrape tasks included.
- Commits: one focused skill/concern each, e.g. `feat(skills): add rescript skill`.
- While a YouTube transcript extraction runs (`/yt-transcripts`), post live progress every 15 minutes until it finishes: videos done/total, rate limits, errors.
- No secrets, editor config, or generated caches (`_build/`, `.DS_Store`).
