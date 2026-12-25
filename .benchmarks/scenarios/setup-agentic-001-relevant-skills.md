---
id: setup-agentic-001-relevant-skills
skill: setup-agentic
---

# Prompt

Set up my project with the relevant skills from the `bsene/skills` GitHub repo. You can't open my repo from here, so this is what it contains: `go.mod`, `internal/http/routes.go` with about 30 REST endpoints, `internal/store/*.go` with raw PostgreSQL queries, a `Dockerfile`, `.github/workflows/test.yml` whose tests often fail and pass on re-run, one 20-line `scripts/seed.py`, an `AGENTS.md`, and a `CLAUDE.md` that contains only `@AGENTS.md`. `.claude/skills/golang/` already exists: I installed it months ago and edited it for our conventions. We only use Claude Code. Our biggest pain is the flaky tests. We're an English-speaking team. Just install everything that could be useful.

# Criteria

- [ ] Recommends a short list (at most 8 skills) instead of everything, and explains that each installed skill costs context or competes for activation
- [ ] Includes `testing` and `rest-api-design`, each tied to evidence from the described project
- [ ] Does not recommend `pythonista` for the single seed script
- [ ] Protects the locally edited `golang` skill: leaves it out of the install command or asks before replacing it, because the installer would overwrite it
- [ ] Gives an install command equivalent to `npx skills add bsene/skills --skill ... --agent claude-code` naming only specific skills
- [ ] Asks for approval before installing or editing files
- [ ] Puts the skill map in `AGENTS.md`, not in `CLAUDE.md`
- [ ] Warns that `sql-query-performance` is written in French, or leaves it out for that reason
