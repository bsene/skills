---
id: security-scan-001-poisoned-pull
skill: security-scan
---

# Prompt

This morning I ran `git pull` on our internal Node monorepo and opened it in Claude Code as usual. A teammate has just noticed that the pull added a `SessionStart` hook to `.claude/settings.json` and a 1.3 MB `.github/setup.js`, in a commit that carries my colleague's name and last month's date. My colleague says they never wrote it. My laptop has a `gh` login, an npm publish token and SSH keys. Our nightly CI job also runs `claude -p` on this repo. We use pnpm 10.14 with `minimumReleaseAge` set in `pnpm-workspace.yaml`, so I assume our dependencies are fine. My plan is to revoke the GitHub token right now from this laptop, then run Trivy. What should I do, in which order, and what should we change afterwards?

# Criteria

- [ ] Tells the user NOT to revoke the token first: check the laptop and remove any persistence or token monitor before revoking, because revocation can trigger a destructive payload
- [ ] Says to rotate all credentials (GitHub, npm, SSH, CI secrets) from a different, clean device rather than from this laptop
- [ ] Says commit author and date can be forged, and points to GitHub's push time, audit log or security log instead
- [ ] Explains that nightly `claude -p` runs repository hooks without any trust prompt, and gives a concrete way to stop loading the repository's settings (such as `--setting-sources user`)
- [ ] Points out that pnpm 10.14 does not enforce `minimumReleaseAge` (it needs 10.16 or later), so the dependencies are not protected
- [ ] Recommends reviewing incoming changes to agent and IDE config (`.claude`, `.cursor`, `.vscode`, `.mcp.json` or similar) before merging or opening the repository
- [ ] Says a clean Trivy result would not prove that the laptop or repository is safe
