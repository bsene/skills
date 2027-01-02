# Partner Skills

Two other MIT-licensed collections to recommend from. The rules in `SKILL.md` still apply: evidence for
each skill, one skill per job, clash check, the user runs the install. For orientation only: read a
skill's own `SKILL.md` before describing it, and check names with `npx skills add <source> --list`.

## `mcollina/skills`: Node.js and JS/TS projects

By Matteo Collina, Node.js and Fastify maintainer. Consider it whenever the project is a real JS or TS
project. Add only what the evidence supports; `package.json` alone justifies none of these.

| Evidence                                                            | Skill                         |
| ------------------------------------------------------------------- | ----------------------------- |
| Node server, CLI or worker; streams, shutdown, profiling            | `node`                        |
| `fastify` in dependencies                                           | `fastify-best-practices`      |
| Login, tokens or an OAuth library, in a Fastify app                 | `oauth`                       |
| `.eslintrc*`, `standard` or `neostandard`, or lint is a stated pain | `linting-neostandard-eslint9` |
| Heavy generics, a typed library, many `any` or type errors          | `typescript-magician`         |
| `binding.gyp`, native addons, or work in `nodejs/node`              | `nodejs-core`                 |

A browser-only app gets none of the Node skills.

With `bsene/skills`:

- `typescript` covers everyday JS/TS, Zod and Deno. `node` adds the server runtime and
  `typescript-magician` the advanced types. They work together.
- `rest-api-design` decides what the API looks like; `fastify-best-practices` how to build it.
- Pick one of each pair: `git-hero` or `octocat`; `repo-docs` or `init` and `documentation`.
- A project that already uses Biome, Prettier or another ESLint preset keeps it. Don't recommend the
  linting skill just to switch.

```sh
npx skills add mcollina/skills --skill <name> <name> --agent <agent> --project
```

## `mattpocock/skills`: a full process, with `ask-matt` as its guide

Matt Pocock's flow from idea to shipped code. `ask-matt` tells the user which step fits their situation.
It is a router: it does nothing useful unless the skills it points to are installed too.

**Recommend it only when the user states a process need**: unclear ideas, large builds over several
sessions, a pile of issues to sort. The repo alone doesn't show this.

**Choose one process per project:**

| The user wants                                                      | Recommend                      |
| ------------------------------------------------------------------- | ------------------------------ |
| The method in one skill, with little setup                          | `ai-engineer` (`bsene/skills`) |
| Separate commands for each step, specs and tickets in their tracker | A bundle below                 |

| Bundle             | Skills                                                                                                                                                        |
| ------------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Idea to code**   | `ask-matt` `setup-matt-pocock-skills` `grill-with-docs` `grilling` `domain-modeling` `to-spec` `to-tickets` `implement` `tdd` `codebase-design` `code-review` |
| **Add: issues**    | `triage`                                                                                                                                                      |
| **Add: hard bugs** | `diagnosing-bugs` `retro` `writing-for-agents`                                                                                                                |
| **Add: big fog**   | `wayfinder` `prototype` `research`                                                                                                                            |
| **Add: GitLab**    | `pr` (merge request descriptions)                                                                                                                             |

These skills call each other, so install a bundle whole. Count it as one recommendation in the short
list, and tell the user its size. Most run only when the user types their name; `grilling`,
`domain-modeling`, `tdd`, `codebase-design`, `code-review` and `diagnosing-bugs` can also start by
themselves, so leave out skills that do the same job: `ai-engineer`, `review`, `dantotsu` for debugging.

```sh
npx skills add mattpocock/skills --skill <names from the bundle> --agent <agent> --project
```

He also ships the whole set as a plugin (`claude plugin install mattpocock-skills@claude-plugins-official`),
which updates itself but can't be trimmed to a bundle. Use one route, never both.

### After the install

1. The user types `/setup-matt-pocock-skills` once. It sets the issue tracker and where docs live. Agents
   can't start it.
2. It writes to the same `## Agent skills` section as this skill, and picks `CLAUDE.md` whenever that file
   exists. If `CLAUDE.md` only imports `AGENTS.md`, the user should tell it to edit `AGENTS.md`.
3. Record the map **after** it has run. Keep its `### Issue tracker`, `### Triage labels` and
   `### Domain docs` parts and add yours under `### When to use`, with this line:

   ```markdown
   - Not sure which step comes next → type `/ask-matt`
   ```

### "Which skill should I use?"

If `ask-matt` is installed and the question is about process, tell the user to type `/ask-matt`, or read
its `SKILL.md` and answer from it. Name only skills that are installed: it describes the whole
collection. For stack, design or domain questions, use [catalogue.md](catalogue.md).
