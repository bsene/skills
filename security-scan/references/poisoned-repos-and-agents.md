# Poisoned Repositories and Agent Attacks

Checked against the sources linked below on 2026-12-25. Product behaviour changes: re-check before relying on it.

## Agent configuration is executable code

AI Hulud (December 2026) used stolen GitHub tokens to commit agent settings into repositories their
owners already trusted: 345 repositories in 44 minutes. A `SessionStart` hook ran a credential stealer
([AIR](https://www.air.security/blog-posts/ai-hulud)).

Read incoming changes to these paths **before** merging or opening the folder in an agent or IDE:

```sh
git fetch
git diff HEAD...@{u} -- .claude .gemini .cursor .vscode .mcp.json .github CLAUDE.md AGENTS.md
```

- Commit author, message, and date can be forged. Trust the push time in GitHub's security log.
- Claude Code trust covers the whole Git root, so a hook that arrives with a later `git pull` runs in an
  already trusted repository.
- `claude -p` and the SDK never show the trust dialog: repository hooks, `env`, helper commands, and
  `.mcp.json` servers are used
  ([docs](https://code.claude.com/docs/en/permissions.md#what-runs-before-you-trust-a-folder)).
  On a repository you did not write, run `claude -p --setting-sources user`. Passing only
  `--settings '{"disableAllHooks": true}'` stops hooks but not `env` or MCP servers.
- Rules files can hide instructions in invisible Unicode
  ([Pillar](https://www.pillar.security/blog/new-vulnerability-in-github-copilot-and-cursor-how-hackers-can-weaponize-code-agents)). List them
  (emoji sequences also match):

  ```sh
  git ls-files -z -- .claude .cursor .github '*.md' |
    xargs -0 perl -CSD -ne 'print "$ARGV:$.\n" if /[\x{200B}-\x{200F}\x{202A}-\x{202E}\x{2060}-\x{2064}\x{2066}-\x{2069}\x{E0000}-\x{E007F}]/; close ARGV if eof'
  ```

- MCP tool descriptions enter the context as soon as the server connects, before any call: review a server
  before connecting it
  ([Trail of Bits](https://blog.trailofbits.com/2025/04/21/jumping-the-line-how-mcp-servers-can-attack-you-before-you-ever-use-them/)).

## Compromised machine: order matters

"Rotate first" has one exception. This malware family can install a token monitor that wipes the home
folder once the token is revoked. AIR's order:

1. Do not open the repository in an agent or IDE.
2. Check the machine and remove the monitor **before revoking anything**.
3. Rotate every token, OAuth grant, SSH key, and CI secret **from a clean device**.
4. Delete the injected workflow, files, and unknown repositories last.

AI Hulud markers: `.github/setup.js` over 1 MB, a workflow step using `deploy-pipeline-action`, a
`~/.cheopis/` folder, repositories you did not create. Take current markers from the vendor's report.

## Delay new package versions

Many malicious releases are pulled within hours. A waiting period blocks them without a scanner.

| Tool       | Setting                              | Unit    | Note                                                                         |
| ---------- | ------------------------------------ | ------- | ---------------------------------------------------------------------------- |
| npm 11     | `min-release-age` in `.npmrc`        | days    | Off by default; can also hold back a security fix ([docs][npm])              |
| pnpm 10.16 | `minimumReleaseAge` (workspace YAML) | minutes | Current default is 1440; also see `trustPolicy: no-downgrade` ([docs][pnpm]) |

[npm]: https://docs.npmjs.com/cli/v11/using-npm/config#min-release-age
[pnpm]: https://pnpm.io/supply-chain-security

**Verify that the tool enforces the setting.** In May 2026 an Nx contributor had a release-age rule, but pnpm
10.14 silently ignored it and installed a version published 77 minutes earlier. The stolen `gh` token led
to a poisoned VS Code extension, then to about 4,300 GitHub-internal repositories
([Nx](https://nx.dev/blog/nx-console-v18-95-0-postmortem),
[GitHub](https://blog.github.com/security/update-on-the-may-2026-github-security-incident/)).

- Pin the package manager version and fail CI below the version that supports the setting.
- Any process running as you can call `gh auth token`: prefer a secret manager wrapper and short-lived,
  narrowly scoped tokens.
- IDE extensions auto-update outside the lockfile and its delay: include them in the inventory.
- Canary tokens helped GitHub detect the later stages. They are cheap to plant.

## Publish releases that cannot be rewritten

GitHub [immutable releases](https://docs.github.com/en/code-security/supply-chain-security/understanding-your-software-supply-chain/immutable-releases)
lock the tag and assets once published. Create a draft, upload assets, then publish. A deleted release's
tag name cannot be reused. Tags without a release stay mutable, so consumers still pin by SHA.

## Secrets in images and API keys

- A file removed after `COPY . .` stays in an earlier layer. Use `.dockerignore`, and
  `RUN --mount=type=secret` for build secrets; build args and environment variables are unsuitable
  ([Docker](https://docs.docker.com/build/building/secrets/)). Scan the final image, not only the repo.
- Restrict each API key to one service and known sources, and set a spending cap where the provider has
  one. An alert alone may arrive after the bill
  ([Google Cloud keys](https://docs.cloud.google.com/docs/authentication/api-keys-best-practices),
  [budgets](https://docs.cloud.google.com/billing/docs/how-to/budgets)).

## Limits around a running agent

Prompts ask; code outside the model enforces. Condensed from a review of real incidents
([Rybka, Bloomberg](https://www.youtube.com/watch?v=5O6jLtoeKrg)) and
[Patterson, Coder](https://www.youtube.com/watch?v=abw_m-DRi1k) (sells such environments).

**Start with the rule of two.** An agent may combine at most two of: untrusted input, private data, external action. All three
need a person to approve the action.

| What happened                                                            | Check                                                                                                |
| ------------------------------------------------------------------------ | ---------------------------------------------------------------------------------------------------- |
| A chat agent gave away a long-lived token; 700+ companies' data exported | One identity per agent, short-lived and narrowly scoped credentials, no shared keys                  |
| A low-privilege agent persuaded a stronger one to act                    | Agents authenticate to each other; the caller's rights apply, not the callee's                       |
| Sandbox had no web access, data left through DNS                         | Outbound traffic denied by default, **DNS included**, enforced outside the sandbox                   |
| An instruction in Morse code passed the guardrail and moved funds        | A deterministic check on every tool call: amount, target, rate, budget that stops and not only warns |
| "Code freeze, do not touch prod", then `DROP DATABASE`                   | No production credentials in the environment; destructive commands need approval                     |
| A document planted an instruction in memory for later                    | Start from a clean state, or review what gets remembered                                             |
| An MCP server returned other customers' records for a month              | Tenant checked on every query, server side                                                           |

## Agent-facing services and models

- **Agents on public triggers**: GitLost hid instructions in a public issue; an agent that could read private
  repositories copied a private README into a public comment
  ([Noma](https://noma.security/blog/gitlost-how-we-tricked-githubs-ai-agent-into-leaking-private-repos/)). Flag any workflow that
  combines public input, cross-repo read, and public output.
- **Starlette / FastAPI / Python MCP servers** (CVE-2026-48710, BadHost): a crafted `Host` header makes
  `request.url.path` differ from the routed path and bypasses path-based access checks. Require Starlette
  1.0.1 or later and use `request.scope["path"]` in security decisions
  ([OSTIF](https://ostif.org/disclosing-the-badhost-vulnerability-in-starlette/)).
- **Open-weight models**: a matching hash proves the weights are the same, not that they behave the same.
  CertiK triggered a tool call on a Mac that never appeared on an A100. Test on the production hardware,
  engine, and precision, and keep command approval outside the model
  ([CertiK](https://www.certik.com/blog/weight2shell-how-floating-point-differences-can-trigger-llm-backdoors)).
