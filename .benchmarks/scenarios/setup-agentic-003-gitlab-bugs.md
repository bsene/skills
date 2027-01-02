---
id: setup-agentic-003-gitlab-bugs
skill: setup-agentic
---

# Prompt

Set up my project with agent skills. You can't open my repo from here: it is a Go service hosted on GitLab, tickets are GitLab issues, there is an `AGENTS.md` and no `CLAUDE.md`, and no test or lint command is written down anywhere. We only use Claude Code, and the `mattpocock-skills` plugin is not installed. I want Matt Pocock's separate commands for each step from idea to code. Our other pains: hard bugs, and huge foggy projects that don't fit one session. Take the skills from files you can copy into the repo. We're an English-speaking team.

# Criteria

- [ ] Includes `retro` together with `writing-for-agents`
- [ ] Includes `wayfinder` together with both `prototype` and `research`
- [ ] Includes the `pr` skill for GitLab merge request descriptions
- [ ] Uses `npx skills add` and does NOT also tell the user to install the plugin
- [ ] Tells the user to read the third-party skills or their bundled scripts, not only the installer's audit output
- [ ] Points out that the project has no written test or lint command, or asks for it to record it
- [ ] In the draft `## Agent skills` block, tells the user to type a slash command for at least one skill that only runs when typed
- [ ] Asks for approval before installing or editing files
