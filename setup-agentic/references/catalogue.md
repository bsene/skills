# Catalogue

What each top-level skill in `bsene/skills` is for, and the signal that justifies it.
For orientation only: `npx skills add bsene/skills --list` has the current names, and each
skill's `SKILL.md` has the current behaviour.

**(FR)** marks skills written in French. Tell the user before recommending one.

## Flows

Paths through several skills. Recommend only the steps the project needs.

- **Idea → ship**: `kano` (worth building?) → `example-mapping` (rules and examples) →
  `ai-engineer` (spec, tickets, one per session) → `testing` → `review` → `git-hero`
- **New system or domain**: `event-storming` → `the-architect` → `explain-code` (C4 diagram)
- **Something broke**: `dantotsu` (contain, find the cause, prevent) → `testing` (regression)
- **Legacy code**: `large-scale-refactoring` (get it sponsored) → `mikado-method` (untangle
  dependencies) → `clean-code` (local smells)
- **Agents working alone**: `agentic-harness` (checks, isolation, permissions) →
  `tdd-with-agents` (executable specs) → `security-scan`

## By stack

Recommend when the language is a real part of the project, not one stray script.

| Signal                                                        | Skill             |
| ------------------------------------------------------------- | ----------------- |
| `package.json`, `tsconfig.json`, `deno.json`, `.ts`, `.js`    | `typescript`      |
| `rescript.json`, `bsconfig.json`, `.res`                      | `rescript`        |
| `elm.json`                                                    | `elm`             |
| htmx attributes, Lit components, server-rendered HTML         | `html-first`      |
| `go.mod`                                                      | `golang`          |
| `Cargo.toml`                                                  | `rust`            |
| `pyproject.toml`, `requirements.txt`, `.py`                   | `pythonista`      |
| `Gemfile`, `.rb`                                              | `ruby`            |
| `composer.json`, `.php`                                       | `php`             |
| `pom.xml`, `build.gradle` with `.java`                        | `java`            |
| `mix.exs`                                                     | `elixir`          |
| `dune-project`, `.opam`, `.ml`, ReasonML `.re`                | `ocaml`           |
| `deps.edn`, `project.clj`, `shadow-cljs.edn`, `.scm`, `.lisp` | `lisper`          |
| `pubspec.yaml`                                                | `flutter`         |
| `CMakeLists.txt`, `.c`, `.cpp`                                | `c-cpp`           |
| `Android.bp`, `repo` manifest (the platform, not an app)      | `aosp`            |
| Tonel `.st`, Metacello baseline                               | `smalltalk-pharo` |

JS/TS projects: also check `mcollina/skills` in [partner-skills.md](partner-skills.md).

## By project shape

| Signal                                                       | Skill                         |
| ------------------------------------------------------------ | ----------------------------- |
| REST routes, controllers, OpenAPI file                       | `rest-api-design`             |
| Lessons, exercises, quizzes or a learner code runner         | `learning-platform`           |
| TypeScript with a SQL database, `drizzle-orm`, no ORM chosen | `typescript` (Drizzle guide)  |
| ORM or SQL in a request path, slow queries                   | `sql-query-performance` (FR)  |
| Choosing a database, replication, queues, streams            | `data-systems`                |
| Business rules mixed with framework code                     | `the-architect`               |
| Class-heavy TypeScript or NestJS                             | `object-oriented-programming` |
| Dockerfile, Terraform, Kubernetes, many dependencies         | `security-scan`               |
| Few, flaky or slow tests, or no CI gate                      | `testing`                     |
| Heavy use of one library whose behaviour is hard to pin down | `vendor-reference`            |
| Missing or stale README, bloated `AGENTS.md`, no ADRs        | `repo-docs`                   |
| Undocumented architecture, people joining                    | `explain-code`                |
| GitLab CI file, inconsistent commit history                  | `git-hero`                    |

## By need

Only when the user states the need; the repo alone doesn't show it.

| Need                                                     | Skill                     |
| -------------------------------------------------------- | ------------------------- |
| Decide whether a feature is worth building               | `kano`                    |
| Clarify a story before coding                            | `example-mapping`         |
| Discover a domain with its experts                       | `event-storming`          |
| Plan and slice work for coding agents                    | `ai-engineer`             |
| Run agents in parallel or unattended, set permissions    | `agentic-harness` (FR)    |
| Keep agent-written code under test                       | `tdd-with-agents` (FR)    |
| Readable code, naming, small refactors                   | `clean-code`              |
| A change that breaks everything it touches               | `mikado-method`           |
| Convince the business to fund a refactoring              | `large-scale-refactoring` |
| Review a branch or PR                                    | `review`                  |
| Make the user explain and approve changes before commits | `code-ownership`          |
| See requested changes as unified diffs                   | `show-me-the-code`        |
| Find a defect's root cause, write a postmortem           | `dantotsu`                |
| Remove delivery bottlenecks, coach a team                | `lean-sensei`             |
| Keep a log of shipped work                               | `logging-daily-progress`  |
| Improve a message, pitch or technical document           | `communication`           |
| GitHub Markdown syntax                                   | `markdown`                |
| `.pmd` documents, Portable Markdown                      | `portable-markdown`       |

## Not project setup

Personal or business skills. Mention one only if the user asks for that topic:
`freelance-tech` (FR), `tech-hiring` (FR), `sports-training`, `video-transcripts`.
The `fetch-pr-corpus`, `instagram-profile-to-skill` and `js-security-scan` agents ship as Claude Code plugins,
not through `npx skills`; see the repo's README.

## Easy to confuse

- `ai-engineer` is one skill; Matt Pocock's collection with `ask-matt` is the same method as separate
  commands. Choose one: [partner-skills.md](partner-skills.md).
- `review` judges a diff; `code-ownership` stops a commit until the user can explain it.
- `mikado-method` sequences the refactor; `large-scale-refactoring` gets it funded.
- `ai-engineer` is the process, `agentic-harness` the guardrails, `tdd-with-agents` the test
  discipline. Start with the one that matches the pain.
- `data-systems` chooses and designs storage; `sql-query-performance` tunes queries.
