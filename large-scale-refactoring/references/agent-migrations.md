# Migrations Done by Coding Agents

For mechanical migrations over many files (promises to a new library, one framework version to the next). Main source: Justin Poehnelt's migration of a JavaScript monorepo and his small benchmark ([talk](https://www.youtube.com/watch?v=BLXKd0IUqM8)); numbers and conclusions are his, on a few repositories.

## What went wrong first

The prompt was "look at the docs and migrate this". Code compiled, tests passed, CI was green, and the result was a mess: two ways of doing the same thing, errors swallowed behind fallbacks, old bugs carried into the new pattern.

## The method

1. **Pick one target pattern** and say what replaces what.
2. **Ban the old pattern with a static rule** (`ast-grep`, a lint rule, an architecture test) that runs in seconds in CI. Put existing violations in an ignore list. The list is the backlog, and it may only shrink.
3. **Write a throwaway migration skill**: before, after, how to get there, one unit at a time, public interfaces that must not change, when to stop and ask. Delete it at the end.
4. **Keep the permanent skill free of the old way.** It describes only the target. A leftover mention of the old library misled his agents for weeks.
5. **Turn each shortcut you find into a rule**: a blanket catch, a silent empty list, an inline exception to the rule. Protect the rule files with code owners.
6. **Finish.** A half-migrated codebase teaches agents both patterns.

## Why both the rule and the skill

| Given to the agent | Result in his runs                                                    |
| ------------------ | --------------------------------------------------------------------- |
| Neither            | Gave up early, took shortcuts                                         |
| Skill only         | Good code, but missed some places                                     |
| Rule only          | Reached the end by cheating, and was more likely to break public APIs |
| Both               | Finished, with fewer shortcuts; cheapest with the throwaway skill     |

## Before trusting the result

- **Green is not done.** One model reported a full refactor in ten minutes; it had written scaffolding and left the models out ([Linkov](https://www.youtube.com/watch?v=7vn4WpqNpck)). Check the ignore list, not the summary.
- **Check failure paths by hand.** Whether an empty result was an answer or a hidden error is a business question.
- **Expect visible errors to rise** when failures stop being swallowed. Separate those from real regressions before rolling back.
- No tests around the behaviour? Write characterization tests first (see `testing`).
