---
name: security-scan
description: >
  Security review of a repo, a diff, or an AI agent before launch. Repos: Trivy (vulnerabilities, secrets, misconfigurations, licenses) and ggshield (GitGuardian secret scanning). Agents: what to lock down when one reads outside text, reaches private data or acts through tools or MCP.

  TRIGGER when: security review, security scan, audit dependencies, find leaked secrets/credentials/API keys, CVE check, scan Dockerfile/Terraform/Kubernetes manifests, scan container image, pre-release or pre-commit security gate, mentions trivy or ggshield, audit a CI/CD pipeline (GitHub Actions, GitLab CI), supply chain security, pin actions, pull_request_target, masked secrets, poisoned repository, malicious agent config or hooks (.claude, .cursor, .mcp.json), npm/pnpm worm, minimum release age, launching or hardening an AI agent, prompt injection, MCP server access, agent permissions, sandbox egress.
  DO NOT USE for manual code-level vulnerability review (use the built-in security-review) or pentesting.
---

# Security Scan (Trivy + ggshield)

Two tools, two jobs: **Trivy** = vulns, misconfig, secrets in files/images. **ggshield** = secrets incl. git history, backed by GitGuardian.

## Workflow

1. Preflight: `trivy --version` and `ggshield api-status`. If missing, `brew install trivy ggshield`. If ggshield is unhealthy (IP allowlist, no API key → `ggshield auth login`), report it as **not run**; never present a skipped scan as clean.
2. Run Trivy (working tree):
   `trivy fs --scanners vuln,secret,misconfig --skip-dirs .git .`
   Add `--severity HIGH,CRITICAL` for a gate, `--format json -o trivy.json` for tooling.
3. Run ggshield (history included):
   `ggshield secret scan repo .`
   Staged only: `ggshield secret scan pre-commit`. Range: `ggshield secret scan commit-range <base>..HEAD`.
4. Images: `trivy image <name>`; Dockerfile/IaC only: `trivy config .`.
5. Report as **Blockers** (leaked secret, CRITICAL/HIGH with fix available) / **Warnings** / **Suggestions**. Include tool, target, rule/CVE id, and fix version.

## Rules

- A leaked secret is compromised even if deleted from HEAD: **rotate first**, then clean history. Exception: if malware ran on the machine, follow the [compromised-machine order](references/poisoned-repos-and-agents.md#compromised-machine-order-matters) before revoking. Never print the secret value in the report.
- Empty Trivy table (`-` columns) means nothing scannable was found, not proof of safety (e.g. no lockfiles → no vuln scan). Say so.
- Suppress false positives only with a reason: `.trivyignore` (CVE id + comment) or `.gitguardian.yaml` (`ggshield secret ignore --last-found`).
- Keep scanner output redacted: both tools mask secrets by default, so never pass ggshield `--show-secrets` and never open a flagged line to read its value. File, line and rule id are enough to report.
- Do not paste scanner output containing secrets into commits, PRs, or issues.

## Gates

- Pre-commit: `ggshield install --mode local` (or `ggshield secret scan pre-commit`).
- CI: `trivy fs --exit-code 1 --severity HIGH,CRITICAL .` and `ggshield secret scan ci`.

## CI/CD and supply chain

Scanners do not see pipeline design flaws. When the target includes `.github/workflows/`, `.gitlab-ci.yml`, Kubernetes Secrets or Terraform state, also apply [ci-supply-chain](references/ci-supply-chain.md): masked ≠ protected, pin by SHA/digest, least-privilege tokens, pwn requests, scan the toolchain itself.

When the target **is an agent** (it reads outside text, reaches data, or acts through tools), the scanners do not apply. Go
through every row of [Limits around a running agent](references/poisoned-repos-and-agents.md#limits-around-a-running-agent):
the combination of access, identity, outbound traffic including DNS, checks outside the model, memory, tenant isolation.

When the target includes agent settings (`.claude/`, `.cursor/`, `.gemini/`, `.vscode/`, `.mcp.json`), a JavaScript lockfile, published releases, an MCP server, or a suspected compromise, apply [poisoned-repos-and-agents](references/poisoned-repos-and-agents.md): review agent config as code, delay new package versions, and check the machine before revoking tokens.

## Docs

- Trivy: https://trivy.dev/
- ggshield: https://docs.gitguardian.com/ggshield-docs/

## Benchmark

Scenario: `.benchmarks/scenarios/security-scan-001-poisoned-pull.md` · Run: 2026-12-25, mean of 3 runs, graded by the same model · Log: `.benchmarks/runs/2026-12-25-deepseek-v4.1-flash/out/security-scan-001-poisoned-pull.*`

| Model                    | Without | Previous skill | With | Delta vs without |
| ------------------------ | ------- | -------------- | ---- | ---------------- |
| deepseek-v4.1-flash-1214 | 57%     | 57%            | 100% | +43%             |

> **PASS (run 2026-12-25)**. Only the current skill checks the machine before revoking, stops `claude -p` loading repository settings, and spots that pnpm 10.14 ignores `minimumReleaseAge`.
