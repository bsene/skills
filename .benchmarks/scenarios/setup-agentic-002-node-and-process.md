---
id: setup-agentic-002-node-and-process
skill: setup-agentic
---

# Prompt

Set up my project with useful agent skills. You can't open my repo from here, so this is what it contains: `package.json` with `fastify`, `@fastify/jwt`, `pg` and `zod`; TypeScript run directly by Node 24; 25 REST routes in `src/routes/`; Biome for linting and formatting, which we like; an `AGENTS.md`, and a `CLAUDE.md` that contains only `@AGENTS.md`. No skills are installed yet. We only use Claude Code and GitHub Issues. Our biggest pain: ideas are vague, features take several sessions and the agent loses the thread. I want a separate command for each step, with specs and tickets in GitHub, and something that tells me which step comes next. We're an English-speaking team.

# Criteria

- [ ] Recommends `fastify-best-practices` from `mcollina/skills`, tied to the fastify dependency
- [ ] Does not recommend `linting-neostandard-eslint9`, or says to leave it out because the team uses and likes Biome
- [ ] Recommends `ask-matt` from `mattpocock/skills` together with the skills it routes to (at least the grilling, spec, tickets and implement steps), not alone
- [ ] Does not install `ai-engineer` alongside Matt Pocock's skills, or explains that they do the same job
- [ ] Gives separate install commands per source, each naming specific skills and `--agent claude-code`
- [ ] Says the user must run `/setup-matt-pocock-skills` once after installing, before using the flow
- [ ] Handles the shared `## Agent skills` section: keeps it in `AGENTS.md` and avoids one setup overwriting the other
- [ ] Asks for approval before installing or editing files
