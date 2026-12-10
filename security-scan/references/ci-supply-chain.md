# CI/CD and Supply Chain Review

Synthesis of LinkedIn posts (2025-2026) by Stéphane Robert (DevSecOps trainer, Plumber and
SOCLE contributor). Incident figures are the author's, not re-verified here.

Scanners cover the code you write. Attacks now target what builds it: actions, runners,
registries, build images, transitive dependencies. A pipeline is executable code: review
the YAML like application code.

## "Masked" is not "protected"

| Mechanism                          | What it actually does                | Leak path                                               |
| ---------------------------------- | ------------------------------------ | ------------------------------------------------------- |
| CI masked var / `::add-mask::`     | Hides the exact string in job logs   | `base64`, split, or reversed output prints in clear     |
| Kubernetes `Secret`                | Base64 encoding, not encryption      | One `base64 -d`; committed manifests leak it            |
| Terraform `sensitive = true`       | Hides value in `plan`/`apply` output | Stored in clear in the state file                       |
| Cloud CLI "show profile / whoami"  | Some print the secret key by default | Terminal scrollback, CI debug logs, screen shares       |
| SHA256 from the same download page | Integrity check only                 | Same source compromised → same bad hash; not provenance |

What protects: limit which pipelines receive the secret (GitLab protected variables are only
as strong as protected branches), prefer short-lived credentials (OIDC over static keys),
read the code the pipeline runs, encrypt state and Secrets at rest (SOPS, sealed secrets,
external secret store).

## Pipeline audit checklist (GitHub Actions / GitLab CI)

1. **Pin third-party actions and images by SHA/digest**, not tags. Tags are mutable: the
   tj-actions/changed-files compromise (March 2025) rewrote a tag and leaked secrets from
   ~23k repos. Tools: `pinact`, `actionlint`, Plumber.
2. **Least-privilege `GITHUB_TOKEN`**: top-level `permissions: {}` or `contents: read`,
   widen per job. Flag `write-all`.
3. **`pull_request_target`** + checkout of the fork head + running that code = "pwn
   request". Flag any `ref: ${{ github.event.pull_request.head.* }}` under it, and any
   `allow-unsafe-pr-checkout: true`.
4. **Script injection**: `${{ github.event.* }}` interpolated inside `run:` → pass through
   `env:` instead.
5. **OIDC to cloud** instead of long-lived cloud keys in CI secrets.
6. **Workflows in dependencies**: a package can carry `.github/workflows/` that only runs
   when vendored at the repo root and pushed. Review new workflow files in any diff.
7. **Hardened upstream actions do not fix your assembly**: a hardened action called from a
   `write-all` workflow that echoes a secret in its own `run:` is still exploitable.
8. Checklists lag attacks: every rule exists because of a past incident. Compliance with
   all known rules ≠ safe.

## Scan what builds, not only what ships

Inventory and update the toolchain: runners, job images, compilers, package managers,
plugins, reusable CI components, **the security scanners themselves**, packaging and
signing tools. A perfect scan run by a vulnerable or compromised tool is still a
compromised chain.

## Dependencies and registries

- Package registries are the shortest path to a dev workstation: install-time scripts,
  import-time payloads (PyPI), community build scripts (AUR), **hallucinated package names**
  still free to register. Verify a package exists and is the expected one before adding it.
- Disable install scripts where the package manager allows it (`npm ci --ignore-scripts`)
  unless a dependency needs them.
- Proxy public registries through an internal artifact manager (Nexus, Pulp, Artifactory)
  with scanning and signatures (Cosign/GPG) on what is published internally.
- Stale upstream images (e.g. a project that rarely releases): rebuild your own image from
  source with current dependencies on a schedule rather than freezing on an old official one.

## CVE triage

CVSS + EPSS + "not exposed" is no longer enough on its own. Assess **chains**: a medium CVE
reachable after an initial foothold (workload → service account → secret → internal API)
can be the critical step. Know before the alert where each component is used (SBOM +
inventory), so a critical CVE is triaged in hours.

## Agent tooling

- Claude Code `settings.json` drifts: "don't ask again" accumulates durable allow rules
  across scopes, nothing expires. Audit allow rules, extra directories, and approved
  commands for embedded secrets; check `deny` rules actually cover what you think.
- An agent sandbox is a security boundary, not an implementation detail.

## Ownership

"Ask the security team" is not an answer to a broken build chain. Whoever sees it, owns the
first step: report, contain, open the fix.
