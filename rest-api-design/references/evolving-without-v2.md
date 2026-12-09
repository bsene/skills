# Evolving an API Without a v2

Source: CodeWorks, _Conception d'API : prendre le bon chemin après une V1_
(<https://www.codeworks.fr/articles>).

The `/v1` prefix makes a v2 look cheap. It isn't: v2 ships next to v1, every consumer gets
a "migrate to v2" ticket the business never prioritises, some teams migrate and some don't,
and the next production bug needs two fixes, two test runs, two deploys. Python 2→3 took
about ten years; Go and Rust never broke 1.x.

**Rule: once 1.0 is public, keeping backward compatibility is your job.**

- **Add, don't replace.** Keep the old route (`GET /api/v1/book/<isbn>`) and add the better
  one (`GET /api/v1/book?isbn=...`).
- **Return both fields** while clients move (`id` and `isbn` with the same value). Mark the
  old one deprecated in docs and headers.
- **Pin it with contract tests** written against literal JSON, not the backend's own
  types, so they fail the day a change breaks compatibility.
- Reserve a new major version for changes that cannot be additive, and then follow the
  deprecation policy in `SKILL.md` (≤2 versions in parallel, ≥6-month sunset).
